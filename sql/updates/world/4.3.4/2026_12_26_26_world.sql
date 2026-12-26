-- Quests of Ashenvale (4925 Alliance, 4976 Horde), Darkshore (4928 Alliance) and Azshara (4927 Horde): objectives that could not be fulfilled.
-- Creature guids 472400-472549, gameobject guids 471880-471939, waypoints 235900-235999.
-- "STAND-IN" = a simpler way than the original, "ESTIMATE" = place, number or value that no source of the client data gives.

-- ---------------------------------------------------------------------------
-- 4925 Ashenvale (Alliance)
-- ---------------------------------------------------------------------------
-- 13595 Of Their Own Design: the bottle of wildfire (62506) looks for the corpse of Bathran and had no target row, and the corpse did not react.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=62506 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,62506,0,0,31,0,3,33183,0,0,0,0,'','Bottle of Wildfire - target Bathran''s Corpse');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33183);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33183 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33183,0,0,1,8,0,100,0,62506,0,0,0,0,33,33183,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bathran''s Corpse - On spellhit ''Bottle of Wildfire'' - quest credit'),
(33183,0,1,0,61,0,100,0,0,0,0,0,0,50,194203,20,0,0,0,0,1,0,0,0,0,0,0,0,'Bathran''s Corpse - On spellhit ''Bottle of Wildfire'' - fire for 20 seconds');
-- 13626 Respect for the Fallen: hammer and prayer book had no source. The two dead already sparkle as something to loot (81550, 82917): a click gives the item of the quest.
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry` IN (33347,33348);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33347,33348);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (33347,33348);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(33347,82917,0,0),
(33348,81550,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=33347 AND `SourceEntry`=82917 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=33348 AND `SourceEntry`=81550 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,33347,82917,0,0,47,0,13626,8,0,0,0,0,'','Delgren the Purifier - click only while quest 13626 is in progress AND'),
(18,33347,82917,0,0,2,0,45043,1,0,1,0,0,'','Delgren the Purifier - click only without the prayer book'),
(18,33348,81550,0,0,47,0,13626,8,0,0,0,0,'','Feero Ironhand - click only while quest 13626 is in progress AND'),
(18,33348,81550,0,0,2,0,45042,1,0,1,0,0,'','Feero Ironhand - click only without the hammer');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33347 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33348 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33347,0,0,0,73,0,100,0,0,0,0,0,0,56,45043,1,0,0,0,0,7,0,0,0,0,0,0,0,'Delgren the Purifier - On click - add item ''The Purifier''s Prayer Book'''),
(33348,0,0,0,73,0,100,0,0,0,0,0,0,56,45042,1,0,0,0,0,7,0,0,0,0,0,0,0,'Feero Ironhand - On click - add item ''Feero''s Holy Hammer''');
-- 13766 Closure is Only Natural: Gnarl's Bough (63578) is held for 5 seconds on a gate. It found no target, nobody gave the credit, and the gates themselves were not to be seen.
-- The 28 bunnies show the original gate (194493) and take it away for the time until they are back (5 minutes). The closing spell 63579 comes too late on this core (the channel is over then),
-- therefore the bunny looks after 4.8 seconds whether the bough is still held.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=63578 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=33767 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,63578,0,0,31,0,3,33767,0,0,0,0,'','Gnarl''s Bough - target Demon Gate Master Bunny'),
(22,4,33767,0,0,1,1,63578,0,0,0,0,0,'','Demon Gate Master Bunny - event 3 only while Gnarl''s Bough is held on it');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33767);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33767 AND `id` IN (0,1,2,3,4,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33767,0,0,0,25,0,100,0,0,0,0,0,0,50,194493,0,0,0,0,0,1,0,0,0,0,0,0,0,'Demon Gate Master Bunny - On reset - show the Demon Gate'),
(33767,0,1,2,8,0,100,0,63578,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Demon Gate Master Bunny - On spellhit ''Gnarl''s Bough'' - store the player'),
(33767,0,2,0,61,0,100,0,0,0,0,0,0,67,1,4800,4800,0,0,0,1,0,0,0,0,0,0,0,'Demon Gate Master Bunny - On spellhit ''Gnarl''s Bough'' - start timer 1'),
(33767,0,3,4,59,0,100,0,1,0,0,0,0,33,33767,0,0,0,0,0,12,1,0,0,0,0,0,0,'Demon Gate Master Bunny - On timer 1 - quest credit'),
(33767,0,4,5,61,0,100,0,0,0,0,0,0,126,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Demon Gate Master Bunny - On timer 1 - the gate is gone'),
(33767,0,5,0,61,0,100,0,0,0,0,0,0,41,200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Demon Gate Master Bunny - On timer 1 - despawn');
-- 13796 The Forest Heart: the heart stood nowhere (194549, its lock 1928 opens with the Power of Nature 45572) and the untainted spirits (45571, seven of them make one Power of Nature) had no source.
-- 60 percent is an estimate. 13805 Pierce Their Heart! (Horde) needs the spell focus 194575 with the same look at the same place, and the thrown blood (63797) needs its target.
DELETE FROM `gameobject` WHERE `guid` IN (471880,471881);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(471880,194549,1,331,432,1,169,1820.9,-2654.85,55.9,0,0,0,0,1,60,255,1), -- The Forest Heart (chest)
(471881,194575,1,331,432,1,169,1820.9,-2654.85,55.9,0,0,0,0,1,60,255,1); -- The Forest Heart (spell focus 1603)
DELETE FROM `creature_loot_template` WHERE `Item`=45571 AND `Entry` IN (3799,3803);
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(3799,45571,0,60,0,0,1,0,1,1,'Severed Druid - Untainted Spirit'),
(3803,45571,0,60,0,0,1,0,1,1,'Severed Keeper - Untainted Spirit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=1 AND `SourceGroup`=3799 AND `SourceEntry`=45571 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=1 AND `SourceGroup`=3803 AND `SourceEntry`=45571 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=63797 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(1,3799,45571,0,0,47,0,13796,8,0,0,0,0,'','Severed Druid - Untainted Spirit only while quest 13796 is in progress'),
(1,3803,45571,0,0,47,0,13796,8,0,0,0,0,'','Severed Keeper - Untainted Spirit only while quest 13796 is in progress'),
(13,1,63797,0,0,31,0,3,33847,0,0,0,0,'','Tainted Blood of the Kaldorei - target Forest Heart Bunny (Horde)');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33847);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33847 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33847,0,0,0,8,0,100,0,63797,0,0,0,0,33,33847,0,0,0,0,0,7,0,0,0,0,0,0,0,'Forest Heart Bunny (Horde) - On spellhit ''Tainted Blood of the Kaldorei'' - quest credit');
-- 13913 They Took Our Gnomes: nothing freed Boog and Minx. They sit in the wagon under Painmaster Thundrak; who has beaten him has freed them (the original credit spell 76365 has no radius in the data).
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=39096 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39096,0,3,0,6,0,100,0,0,0,0,0,0,15,13913,0,0,0,0,0,27,0,0,0,0,0,0,0,'Painmaster Thundrak - On death - quest credit 13913 for all who had a part in it');
-- 13919 A Trip to the Moonwell: the Tear of Elune (65514) needs the spell focus of the Moonwell of Purity (195109), which stood nowhere. Its reach is 4 yards only, so five of them cover the well.
DELETE FROM `gameobject` WHERE `guid` IN (471882,471883,471884,471885,471886);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(471882,195109,1,331,0,1,169,2904.11,-1400.23,206.96,0,0,0,0,1,60,255,1), -- Moonwell of Purity Spell Focus, middle
(471883,195109,1,331,0,1,169,2909.61,-1400.23,206.96,0,0,0,0,1,60,255,1), -- Moonwell of Purity Spell Focus
(471884,195109,1,331,0,1,169,2898.61,-1400.23,206.96,0,0,0,0,1,60,255,1), -- Moonwell of Purity Spell Focus
(471885,195109,1,331,0,1,169,2904.11,-1394.73,206.96,0,0,0,0,1,60,255,1), -- Moonwell of Purity Spell Focus
(471886,195109,1,331,0,1,169,2904.11,-1405.73,206.96,0,0,0,0,1,60,255,1); -- Moonwell of Purity Spell Focus
-- 13982 In a Bind: Kaliva (34602) stood nowhere. She waits at the entrance of the camp (quest_poi) in phase 170, which the player has only while the quest runs.
DELETE FROM `phase_area` WHERE `AreaId`=4716 AND `PhaseId` IN (169,170);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(4716,169,'Bolyun''s Camp - default phase'),
(4716,170,'Bolyun''s Camp - Kaliva while quest 13982 is taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=170 AND `SourceEntry`=4716 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,170,4716,0,0,47,0,13982,8,0,0,0,0,'','Bolyun''s Camp - phase 170: quest 13982 is in progress');
DELETE FROM `creature_addon` WHERE `guid` IN (472400);
DELETE FROM `creature` WHERE `guid` IN (472400);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(472400,34602,1,331,4716,1,170,2389,623,141.8,2.1,60,0,0); -- Kaliva

-- ---------------------------------------------------------------------------
-- 4928 Darkshore (Alliance)
-- ---------------------------------------------------------------------------
-- 13542 Against the Wind: the bracers (62081) need the spell focus of the moonwell (194110), which stood nowhere.
-- 13891 The Devourer of Darkshore: the sapling (65207) needs the spell focus of the artifact (195028) in the shallow lake.
-- 13580 Soothing the Elements: the totem (65361) needs the spell focus of the reef (195059).
DELETE FROM `gameobject` WHERE `guid` IN (471887,471888,471889);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(471887,194110,1,148,0,1,169,6409.5,466.8,17.1,0,0,0,0,1,60,255,1), -- Auberdine Moonwell (spell focus 1594)
(471888,195028,1,148,0,1,169,4809.5,105.6,41.8,0,0,0,0,1,60,255,1), -- Devouring Artifact (spell focus 1608)
(471889,195059,1,148,0,1,169,5558,492,18.24,0,0,0,0,1,60,255,1); -- Jagged Reef (spell focus 1610)
DELETE FROM `creature_text` WHERE `CreatureID`=34331 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34331,0,0,IF(`Text`<>'',`Text`,`Text1`),16,0,100,0,0,0,0,`ID`,0,'Yoth''al the Devourer' FROM `broadcast_text` WHERE `ID`=34597;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34331 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34331,0,3,0,6,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Yoth''al the Devourer - On death - Say line 0');
-- 13580: the credit came at once when the totem was set. Now the ritual runs: three waves of remnants, then the rager. His death completes it (the summon spells 65366 to 65369 need marker creatures that are not known, therefore plain summons).
-- ESTIMATE: number and time of the waves. The totem itself is immune to creatures here: with its little health it died too fast and the quest could not be finished.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (34367,34368,34370);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|512 WHERE `entry`=34367;
DELETE FROM `creature_text` WHERE `CreatureID`=34367 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34367,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Energized Soothing Totem' FROM `broadcast_text` WHERE `ID`=34551;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34367,1,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Energized Soothing Totem' FROM `broadcast_text` WHERE `ID`=34553;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34367 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34368 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34370 AND `id` IN (1,0);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34367,0,0,0,54,0,100,0,0,0,0,0,0,80,3436700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Energized Soothing Totem - On summoned - the ritual begins'),
(34367,0,1,2,38,0,100,0,1,1,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Energized Soothing Totem - Rager is dead - Say line 1'),
(34367,0,2,3,61,0,100,0,0,0,0,0,0,33,34371,0,0,0,0,0,23,0,0,0,0,0,0,0,'Energized Soothing Totem - Rager is dead - quest credit 34371 for the summoner'),
(34367,0,3,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Energized Soothing Totem - Rager is dead - despawn'),
(34368,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Fire Elemental Remnant - On summoned - attack the player'),
(34370,0,1,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Fire Elemental Rager - On summoned - attack the player'),
(34370,0,0,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,34367,100,0,0,0,0,0,'Fire Elemental Rager - On death - tell the totem');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=3436700;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3436700,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Energized Soothing Totem - Timed list - Say line 0'),
(3436700,9,1,0,0,0,100,0,4000,4000,0,0,0,12,34368,4,60000,1,0,0,8,0,0,0,5576,492,15.8,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Remnant'),
(3436700,9,2,0,0,0,100,0,0,0,0,0,0,12,34368,4,60000,1,0,0,8,0,0,0,5549,508,15.8,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Remnant'),
(3436700,9,3,0,0,0,100,0,0,0,0,0,0,12,34368,4,60000,1,0,0,8,0,0,0,5542,483,24.9,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Remnant'),
(3436700,9,4,0,0,0,100,0,15000,15000,0,0,0,12,34368,4,60000,1,0,0,8,0,0,0,5567,508,13.5,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Remnant'),
(3436700,9,5,0,0,0,100,0,0,0,0,0,0,12,34368,4,60000,1,0,0,8,0,0,0,5540,492,20.2,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Remnant'),
(3436700,9,6,0,0,0,100,0,0,0,0,0,0,12,34368,4,60000,1,0,0,8,0,0,0,5574,483,18.4,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Remnant'),
(3436700,9,7,0,0,0,100,0,15000,15000,0,0,0,12,34368,4,60000,1,0,0,8,0,0,0,5558,510,14.3,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Remnant'),
(3436700,9,8,0,0,0,100,0,0,0,0,0,0,12,34368,4,60000,1,0,0,8,0,0,0,5574,501,14.1,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Remnant'),
(3436700,9,9,0,0,0,100,0,0,0,0,0,0,12,34368,4,60000,1,0,0,8,0,0,0,5567,476,23.7,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Remnant'),
(3436700,9,10,0,0,0,100,0,15000,15000,0,0,0,12,34370,4,120000,1,0,0,8,0,0,0,5576,492,15.8,0,'Energized Soothing Totem - Timed list - summon Fire Elemental Rager');
-- 13881 Consumed: the way to the shallow lake (area trigger 5449) was not tied to the quest.
DELETE FROM `areatrigger_involvedrelation` WHERE `id` IN (5449,5972);
INSERT INTO `areatrigger_involvedrelation` (`id`,`quest`) VALUES
(5449,13881),
(5972,13564);
-- 13564 A Lost Companion: Volcor (32960) stood nowhere. He lies in the care of Serendia Oakwhisper in Lor'danel (13599 brings the player back to him there); the place next to her is an ESTIMATE. The way to Grimclaw is area trigger 5972 (above).
DELETE FROM `creature_addon` WHERE `guid` IN (472401);
DELETE FROM `creature` WHERE `guid` IN (472401);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(472401,32960,1,148,4659,1,169,7444.3,-333.9,8.05,1.7,120,0,0); -- Volcor
-- He can only lie there after the player has found him on the shore: 13564 comes after 13518 The Last Wave of Survivors.
UPDATE `quest_template_addon` SET `PrevQuestID`=13518 WHERE `ID`=13564;
DELETE FROM `creature_template_addon` WHERE `entry`=32960;
INSERT INTO `creature_template_addon` (`entry`,`StandState`,`auras`) VALUES (32960,7,'');
-- 5713 One Shot. One Kill.: accepting the quest did nothing. Waves of Blackwood Trackers come from the west, Marosh with the last one; his death ends the quest for everybody near Aynasha.
-- ESTIMATE: number and time of the waves.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (11711);
DELETE FROM `creature_text` WHERE `CreatureID`=11711 AND `GroupID` IN (0,1,2,3,4);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 11711,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sentinel Aynasha' FROM `broadcast_text` WHERE `ID`=7200;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 11711,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sentinel Aynasha' FROM `broadcast_text` WHERE `ID`=7199;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 11711,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sentinel Aynasha' FROM `broadcast_text` WHERE `ID`=7201;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 11711,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sentinel Aynasha' FROM `broadcast_text` WHERE `ID`=7202;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 11711,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sentinel Aynasha' FROM `broadcast_text` WHERE `ID`=7328;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=11711 AND `id` IN (0,1,2,3,4,5,6,7,8);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=11713 AND `id` IN (2);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=11714 AND `id` IN (3,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11711,0,0,1,19,0,100,0,5713,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 5713 accepted - no quest giver'),
(11711,0,1,2,61,0,100,0,0,0,0,0,0,80,1171100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 5713 accepted - the attack'),
(11711,0,2,0,61,0,100,0,0,0,0,0,0,67,1,300000,300000,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 5713 accepted - end of the attack after 5 minutes at the latest'),
(11711,0,3,4,38,0,100,0,1,1,0,0,0,15,5713,0,0,0,0,0,18,60,0,0,0,0,0,0,'Sentinel Aynasha - Marosh is dead - quest credit 5713 for the players near'),
(11711,0,4,5,61,0,100,0,0,0,0,0,0,74,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - Marosh is dead - remove timer 1'),
(11711,0,5,0,61,0,100,0,0,0,0,0,0,80,1171101,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - Marosh is dead - thanks'),
(11711,0,6,0,59,0,100,0,1,0,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On timer 1 - quest giver'),
(11711,0,7,0,6,0,100,0,0,0,0,0,0,6,5713,0,0,0,0,0,18,60,0,0,0,0,0,0,'Sentinel Aynasha - On death - quest 5713 fails'),
(11711,0,8,0,11,0,100,0,0,0,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On respawn - quest giver'),
(11713,0,2,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Blackwood Tracker - On summoned - attack the player'),
(11714,0,3,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Marosh the Devious - On summoned - attack the player'),
(11714,0,2,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,11711,100,0,0,0,0,0,'Marosh the Devious - On death - tell Aynasha');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=1171100;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1171100,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - Say line 0'),
(1171100,9,1,0,0,0,100,0,4000,4000,0,0,0,12,11713,4,120000,1,0,0,8,0,0,0,4377,-40,78.4,4.8,'Sentinel Aynasha - Timed list - summon Blackwood Tracker'),
(1171100,9,2,0,0,0,100,0,0,0,0,0,0,12,11713,4,120000,1,0,0,8,0,0,0,4385,-40,81.8,4.8,'Sentinel Aynasha - Timed list - summon Blackwood Tracker'),
(1171100,9,3,0,0,0,100,0,20000,20000,0,0,0,12,11713,4,120000,1,0,0,8,0,0,0,4377,-50,86.2,4.8,'Sentinel Aynasha - Timed list - summon Blackwood Tracker'),
(1171100,9,4,0,0,0,100,0,0,0,0,0,0,12,11713,4,120000,1,0,0,8,0,0,0,4369,-40,78.9,4.8,'Sentinel Aynasha - Timed list - summon Blackwood Tracker'),
(1171100,9,5,0,0,0,100,0,0,0,0,0,0,12,11713,4,120000,1,0,0,8,0,0,0,4385,-40,81.8,4.8,'Sentinel Aynasha - Timed list - summon Blackwood Tracker'),
(1171100,9,6,0,0,0,100,0,10000,10000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - Say line 1'),
(1171100,9,7,0,0,0,100,0,15000,15000,0,0,0,12,11713,4,120000,1,0,0,8,0,0,0,4377,-40,78.4,4.8,'Sentinel Aynasha - Timed list - summon Blackwood Tracker'),
(1171100,9,8,0,0,0,100,0,0,0,0,0,0,12,11713,4,120000,1,0,0,8,0,0,0,4369,-50,86.3,4.8,'Sentinel Aynasha - Timed list - summon Blackwood Tracker'),
(1171100,9,9,0,0,0,100,0,0,0,0,0,0,12,11714,4,120000,1,0,0,8,0,0,0,4385,-40,81.8,4.8,'Sentinel Aynasha - Timed list - summon Marosh the Devious');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=1171101;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1171101,9,0,0,0,0,100,0,1000,1000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - Say line 2'),
(1171101,9,1,0,0,0,100,0,6000,6000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - Say line 3'),
(1171101,9,2,0,0,0,100,0,8000,8000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - Say line 4'),
(1171101,9,3,0,0,0,100,0,5000,5000,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - quest giver');
-- 13510 Timely Arrival: Aynasha did not leave her cage. She now follows the player; at the dock, when Luk'gar is dead, she speaks and swims away. Credit there.
-- The dock is known from the position of Luk'gar, the place of her jump is an ESTIMATE.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (32964);
DELETE FROM `creature_text` WHERE `CreatureID`=32964 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 32964,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sentinel Aynasha' FROM `broadcast_text` WHERE `ID`=33456;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 32964,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sentinel Aynasha' FROM `broadcast_text` WHERE `ID`=33457;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 32964,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sentinel Aynasha' FROM `broadcast_text` WHERE `ID`=33459;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 32964,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sentinel Aynasha' FROM `broadcast_text` WHERE `ID`=33460;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=32964 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10,11,12);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(32964,0,0,1,19,0,100,0,13510,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 13510 accepted - store the player'),
(32964,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 13510 accepted - Say line 0'),
(32964,0,2,3,61,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 13510 accepted - no quest giver'),
(32964,0,3,4,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 13510 accepted - run'),
(32964,0,4,5,61,0,100,0,0,0,0,0,0,29,3,180,0,0,0,0,7,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 13510 accepted - follow the player'),
(32964,0,5,6,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 13510 accepted - phase 1'),
(32964,0,6,0,61,0,100,0,0,0,0,0,0,67,1,600000,600000,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On quest 13510 accepted - back into the cage after 10 minutes at the latest'),
(32964,0,7,8,75,1,100,0,0,33345,15,2000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - At the dock, Luk''gar dead - phase 2'),
(32964,0,8,9,61,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Sentinel Aynasha - At the dock - stop to follow'),
(32964,0,9,0,61,0,100,0,0,0,0,0,0,80,3296400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - At the dock - farewell'),
(32964,0,10,0,59,0,100,0,1,0,0,0,0,41,200,20,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On timer 1 - back into the cage'),
(32964,0,11,12,11,0,100,0,0,0,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On respawn - quest giver'),
(32964,0,12,0,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - On respawn - phase 0');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=8 AND `SourceEntry`=32964 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,8,32964,0,0,29,1,33345,40,0,1,0,0,'','Sentinel Aynasha - farewell only when no living Luk''gar is within 40 yards');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=3296400;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3296400,9,0,0,0,0,100,0,500,500,0,0,0,66,0,0,0,0,0,0,12,1,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - turn to the player'),
(3296400,9,1,0,0,0,100,0,500,500,0,0,0,1,1,0,0,0,0,0,12,1,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - Say line 1'),
(3296400,9,2,0,0,0,100,0,7000,7000,0,0,0,1,2,0,0,0,0,0,12,1,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - Say line 2'),
(3296400,9,3,0,0,0,100,0,0,0,0,0,0,15,13510,0,0,0,0,0,18,60,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - quest credit 13510 for the players near'),
(3296400,9,4,0,0,0,100,0,8000,8000,0,0,0,1,3,0,0,0,0,0,12,1,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - Say line 3'),
(3296400,9,5,0,0,0,100,0,3000,3000,0,0,0,97,10,8,0,0,0,0,1,0,0,0,7910,-862,-1,0,'Sentinel Aynasha - Timed list - jump into the water'),
(3296400,9,6,0,0,0,100,0,4000,4000,0,0,0,41,200,60,0,0,0,0,1,0,0,0,0,0,0,0,'Sentinel Aynasha - Timed list - despawn');
-- 13605 The Last Refugee: Hollee did not leave the inn. She now follows the player to the Auberdine Refugee Camp; the credit comes in front of Elisa Steelhand.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33232);
DELETE FROM `creature_text` WHERE `CreatureID`=33232 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 33232,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Archaeologist Hollee' FROM `broadcast_text` WHERE `ID`=33378;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 33232,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Archaeologist Hollee' FROM `broadcast_text` WHERE `ID`=33379;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 33232,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Archaeologist Hollee' FROM `broadcast_text` WHERE `ID`=33393;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 33232,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Archaeologist Hollee' FROM `broadcast_text` WHERE `ID`=33396;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33232 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33232,0,0,1,19,0,100,0,13605,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Archaeologist Hollee - On quest 13605 accepted - store the player'),
(33232,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Archaeologist Hollee - On quest 13605 accepted - Say line 0'),
(33232,0,2,3,61,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - On quest 13605 accepted - no quest giver'),
(33232,0,3,4,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - On quest 13605 accepted - run'),
(33232,0,4,5,61,0,100,0,0,0,0,0,0,29,3,180,0,0,0,0,7,0,0,0,0,0,0,0,'Archaeologist Hollee - On quest 13605 accepted - follow the player'),
(33232,0,5,6,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - On quest 13605 accepted - phase 1'),
(33232,0,6,7,61,0,100,0,0,0,0,0,0,67,1,600000,600000,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - On quest 13605 accepted - back after 10 minutes at the latest'),
(33232,0,7,0,61,0,100,0,0,0,0,0,0,67,2,40000,40000,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - On quest 13605 accepted - timer 2 for a line on the way'),
(33232,0,8,9,75,1,100,0,0,33231,12,2000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - In the camp - phase 2'),
(33232,0,9,10,61,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Archaeologist Hollee - In the camp - stop to follow'),
(33232,0,10,11,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,12,1,0,0,0,0,0,0,'Archaeologist Hollee - In the camp - Say line 3'),
(33232,0,11,12,61,0,100,0,0,0,0,0,0,15,13605,0,0,0,0,0,18,60,0,0,0,0,0,0,'Archaeologist Hollee - In the camp - quest credit 13605 for the players near'),
(33232,0,12,0,61,0,100,0,0,0,0,0,0,41,15000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - In the camp - despawn'),
(33232,0,13,0,59,0,100,0,1,0,0,0,0,41,200,20,0,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - On timer 1 - back into the inn'),
(33232,0,14,0,59,1,100,0,2,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - On timer 2 - Say line 2'),
(33232,0,15,16,11,0,100,0,0,0,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - On respawn - quest giver'),
(33232,0,16,0,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archaeologist Hollee - On respawn - phase 0');
-- 13911 The Absent-Minded Prospector: Remtravel did not walk. He leads the player once around his own excavation and finds his journal where they started. ESTIMATE: the way (all points stand on the floor).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (34340,34343);
DELETE FROM `waypoints` WHERE `entry`=235900;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`point_comment`) VALUES
(235900,1,4657,566,23.2,NULL,0,0,0,'Prospector Remtravel'),
(235900,2,4666,550,23.7,NULL,0,0,0,'Prospector Remtravel'),
(235900,3,4673,537,22.6,NULL,0,0,0,'Prospector Remtravel'),
(235900,4,4660,532,23.5,NULL,0,5000,0,'Prospector Remtravel'),
(235900,5,4648,530,24.4,NULL,0,0,0,'Prospector Remtravel'),
(235900,6,4648,510,28.4,NULL,0,0,0,'Prospector Remtravel'),
(235900,7,4613,519,30.5,NULL,0,0,0,'Prospector Remtravel'),
(235900,8,4623,537,30.7,NULL,0,0,0,'Prospector Remtravel'),
(235900,9,4630,550,24.7,NULL,0,0,0,'Prospector Remtravel'),
(235900,10,4640,565,24,NULL,0,0,0,'Prospector Remtravel'),
(235900,11,4648.1,579.9,22.7,NULL,0,0,0,'Prospector Remtravel');
DELETE FROM `creature_text` WHERE `CreatureID`=34343 AND `GroupID` IN (0,1,2,3,4,5,6,7);
DELETE FROM `creature_text` WHERE `CreatureID`=34340 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34343,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Prospector Remtravel' FROM `broadcast_text` WHERE `ID`=34524;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34343,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Prospector Remtravel' FROM `broadcast_text` WHERE `ID`=34525;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34343,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Prospector Remtravel' FROM `broadcast_text` WHERE `ID`=34526;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34343,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Prospector Remtravel' FROM `broadcast_text` WHERE `ID`=34527;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34343,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Prospector Remtravel' FROM `broadcast_text` WHERE `ID`=34528;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34343,5,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Prospector Remtravel' FROM `broadcast_text` WHERE `ID`=34529;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34343,6,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Prospector Remtravel' FROM `broadcast_text` WHERE `ID`=34531;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34343,7,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Prospector Remtravel' FROM `broadcast_text` WHERE `ID`=34532;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34340,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Archaeologist Groff' FROM `broadcast_text` WHERE `ID`=34530;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34343 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10,11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34343,0,0,1,19,0,100,0,13911,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Prospector Remtravel - On quest 13911 accepted - store the player'),
(34343,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Prospector Remtravel - On quest 13911 accepted - Say line 0'),
(34343,0,2,0,61,0,100,0,0,0,0,0,0,67,1,5000,5000,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - On quest 13911 accepted - timer 1'),
(34343,0,3,4,59,0,100,0,1,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - On timer 1 - Say line 1'),
(34343,0,4,5,61,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - On timer 1 - no quest giver'),
(34343,0,5,0,61,0,100,0,0,0,0,0,0,53,0,235900,0,13911,0,0,12,1,0,0,0,0,0,0,'Prospector Remtravel - On timer 1 - walk, quest credit 13911 at the end'),
(34343,0,6,0,40,0,100,0,4,235900,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - At point 4 - Say line 2'),
(34343,0,7,0,40,0,100,0,6,235900,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - At point 6 - Say line 3'),
(34343,0,8,0,40,0,100,0,8,235900,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - At point 8 - Say line 4'),
(34343,0,9,0,40,0,100,0,10,235900,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - At point 10 - Say line 5'),
(34343,0,10,0,58,0,100,0,0,235900,0,0,0,80,3434300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - Back again - the journal'),
(34343,0,11,0,11,0,100,0,0,0,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - On respawn - quest giver');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=3434300;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3434300,9,0,0,0,0,100,0,3000,3000,0,0,0,1,0,0,0,0,0,0,10,316125,34340,0,0,0,0,0,'Prospector Remtravel - Timed list - Groff says line 0'),
(3434300,9,1,0,0,0,100,0,5000,5000,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - Timed list - Say line 6'),
(3434300,9,2,0,0,0,100,0,5000,5000,0,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - Timed list - Say line 7'),
(3434300,9,3,0,0,0,100,0,2000,2000,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prospector Remtravel - Timed list - quest giver');
-- 13514 The Ancients' Ire: nobody could use a Vengeful Protector, and no hut could be destroyed. A click on one of the two waiting protectors (43742) calls an own one (64602 summons 32851), which follows the player.
-- When it comes to one of the six huts at the edge of the vale, the hut burns: credit 33913 for the players near. The same hut counts again after 3 minutes. The trolls count by themselves (32858).
-- STAND-IN: originally the player steered the protector himself.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43742,32851,33913);
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=43742;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=43742;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (43742,64602,1,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=43742 AND `SourceEntry`=64602 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,43742,64602,0,0,47,0,13514,8,0,0,0,0,'','Vengeful Protector - click only while quest 13514 is in progress AND'),
(18,43742,64602,0,0,29,0,32851,30,0,1,0,0,'','Vengeful Protector - click only when no protector is with the player');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=32851 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33913 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(32851,0,0,1,54,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vengeful Protector - On summoned - aggressive'),
(32851,0,1,2,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vengeful Protector - On summoned - run'),
(32851,0,2,3,61,0,100,0,0,0,0,0,0,29,3,90,0,0,0,0,23,0,0,0,0,0,0,0,'Vengeful Protector - On summoned - follow the player'),
(32851,0,3,0,61,0,100,0,0,0,0,0,0,67,1,900000,900000,0,0,0,1,0,0,0,0,0,0,0,'Vengeful Protector - On summoned - timer 1'),
(32851,0,4,0,59,0,100,0,1,0,0,0,0,41,200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vengeful Protector - On timer 1 - despawn after 15 minutes'),
(33913,0,0,1,38,0,100,0,1,1,0,0,0,11,52855,2,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny - On data 1 1 - fire'),
(33913,0,1,0,61,0,100,0,0,0,0,0,0,67,1,120000,120000,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny - On data 1 1 - timer 1'),
(33913,0,2,0,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny - On timer 1 - fire out');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=-315841 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=-315845 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=-315857 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=-315866 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=-315877 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=-315882 AND `id` IN (0,1,2,3,4,5,6,7);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-315841,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315841) - On reset - phase 1'),
(-315841,0,1,2,75,1,100,0,0,32851,22,1000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315841) - Vengeful Protector within 22 yards - phase 2'),
(-315841,0,2,3,61,0,100,0,0,0,0,0,0,33,33913,0,0,0,0,0,18,45,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315841) - Vengeful Protector within 22 yards - quest credit'),
(-315841,0,3,4,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,33913,24,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315841) - Vengeful Protector within 22 yards - the others burn too'),
(-315841,0,4,5,61,0,100,0,0,0,0,0,0,11,52855,2,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315841) - Vengeful Protector within 22 yards - fire'),
(-315841,0,5,0,61,0,100,0,0,0,0,0,0,67,1,180000,180000,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315841) - Vengeful Protector within 22 yards - timer 1'),
(-315841,0,6,7,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315841) - On timer 1 - fire out'),
(-315841,0,7,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315841) - On timer 1 - phase 1'),
(-315845,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315845) - On reset - phase 1'),
(-315845,0,1,2,75,1,100,0,0,32851,22,1000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315845) - Vengeful Protector within 22 yards - phase 2'),
(-315845,0,2,3,61,0,100,0,0,0,0,0,0,33,33913,0,0,0,0,0,18,45,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315845) - Vengeful Protector within 22 yards - quest credit'),
(-315845,0,3,4,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,33913,24,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315845) - Vengeful Protector within 22 yards - the others burn too'),
(-315845,0,4,5,61,0,100,0,0,0,0,0,0,11,52855,2,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315845) - Vengeful Protector within 22 yards - fire'),
(-315845,0,5,0,61,0,100,0,0,0,0,0,0,67,1,180000,180000,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315845) - Vengeful Protector within 22 yards - timer 1'),
(-315845,0,6,7,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315845) - On timer 1 - fire out'),
(-315845,0,7,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315845) - On timer 1 - phase 1'),
(-315857,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315857) - On reset - phase 1'),
(-315857,0,1,2,75,1,100,0,0,32851,22,1000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315857) - Vengeful Protector within 22 yards - phase 2'),
(-315857,0,2,3,61,0,100,0,0,0,0,0,0,33,33913,0,0,0,0,0,18,45,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315857) - Vengeful Protector within 22 yards - quest credit'),
(-315857,0,3,4,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,33913,24,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315857) - Vengeful Protector within 22 yards - the others burn too'),
(-315857,0,4,5,61,0,100,0,0,0,0,0,0,11,52855,2,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315857) - Vengeful Protector within 22 yards - fire'),
(-315857,0,5,0,61,0,100,0,0,0,0,0,0,67,1,180000,180000,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315857) - Vengeful Protector within 22 yards - timer 1'),
(-315857,0,6,7,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315857) - On timer 1 - fire out'),
(-315857,0,7,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315857) - On timer 1 - phase 1'),
(-315866,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315866) - On reset - phase 1'),
(-315866,0,1,2,75,1,100,0,0,32851,22,1000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315866) - Vengeful Protector within 22 yards - phase 2'),
(-315866,0,2,3,61,0,100,0,0,0,0,0,0,33,33913,0,0,0,0,0,18,45,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315866) - Vengeful Protector within 22 yards - quest credit'),
(-315866,0,3,4,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,33913,24,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315866) - Vengeful Protector within 22 yards - the others burn too'),
(-315866,0,4,5,61,0,100,0,0,0,0,0,0,11,52855,2,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315866) - Vengeful Protector within 22 yards - fire'),
(-315866,0,5,0,61,0,100,0,0,0,0,0,0,67,1,180000,180000,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315866) - Vengeful Protector within 22 yards - timer 1'),
(-315866,0,6,7,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315866) - On timer 1 - fire out'),
(-315866,0,7,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315866) - On timer 1 - phase 1'),
(-315877,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315877) - On reset - phase 1'),
(-315877,0,1,2,75,1,100,0,0,32851,22,1000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315877) - Vengeful Protector within 22 yards - phase 2'),
(-315877,0,2,3,61,0,100,0,0,0,0,0,0,33,33913,0,0,0,0,0,18,45,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315877) - Vengeful Protector within 22 yards - quest credit'),
(-315877,0,3,4,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,33913,24,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315877) - Vengeful Protector within 22 yards - the others burn too'),
(-315877,0,4,5,61,0,100,0,0,0,0,0,0,11,52855,2,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315877) - Vengeful Protector within 22 yards - fire'),
(-315877,0,5,0,61,0,100,0,0,0,0,0,0,67,1,180000,180000,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315877) - Vengeful Protector within 22 yards - timer 1'),
(-315877,0,6,7,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315877) - On timer 1 - fire out'),
(-315877,0,7,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315877) - On timer 1 - phase 1'),
(-315882,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315882) - On reset - phase 1'),
(-315882,0,1,2,75,1,100,0,0,32851,22,1000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315882) - Vengeful Protector within 22 yards - phase 2'),
(-315882,0,2,3,61,0,100,0,0,0,0,0,0,33,33913,0,0,0,0,0,18,45,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315882) - Vengeful Protector within 22 yards - quest credit'),
(-315882,0,3,4,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,33913,24,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315882) - Vengeful Protector within 22 yards - the others burn too'),
(-315882,0,4,5,61,0,100,0,0,0,0,0,0,11,52855,2,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315882) - Vengeful Protector within 22 yards - fire'),
(-315882,0,5,0,61,0,100,0,0,0,0,0,0,67,1,180000,180000,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315882) - Vengeful Protector within 22 yards - timer 1'),
(-315882,0,6,7,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315882) - On timer 1 - fire out'),
(-315882,0,7,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Hut Fire Bunny (guid 315882) - On timer 1 - phase 1');
-- 13885 In Defense of Darkshore: the option of Orseus did nothing. It now calls the hippogryph (65372, 34375), which takes the player once over the woods of the quest map (quest_poi). Kathrena's words are shown as a notice, she stays in the grove (originally she flew along).
-- STAND-IN: the ward (65373) would need a vehicle bar on a mount that the server steers, no seat of the client data has both that is known for it;
-- the hippogryph therefore wards the animals by itself while it passes them. Seat (VehicleId 61, the Wintergarde Gryphon), height and speed are ESTIMATES.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (34375,34392);
UPDATE `creature_template` SET `VehicleId`=61 WHERE `entry`=34375;
DELETE FROM `creature_template_movement` WHERE `CreatureId`=34375;
INSERT INTO `creature_template_movement` (`CreatureId`,`HoverInitiallyEnabled`,`GravityInitiallyDisabled`,`Random`,`InteractionPauseTimer`) VALUES (34375,NULL,1,0,NULL);
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=10509 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10509 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10509,0,0,0,47,0,13885,8,0,0,0,0,'','Orseus - option only while quest 13885 is in progress');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34392 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34375 AND `id` IN (0,1,15,2,13,14,3,4,5,6,7,8,9,10,11,12);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34392,0,0,1,62,0,100,0,10509,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orseus - On gossip option 0 - close gossip'),
(34392,0,1,0,61,0,100,0,0,0,0,0,0,134,65372,2,0,0,0,0,7,0,0,0,0,0,0,0,'Orseus - On gossip option 0 - the player gets the Grove Hippogryph'),
(34375,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Grove Hippogryph - On summoned - passive'),
(34375,0,1,15,61,0,100,0,0,0,0,0,0,29,1,0,0,0,0,0,23,0,0,0,0,0,0,0,'Grove Hippogryph - On summoned - fly to the player'),
(34375,0,15,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Grove Hippogryph - On summoned - phase 1'),
(34375,0,2,0,60,1,100,0,3000,3000,2000,2000,0,86,65384,2,23,0,0,0,1,0,0,0,0,0,0,0,'Grove Hippogryph - Every 2 seconds without passenger - the player mounts'),
(34375,0,13,14,27,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Grove Hippogryph - On passenger - phase 2'),
(34375,0,14,3,61,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Grove Hippogryph - On passenger - stop to follow'),
(34375,0,3,0,61,0,100,0,0,0,0,0,0,53,1,235901,0,0,0,0,7,0,0,0,0,0,0,0,'Grove Hippogryph - On passenger - take off'),
(34375,0,4,0,28,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Grove Hippogryph - Passenger gone - despawn'),
(34375,0,5,0,40,0,100,0,1,235901,0,0,0,1,0,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - At point 1 - line 0 (words of Kathrena)'),
(34375,0,6,0,40,0,100,0,2,235901,0,0,0,80,3437500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grove Hippogryph - At point 2 - the deer'),
(34375,0,7,0,40,0,100,0,6,235901,0,0,0,1,3,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - At point 6 - line 3 (words of Kathrena)'),
(34375,0,8,0,40,0,100,0,8,235901,0,0,0,80,3437501,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grove Hippogryph - At point 8 - the moonstalkers'),
(34375,0,9,0,40,0,100,0,13,235901,0,0,0,80,3437502,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grove Hippogryph - At point 13 - the thistle bears'),
(34375,0,10,0,40,0,100,0,19,235901,0,0,0,1,6,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - At point 19 - line 6 (words of Kathrena)'),
(34375,0,11,12,58,0,100,0,0,235901,0,0,0,1,7,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Back again - line 7 (words of Kathrena)'),
(34375,0,12,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Grove Hippogryph - Back again - despawn');
DELETE FROM `creature_text` WHERE `CreatureID`=34375 AND `GroupID` IN (0,1,2,3,4,5,6,7);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34375,0,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Grove Hippogryph - words of Kathrena Winterwisp' FROM `broadcast_text` WHERE `ID`=34579;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34375,1,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Grove Hippogryph - words of Kathrena Winterwisp' FROM `broadcast_text` WHERE `ID`=34580;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34375,2,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Grove Hippogryph - words of Kathrena Winterwisp' FROM `broadcast_text` WHERE `ID`=34589;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34375,3,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Grove Hippogryph - words of Kathrena Winterwisp' FROM `broadcast_text` WHERE `ID`=34590;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34375,4,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Grove Hippogryph - words of Kathrena Winterwisp' FROM `broadcast_text` WHERE `ID`=34591;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34375,5,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Grove Hippogryph - words of Kathrena Winterwisp' FROM `broadcast_text` WHERE `ID`=34592;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34375,6,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Grove Hippogryph - words of Kathrena Winterwisp' FROM `broadcast_text` WHERE `ID`=34593;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 34375,7,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Grove Hippogryph - words of Kathrena Winterwisp' FROM `broadcast_text` WHERE `ID`=34594;
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=3437500;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3437500,9,0,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - line 1 (words of Kathrena)'),
(3437500,9,1,0,0,0,100,0,4000,4000,0,0,0,1,2,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - line 2 (words of Kathrena)'),
(3437500,9,2,0,0,0,100,0,1500,1500,0,0,0,33,34324,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Whitetail Deer'),
(3437500,9,3,0,0,0,100,0,1500,1500,0,0,0,33,34324,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Whitetail Deer'),
(3437500,9,4,0,0,0,100,0,1500,1500,0,0,0,33,34324,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Whitetail Deer'),
(3437500,9,5,0,0,0,100,0,1500,1500,0,0,0,33,34324,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Whitetail Deer'),
(3437500,9,6,0,0,0,100,0,1500,1500,0,0,0,33,34324,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Whitetail Deer'),
(3437500,9,7,0,0,0,100,0,1500,1500,0,0,0,33,34324,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Whitetail Deer'),
(3437500,9,8,0,0,0,100,0,1500,1500,0,0,0,33,34324,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Whitetail Deer'),
(3437500,9,9,0,0,0,100,0,1500,1500,0,0,0,33,34324,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Whitetail Deer');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=3437501;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3437501,9,0,0,0,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - line 4 (words of Kathrena)'),
(3437501,9,1,0,0,0,100,0,1500,1500,0,0,0,33,34325,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Moonstalker'),
(3437501,9,2,0,0,0,100,0,1500,1500,0,0,0,33,34325,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Moonstalker'),
(3437501,9,3,0,0,0,100,0,1500,1500,0,0,0,33,34325,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Moonstalker'),
(3437501,9,4,0,0,0,100,0,1500,1500,0,0,0,33,34325,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Moonstalker'),
(3437501,9,5,0,0,0,100,0,1500,1500,0,0,0,33,34325,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Moonstalker'),
(3437501,9,6,0,0,0,100,0,1500,1500,0,0,0,33,34325,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Moonstalker'),
(3437501,9,7,0,0,0,100,0,1500,1500,0,0,0,33,34325,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Moonstalker'),
(3437501,9,8,0,0,0,100,0,1500,1500,0,0,0,33,34325,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Moonstalker');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=3437502;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3437502,9,0,0,0,0,100,0,0,0,0,0,0,1,5,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - line 5 (words of Kathrena)'),
(3437502,9,1,0,0,0,100,0,1500,1500,0,0,0,33,34323,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Grizzled Thistle Bear'),
(3437502,9,2,0,0,0,100,0,1500,1500,0,0,0,33,34323,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Grizzled Thistle Bear'),
(3437502,9,3,0,0,0,100,0,1500,1500,0,0,0,33,34323,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Grizzled Thistle Bear'),
(3437502,9,4,0,0,0,100,0,1500,1500,0,0,0,33,34323,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Grizzled Thistle Bear'),
(3437502,9,5,0,0,0,100,0,1500,1500,0,0,0,33,34323,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Grizzled Thistle Bear'),
(3437502,9,6,0,0,0,100,0,1500,1500,0,0,0,33,34323,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Grizzled Thistle Bear'),
(3437502,9,7,0,0,0,100,0,1500,1500,0,0,0,33,34323,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Grizzled Thistle Bear'),
(3437502,9,8,0,0,0,100,0,1500,1500,0,0,0,33,34323,0,0,0,0,0,29,0,0,0,0,0,0,0,'Grove Hippogryph - Timed list - quest credit Grizzled Thistle Bear');
DELETE FROM `waypoints` WHERE `entry`=235901;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`point_comment`) VALUES
(235901,1,4990,150,75,NULL,18,0,0,'Grove Hippogryph'),
(235901,2,5060,110,92,NULL,18,0,1,'Grove Hippogryph'),
(235901,3,5150,70,98,NULL,18,0,1,'Grove Hippogryph'),
(235901,4,5273,50,92,NULL,18,0,1,'Grove Hippogryph'),
(235901,5,5400,100,70,NULL,18,0,1,'Grove Hippogryph'),
(235901,6,5500,184,60,NULL,18,0,1,'Grove Hippogryph'),
(235901,7,5566,254,60,NULL,18,0,1,'Grove Hippogryph'),
(235901,8,5500,370,55,NULL,18,0,1,'Grove Hippogryph'),
(235901,9,5422,481,50,NULL,18,0,1,'Grove Hippogryph'),
(235901,10,5300,470,52,NULL,18,0,1,'Grove Hippogryph'),
(235901,11,5201,457,55,NULL,18,0,1,'Grove Hippogryph'),
(235901,12,5104,442,72,NULL,18,0,1,'Grove Hippogryph'),
(235901,13,5043,499,60,NULL,18,0,1,'Grove Hippogryph'),
(235901,14,4940,490,55,NULL,18,0,1,'Grove Hippogryph'),
(235901,15,4827,475,58,NULL,18,0,1,'Grove Hippogryph'),
(235901,16,4736,466,68,NULL,18,0,1,'Grove Hippogryph'),
(235901,17,4688,380,80,NULL,18,0,1,'Grove Hippogryph'),
(235901,18,4600,350,85,NULL,18,0,1,'Grove Hippogryph'),
(235901,19,4450,330,102,NULL,18,0,1,'Grove Hippogryph'),
(235901,20,4390,220,102,NULL,18,0,1,'Grove Hippogryph'),
(235901,21,4450,120,105,NULL,18,0,1,'Grove Hippogryph'),
(235901,22,4600,120,102,NULL,18,0,1,'Grove Hippogryph'),
(235901,23,4762,170,95,NULL,18,0,1,'Grove Hippogryph'),
(235901,24,4874,183,85,NULL,18,0,1,'Grove Hippogryph'),
(235901,25,4950,160,66,NULL,18,0,1,'Grove Hippogryph'),
(235901,26,4970,149,52.5,NULL,18,0,0,'Grove Hippogryph');

-- ---------------------------------------------------------------------------
-- Azshara (Horde)
-- ---------------------------------------------------------------------------
-- 26374 Ready the Ground Troops: a click on an AWOL Grunt (42646) had no effect. The grunt answers, counts (42893) and leaves.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42646);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=42646 AND `SourceEntry`=80017 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,42646,80017,0,0,47,0,26374,8,0,0,0,0,'','AWOL Grunt - click only while quest 26374 is in progress');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=42646 AND `id` IN (0,1,2,3,4,5,6);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42646,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'AWOL Grunt - On reset - phase 1'),
(42646,0,1,2,73,1,100,0,0,0,0,0,0,33,42893,0,0,0,0,0,7,0,0,0,0,0,0,0,'AWOL Grunt - On spellclick - quest credit'),
(42646,0,2,3,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'AWOL Grunt - On spellclick - phase 2'),
(42646,0,3,4,61,0,100,0,0,0,0,0,0,28,80109,0,0,0,0,0,1,0,0,0,0,0,0,0,'AWOL Grunt - On spellclick - no longer drunk'),
(42646,0,4,5,61,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'AWOL Grunt - On spellclick - look at the player'),
(42646,0,5,6,61,0,100,0,0,0,0,0,0,88,4264600,4264603,0,0,0,0,1,0,0,0,0,0,0,0,'AWOL Grunt - On spellclick - answer and leave'),
(42646,0,6,0,61,0,100,0,0,0,0,0,0,41,6000,90,0,0,0,0,1,0,0,0,0,0,0,0,'AWOL Grunt - On spellclick - despawn');
UPDATE `creature_text` SET `BroadcastTextId`=42806 WHERE `CreatureID`=42646 AND `GroupID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=42811 WHERE `CreatureID`=42646 AND `GroupID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=42804 WHERE `CreatureID`=42646 AND `GroupID`=2;
UPDATE `creature_text` SET `BroadcastTextId`=42810 WHERE `CreatureID`=42646 AND `GroupID`=3;
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=4264600;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4264600,9,0,0,0,0,100,0,800,800,0,0,0,1,0,0,0,0,0,0,21,20,0,0,0,0,0,0,'AWOL Grunt - Timed list - Say line 0'),
(4264600,9,1,0,0,0,100,0,2700,2700,0,0,0,114,70,0,0,0,0,0,1,0,0,0,0,-12,0,0,'AWOL Grunt - Timed list - Run away');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=4264601;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4264601,9,0,0,0,0,100,0,800,800,0,0,0,1,1,0,0,0,0,0,21,20,0,0,0,0,0,0,'AWOL Grunt - Timed list - Say line 1'),
(4264601,9,1,0,0,0,100,0,2700,2700,0,0,0,114,70,0,0,0,0,0,1,0,0,0,0,-12,0,0,'AWOL Grunt - Timed list - Run away');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=4264602;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4264602,9,0,0,0,0,100,0,800,800,0,0,0,1,2,0,0,0,0,0,21,20,0,0,0,0,0,0,'AWOL Grunt - Timed list - Say line 2'),
(4264602,9,1,0,0,0,100,0,2700,2700,0,0,0,114,70,0,0,0,0,0,1,0,0,0,0,-12,0,0,'AWOL Grunt - Timed list - Run away');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=4264603;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4264603,9,0,0,0,0,100,0,800,800,0,0,0,1,3,0,0,0,0,0,21,20,0,0,0,0,0,0,'AWOL Grunt - Timed list - Say line 3'),
(4264603,9,1,0,0,0,100,0,2700,2700,0,0,0,114,70,0,0,0,0,0,1,0,0,0,0,-12,0,0,'AWOL Grunt - Timed list - Run away');
-- 14430 Hacking the Construct: the Arcane Construct (36599) had a text but no answer to choose.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (36599);
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10825 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10825,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,0,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36528;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10825 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10825,0,0,0,47,0,14430,8,0,0,0,0,'','Arcane Construct - option only while quest 14430 is in progress');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=36599 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36599,0,0,1,62,0,100,0,10825,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Arcane Construct - On gossip option 0 - close gossip'),
(36599,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Arcane Construct - On gossip option 0 - line 0'),
(36599,0,2,0,61,0,100,0,0,0,0,0,0,15,14430,0,0,0,0,0,7,0,0,0,0,0,0,0,'Arcane Construct - On gossip option 0 - quest credit');
DELETE FROM `creature_text` WHERE `CreatureID`=36599 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 36599,0,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Arcane Construct - hacked' FROM `broadcast_text` WHERE `ID`=36535;
-- 14477 Push the Button!: there was no button. The Goblin Detonator (196870, a button with a quest lock) stands at the place of the quest map, beside Bombardier Captain Smooks. The charges at the southern tower of Talrendis Point blow up.
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (196870);
DELETE FROM `gameobject` WHERE `guid` IN (471890);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(471890,196870,1,16,3137,1,169,2596,-4168,158.65,0,0,0,0,1,30,255,1); -- Goblin Detonator
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=196870 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,196870,1,0,47,0,14477,8,0,0,0,0,'','Goblin Detonator - only while quest 14477 is in progress');
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND `entryorguid`=196870 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(196870,1,0,1,64,0,100,0,0,0,0,0,0,15,14477,0,0,0,0,0,7,0,0,0,0,0,0,0,'Goblin Detonator - On use - quest credit'),
(196870,1,1,0,61,0,100,0,0,0,0,0,0,80,19687000,2,0,0,0,0,1,0,0,0,0,0,0,0,'Goblin Detonator - On use - the charges blow up');
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=19687000;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(19687000,9,0,0,0,0,100,0,500,500,0,0,0,86,69111,2,11,36654,100,0,11,36654,100,0,0,0,0,0,'Goblin Detonator - Timed list - explosions at the tower'),
(19687000,9,1,0,0,0,100,0,1500,1500,0,0,0,86,69111,2,11,36654,100,0,11,36654,100,0,0,0,0,0,'Goblin Detonator - Timed list - explosions at the tower');
-- 24452 Profitability Scouting: the area trigger 5606 at High Priestess Silthera belongs to a phase that nobody enters. Players who come within 15 yards of her have found the heart; this also works under the stealth field.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=36873 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36873,0,3,0,60,0,100,0,2000,2000,2000,2000,0,15,24452,0,0,0,0,0,18,15,0,0,0,0,0,0,'High Priestess Silthera - Every 2 seconds - quest credit for players within 15 yards');

-- ---------------------------------------------------------------------------
-- Azshara: the shredders of Labor Captain Grabbit (14134, 14135, 14146, 14155)
-- ---------------------------------------------------------------------------
-- The Reprogrammed Shredder (35129) and the Backup Shredder (35196) had no vehicle id and no spells, so nobody could ride them.
-- Vehicle 377 belongs to the Warsong Shredder, which has the same model (ESTIMATE). Buzzsaw, collect lumber, grenade launcher and recharge are the spells of the quest texts.
UPDATE `creature_template` SET `VehicleId`=377,`npcflag`=`npcflag`|16777216,`spell1`=66811,`spell2`=66795,`spell3`=66893,`spell4`=66937 WHERE `entry` IN (35129,35196);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (35129,35196);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (35129,66787,1,0),(35196,66787,1,0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (35129,35196);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=35196 AND `SourceEntry`=66787 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,35196,66787,0,0,47,0,14134,8,0,0,0,0,'','Backup Shredder - ride while quest 14134 is in progress'),
(18,35196,66787,0,1,47,0,14135,8,0,0,0,0,'','Backup Shredder - ride while quest 14135 is in progress'),
(18,35196,66787,0,2,47,0,14146,8,0,0,0,0,'','Backup Shredder - ride while quest 14146 is in progress'),
(18,35196,66787,0,3,47,0,14155,8,0,0,0,0,'','Backup Shredder - ride while quest 14155 is in progress');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=6 AND `SourceEntry`=66811 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,6,66811,0,0,31,0,3,35162,0,0,0,0,'','Buzzsaw - effect 1 and 2 hit an Azshara Sapling OR'),
(13,6,66811,0,1,31,0,3,35198,0,0,0,0,'','Buzzsaw - effect 1 and 2 hit the Talrendis Ancient');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=35129 AND `id` IN (0,1,2,3,4,5);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=35196 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=35111 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35129,0,0,0,27,0,100,512,0,0,0,0,0,74,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reprogrammed Shredder - On passenger - remove timer 1'),
(35129,0,1,0,28,0,100,512,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,'Reprogrammed Shredder - Passenger gone - timer 1'),
(35129,0,2,0,59,0,100,0,1,0,0,0,0,41,500,20,0,0,0,0,1,0,0,0,0,0,0,0,'Reprogrammed Shredder - On timer 1 - despawn'),
(35196,0,0,0,27,0,100,512,0,0,0,0,0,74,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Backup Shredder - On passenger - remove timer 1'),
(35196,0,1,0,28,0,100,512,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,'Backup Shredder - Passenger gone - timer 1'),
(35196,0,2,0,59,0,100,0,1,0,0,0,0,41,500,20,0,0,0,0,1,0,0,0,0,0,0,0,'Backup Shredder - On timer 1 - despawn'),
(35129,0,3,4,54,0,100,0,0,0,0,0,0,67,2,1000,1000,0,0,0,1,0,0,0,0,0,0,0,'Reprogrammed Shredder - On summoned - timer 2'),
(35129,0,4,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,'Reprogrammed Shredder - On summoned - timer 1'),
(35129,0,5,0,59,0,100,0,2,0,0,0,0,86,66787,2,23,0,0,0,1,0,0,0,0,0,0,0,'Reprogrammed Shredder - On timer 2 - the player hops in'),
(35111,0,2,3,73,0,100,0,0,0,0,0,0,33,35111,0,0,0,0,0,7,0,0,0,0,0,0,0,'Runaway Shredder - On spellclick - quest credit'),
(35111,0,3,0,61,0,100,0,0,0,0,0,0,41,500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Runaway Shredder - On spellclick - despawn');
DELETE FROM `creature_addon` WHERE `guid` IN (472410,472411);
DELETE FROM `creature` WHERE `guid` IN (472410,472411);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(472410,35196,1,16,4745,1,169,2543,-4876,147.3,0.2,30,0,0), -- Backup Shredder, Rear Gate
(472411,35196,1,16,4745,1,169,2538,-4870,148.3,0.2,30,0,0); -- Backup Shredder, Rear Gate
-- 14135 Up a Tree: a felled Azshara Sapling (35162) lets three Talrendis Snipers (35149) out, who attack the nearest player. A sapling can also be cut down by a click, for players without a shredder (STAND-IN, the lumber by click of an earlier repair now only comes for quest 14134).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=35162 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=35162 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,35162,0,0,47,0,14134,8,0,0,0,0,'','Azshara Sapling - lumber by click only while quest 14134 is in progress'),
(22,3,35162,0,0,47,0,14135,8,0,0,0,0,'','Azshara Sapling - sniper by click only while quest 14135 is in progress');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=35162 AND `id` IN (2,3,4,5,6,7,8)) OR (`entryorguid`=35149 AND `id`=2));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35162,0,2,3,64,0,100,0,0,0,0,0,0,12,35149,4,60000,0,0,0,1,0,0,0,0,0,0,0,'Azshara Sapling - On click - summon Talrendis Sniper'),
(35162,0,3,4,61,0,100,0,0,0,0,0,0,12,35149,4,60000,0,0,0,1,0,0,0,1.5,1.5,0,0,'Azshara Sapling - On click - summon Talrendis Sniper'),
(35162,0,4,5,61,0,100,0,0,0,0,0,0,12,35149,4,60000,0,0,0,1,0,0,0,-1.5,1.5,0,0,'Azshara Sapling - On click - summon Talrendis Sniper'),
(35162,0,5,0,61,0,100,0,0,0,0,0,0,41,500,60,0,0,0,0,1,0,0,0,0,0,0,0,'Azshara Sapling - On click - despawn'),
(35162,0,6,7,6,0,100,0,0,0,0,0,0,12,35149,4,60000,0,0,0,1,0,0,0,0,0,0,0,'Azshara Sapling - On death - summon Talrendis Sniper'),
(35162,0,7,8,61,0,100,0,0,0,0,0,0,12,35149,4,60000,0,0,0,1,0,0,0,1.5,1.5,0,0,'Azshara Sapling - On death - summon Talrendis Sniper'),
(35162,0,8,0,61,0,100,0,0,0,0,0,0,12,35149,4,60000,0,0,0,1,0,0,0,-1.5,1.5,0,0,'Azshara Sapling - On death - summon Talrendis Sniper'),
(35149,0,2,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,40,0,0,0,0,0,0,'Talrendis Sniper - On summoned - attack the nearest player');
-- 14146 Defend the Gates!: no Talrendis Raider (35177) stood anywhere. They attack the Rear Gate in phase 170, which players enter only while the quest is in progress. Number and places are ESTIMATES inside the area of the quest map.
DELETE FROM `phase_area` WHERE `AreaId`=4745 AND `PhaseId` IN (169,170);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(4745,169,'Azshara - Orgrimmar Rear Gate - Default phase'),
(4745,170,'Azshara - Orgrimmar Rear Gate - Phase 170: attack of the Talrendis Raiders, quest 14146');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=170 AND `SourceEntry`=4745 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,170,4745,0,0,47,0,14146,8,0,0,0,0,'','Orgrimmar Rear Gate - phase 170 while quest 14146 is in progress');
DELETE FROM `creature_addon` WHERE `guid` IN (472412,472413,472414,472415,472416,472417,472418,472419,472420,472421,472422,472423);
DELETE FROM `creature` WHERE `guid` IN (472412,472413,472414,472415,472416,472417,472418,472419,472420,472421,472422,472423);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(472412,35177,1,16,4745,1,170,2572,-4900,144.1,3,20,3,1), -- Talrendis Raider
(472413,35177,1,16,4745,1,170,2578,-4862,139.1,3,20,3,1), -- Talrendis Raider
(472414,35177,1,16,4745,1,170,2562,-4826,148.5,3,20,3,1), -- Talrendis Raider
(472415,35177,1,16,4745,1,170,2592,-4872,134.6,3,20,3,1), -- Talrendis Raider
(472416,35177,1,16,4745,1,170,2590,-4900,133,3,20,3,1), -- Talrendis Raider
(472417,35177,1,16,4745,1,170,2570,-4920,139.4,3,20,3,1), -- Talrendis Raider
(472418,35177,1,16,4745,1,170,2600,-4850,145,3,20,3,1), -- Talrendis Raider
(472419,35177,1,16,4745,1,170,2612,-4822,137.1,3,20,3,1), -- Talrendis Raider
(472420,35177,1,16,4745,1,170,2585,-4835,147.6,3,20,3,1), -- Talrendis Raider
(472421,35177,1,16,4745,1,170,2560,-4880,143.2,3,20,3,1), -- Talrendis Raider
(472422,35177,1,16,4745,1,170,2560,-4940,139.4,3,20,3,1), -- Talrendis Raider
(472423,35177,1,16,4745,1,170,2620.5,-4780,140.8,3,20,3,1); -- Talrendis Raider
-- 14155 Arborcide: Labor Captain Grabbit offers the quest himself (35195, his copy for the attack, stands nowhere). The Talrendis Ancient (35198) was friendly to everybody and could not be fought; he is now neutral (faction 7), as he greets even his attacker as a friend.
UPDATE `creature_template` SET `faction`=7,`npcflag`=0 WHERE `entry`=35198;
-- As an enemy he no longer hands out the order for his own felling, Grabbit does (without the flag the row only gives a database error).
DELETE FROM `creature_queststarter` WHERE `id`=35198 AND `quest`=14155;
DELETE FROM `creature_queststarter` WHERE `id`=35086 AND `quest`=14155;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (35086,14155);
-- 14165 Stone Cold: the stonified Mountainfoot Miners (35257) could not be taken. A click picks one up (67032 Goblin Tote, the player becomes vehicle 464), near Horzak Zignibble he is put down and counts.
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=35257;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=35257;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (35257,67032,1,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=35257 AND `SourceEntry`=67032 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,35257,67032,0,0,47,0,14165,8,0,0,0,0,'','Mountainfoot Miner - pick up only while quest 14165 is in progress AND'),
(18,35257,67032,0,0,1,0,67032,0,0,1,0,0,'','Mountainfoot Miner - pick up only one at a time');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=35257 AND `id` IN (2,3,4,5,6,7,8,9,10,11,12);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35257,0,2,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mountainfoot Miner - On reset - phase 1'),
(35257,0,3,4,73,1,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mountainfoot Miner - On spellclick - store the player'),
(35257,0,4,5,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mountainfoot Miner - On spellclick - phase 2'),
(35257,0,5,6,61,0,100,0,0,0,0,0,0,67,1,500,500,0,0,0,1,0,0,0,0,0,0,0,'Mountainfoot Miner - On spellclick - timer 1'),
(35257,0,6,0,61,0,100,0,0,0,0,0,0,67,2,600000,600000,0,0,0,1,0,0,0,0,0,0,0,'Mountainfoot Miner - On spellclick - timer 2'),
(35257,0,7,0,59,0,100,0,1,0,0,0,0,11,46598,2,0,0,0,0,12,1,0,0,0,0,0,0,'Mountainfoot Miner - On timer 1 - carried by the player'),
(35257,0,8,0,59,0,100,0,2,0,0,0,0,41,500,30,0,0,0,0,1,0,0,0,0,0,0,0,'Mountainfoot Miner - On timer 2 - despawn after 10 minutes'),
(35257,0,9,10,75,2,100,0,0,35091,12,1000,0,15,14165,0,0,0,0,0,18,6,0,0,0,0,0,0,'Mountainfoot Miner - Near Horzak Zignibble - quest credit'),
(35257,0,10,11,61,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mountainfoot Miner - Near Horzak Zignibble - phase 3'),
(35257,0,11,12,61,0,100,0,0,0,0,0,0,28,67032,0,0,0,0,0,18,6,0,0,0,0,0,0,'Mountainfoot Miner - Near Horzak Zignibble - put down'),
(35257,0,12,0,61,0,100,0,0,0,0,0,0,41,4000,30,0,0,0,0,1,0,0,0,0,0,0,0,'Mountainfoot Miner - Near Horzak Zignibble - despawn');

-- ---------------------------------------------------------------------------
-- Azshara: Azuregos (14389, 14390, 14391)
-- ---------------------------------------------------------------------------
-- 14389 Wasn't It Obvious?: the portal (196474, 69814 -> 68744) had no destination, Azuregos' spirit (36436) and the spirit healer Anara (37040) stood nowhere.
-- Both now stand at the place of the quest map, visible only during the three quests (phase 170). The portal drops the player beside them; slow fall is part of the spell. Height of the fall and the place of Anara are ESTIMATES.
-- STAND-IN: the player does not become a ghost (69812), so he does not need Anara to return to life.
DELETE FROM `spell_target_position` WHERE `ID`=68744 AND `EffectIndex`=0;
INSERT INTO `spell_target_position` (`ID`,`EffectIndex`,`MapID`,`PositionX`,`PositionY`,`PositionZ`,`Orientation`,`VerifiedBuild`) VALUES (68744,0,1,3922,-4891,190,4.3,0);
DELETE FROM `phase_area` WHERE `AreaId`=1224 AND `PhaseId` IN (169,170);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(1224,169,'Azshara - Azuregos\' resting place - Default phase'),
(1224,170,'Azshara - Azuregos\' resting place - Phase 170: spirit of Azuregos, quests 14389 to 14391');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=170 AND `SourceEntry`=1224 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,170,1224,0,0,47,0,14389,10,0,0,0,0,'','Spirit of Azuregos - quest 14389 is taken OR'),
(26,170,1224,0,1,47,0,14389,64,0,0,0,0,'','Spirit of Azuregos - quest 14389 is done AND'),
(26,170,1224,0,1,47,0,14391,64,0,1,0,0,'','Spirit of Azuregos - quest 14391 is not done');
DELETE FROM `creature_addon` WHERE `guid` IN (472430,472431);
DELETE FROM `creature` WHERE `guid` IN (472430,472431);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(472430,36436,1,16,1224,1,170,3912,-4912,149.5,1.0,120,0,0), -- Spirit of Azuregos
(472431,37040,1,16,1224,1,170,3916,-4908,150.0,4.0,120,0,0); -- Anara
-- 14390 Easy is Boring: the whole talk is in the client texts (36857 to 36878), one menu per answer. The first text of the menu is not known, it is the neutral greeting (ESTIMATE).
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36858 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15086;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36860 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15087;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36862 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15088;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36864 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15089;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36866 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15090;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36868 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15091;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36870 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15092;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36872 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15093;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36874 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15094;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36876 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15095;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=36878 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15096;
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID`=50429 SET n.`text0_0`=b.`Text`,n.`text0_1`=b.`Text1`,n.`BroadcastTextID0`=b.`ID`,n.`Probability0`=1 WHERE n.`ID`=15085;
DELETE FROM `gossip_menu_option` WHERE `MenuID` BETWEEN 10862 AND 10872 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10862,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10863,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36857;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10863,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10864,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36859;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10864,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10865,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36861;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10865,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10866,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36863;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10866,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10867,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36865;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10867,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10868,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36867;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10868,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10869,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36869;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10869,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10870,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36871;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10870,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10871,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36873;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10871,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10872,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36875;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) SELECT 10872,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,10873,0,0,0,'',0,0 FROM `broadcast_text` WHERE `ID`=36877;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (36436);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10862 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10862,0,0,0,47,0,14390,8,0,0,0,0,'','Spirit of Azuregos - option only while quest 14390 is in progress');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=36436 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36436,0,0,0,62,0,100,0,10872,0,0,0,0,15,14390,0,0,0,0,0,7,0,0,0,0,0,0,0,'Spirit of Azuregos - On the last gossip option - quest credit'),
(36436,0,1,2,60,0,100,0,3000,3000,3000,3000,0,28,68744,0,0,0,0,0,18,40,0,0,0,0,0,0,'Spirit of Azuregos - Every 3 seconds - the players have left the portal'),
(36436,0,2,0,61,0,100,0,0,0,0,0,0,15,14389,0,0,0,0,0,18,30,0,0,0,0,0,0,'Spirit of Azuregos - Every 3 seconds - quest 14389: found');

-- ---------------------------------------------------------------------------
-- Ashenvale (Alliance): the rod of Dartol, behind 26480
-- ---------------------------------------------------------------------------
-- 13989 King of the Foulweald: the banner (46777, spell 65740) can only be planted on the Foulweald Totem Mound (178206, spell focus 1063), which stood nowhere, and the planted banner (195143) did nothing.
-- The banner now calls the same waves and Chief Murgut (12918) as Senani's Banner (178205) of the Horde quest 6621, the furbolgs come to it.
-- Two banners stood on the mound for ever although nobody had planted them. They would call the waves by themselves, so they are gone; their place is the place of the mound.
DELETE FROM `gameobject` WHERE `guid` IN (206489,206490) AND `id`=195143;
DELETE FROM `gameobject` WHERE `guid` IN (471902);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(471902,178206,1,331,2359,1,169,2232.5,-1551.4,92.98,0,0,0,0,1,300,255,1); -- Foulweald Totem Mound
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=195143;
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND `entryorguid`=195143 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=3743 AND `id`=10) OR (`entryorguid`=3749 AND `id`=10) OR (`entryorguid`=3750 AND `id`=10) OR (`entryorguid`=12918 AND `id`=10));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(195143,1,0,0,1,0,100,1,5000,5000,0,0,0,80,17820500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodtooth Banner - Out of Combat - the furbolgs come (No Repeat)'),
(3743,0,10,0,1,0,100,0,2000,2000,20000,20000,0,69,2,0,0,0,0,0,20,195143,100,0,0,0,0,0,'Foulweald Warrior - Out of Combat - move to the Bloodtooth Banner'),
(3749,0,10,0,1,0,100,0,2000,2000,20000,20000,0,69,2,0,0,0,0,0,20,195143,100,0,0,0,0,0,'Foulweald Ursa - Out of Combat - move to the Bloodtooth Banner'),
(3750,0,10,0,1,0,100,0,2000,2000,20000,20000,0,69,2,0,0,0,0,0,20,195143,100,0,0,0,0,0,'Foulweald Totemic - Out of Combat - move to the Bloodtooth Banner'),
(12918,0,10,0,1,0,100,0,2000,2000,20000,20000,0,69,2,0,0,0,0,0,20,195143,100,0,0,0,0,0,'Chief Murgut - Out of Combat - move to the Bloodtooth Banner');
-- 26482 True Power of the Rod: the talk with Ota Wen (34618) ended without the credit "Furbolg uprising started".
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34618;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34618 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34618,0,0,0,62,0,100,0,10539,0,0,0,0,15,26482,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ota Wen - On gossip option 0 of the second menu - quest credit 26482');

-- ---------------------------------------------------------------------------
-- Ashenvale (Horde): Splintertree
-- ---------------------------------------------------------------------------
-- 13815 Making Stumps: the Splintertree Axe needs the spell focus 1606 (194906), which stood nowhere. One stands now at every Ashenvale Oak Bunny (34138). The size is doubled because the core takes it as a diameter and the trunk is in the way.
UPDATE `gameobject_template` SET `Data1`=12 WHERE `entry`=194906;
DELETE FROM `gameobject` WHERE `guid` IN (471891,471892,471893,471894,471895,471896,471897,471898,471899);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(471891,194906,1,331,437,1,169,2641.6,-3289.4,136.9,0,0,0,0,1,300,255,1), -- Ashenvale Oak Spell Focus
(471892,194906,1,331,437,1,169,2638.2,-3343.1,126.8,0,0,0,0,1,300,255,1), -- Ashenvale Oak Spell Focus
(471893,194906,1,331,437,1,169,2575,-3289.4,131.3,0,0,0,0,1,300,255,1), -- Ashenvale Oak Spell Focus
(471894,194906,1,331,437,1,169,2539.2,-3257.9,129.8,0,0,0,0,1,300,255,1), -- Ashenvale Oak Spell Focus
(471895,194906,1,331,437,1,169,2429.2,-3121.6,125.3,0,0,0,0,1,300,255,1), -- Ashenvale Oak Spell Focus
(471896,194906,1,331,437,1,169,2369.7,-3230.8,108.9,0,0,0,0,1,300,255,1), -- Ashenvale Oak Spell Focus
(471897,194906,1,331,437,1,169,2311.3,-3127.1,122.1,0,0,0,0,1,300,255,1), -- Ashenvale Oak Spell Focus
(471898,194906,1,331,437,1,169,2300.6,-3071.3,122.9,0,0,0,0,1,300,255,1), -- Ashenvale Oak Spell Focus
(471899,194906,1,331,437,1,169,2283.5,-3221.1,111.6,0,0,0,0,1,300,255,1); -- Ashenvale Oak Spell Focus
-- 13653 Crisis at Splintertree: the option of Gorka (33421) did nothing. She now accompanies the player to Kadrak at the Mor'shan Ramparts (the credit comes there).
-- STAND-IN: originally both rode through the enemy lines on a kodo.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33421);
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE (`MenuID`=10342 AND `OptionID`=0) OR (`MenuID`=10331 AND `OptionID`=1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10342 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10331 AND `SourceEntry`=1 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10342,0,0,0,47,0,13653,8,0,0,0,0,'','Gorka - option only while quest 13653 is in progress'),
(15,10331,1,0,0,47,0,13712,8,0,0,0,0,'','Kadrak - option only while quest 13712 is in progress AND'),
(15,10331,1,0,0,29,0,34007,40,0,1,0,0,'','Kadrak - option only when Brutusk is not here yet');
DELETE FROM `creature_text` WHERE `CreatureID`=33421 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID`=8582 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 33421,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gorka' FROM `broadcast_text` WHERE `ID`=33593;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 8582,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Kadrak' FROM `broadcast_text` WHERE `ID`=34049;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33421 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33421,0,0,1,62,0,100,0,10342,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gorka - On gossip option 0 - close gossip'),
(33421,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gorka - On gossip option 0 - Say line 0'),
(33421,0,2,3,61,0,100,0,0,0,0,0,0,83,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gorka - On gossip option 0 - no gossip, no quest giver'),
(33421,0,3,4,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gorka - On gossip option 0 - run'),
(33421,0,4,5,61,0,100,0,0,0,0,0,0,29,3,180,0,0,0,0,7,0,0,0,0,0,0,0,'Gorka - On gossip option 0 - accompany the player'),
(33421,0,5,6,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gorka - On gossip option 0 - phase 1'),
(33421,0,6,0,61,0,100,0,0,0,0,0,0,67,1,900000,900000,0,0,0,1,0,0,0,0,0,0,0,'Gorka - On gossip option 0 - back after 15 minutes at the latest'),
(33421,0,7,8,75,1,100,0,0,8582,20,1000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gorka - Near Kadrak - phase 2'),
(33421,0,8,9,61,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Gorka - Near Kadrak - stop to follow'),
(33421,0,9,10,61,0,100,0,0,0,0,0,0,33,33507,0,0,0,0,0,18,60,0,0,0,0,0,0,'Gorka - Near Kadrak - quest credit for the players near'),
(33421,0,10,0,61,0,100,0,0,0,0,0,0,41,10000,20,0,0,0,0,1,0,0,0,0,0,0,0,'Gorka - Near Kadrak - despawn'),
(33421,0,11,0,59,0,100,0,1,0,0,0,0,41,200,5,0,0,0,0,1,0,0,0,0,0,0,0,'Gorka - On timer 1 - back to Splintertree'),
(33421,0,12,13,11,0,100,0,0,0,0,0,0,82,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gorka - On respawn - gossip and quest giver'),
(33421,0,13,0,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gorka - On respawn - phase 0');
-- 13712 To the Rescue!: the option of Kadrak (8582) did nothing. Brutusk (34007) comes to the player and accompanies him to Kadrak at Splintertree Post (33837), where the credit comes.
-- STAND-IN: originally Kadrak and the player rode there on Brutusk.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (8582,34007);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=8582 AND `id` IN (1,2,3);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34007 AND `id` IN (0,1,2,3,4,5,6,7,8);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8582,0,1,2,62,0,100,0,10331,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kadrak - On gossip option 1 - close gossip'),
(8582,0,2,3,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kadrak - On gossip option 1 - Say line 0'),
(8582,0,3,0,61,0,100,0,0,0,0,0,0,12,34007,3,900000,0,0,0,8,0,0,0,1193.58,-2258.65,91.67,0.35,'Kadrak - On gossip option 1 - summon Brutusk'),
(34007,0,0,1,54,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brutusk - On summoned - run'),
(34007,0,1,2,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brutusk - On summoned - passive'),
(34007,0,2,3,61,0,100,0,0,0,0,0,0,29,3,90,0,0,0,0,21,80,0,0,0,0,0,0,'Brutusk - On summoned - accompany the player'),
(34007,0,3,8,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brutusk - On summoned - phase 1'),
(34007,0,8,0,61,0,100,0,0,0,0,0,0,18,512,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brutusk - On summoned - not attacked by the soldiers at the road (he cannot defend himself)'),
(34007,0,4,5,75,1,100,0,0,33837,25,1000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brutusk - Near Kadrak at Splintertree Post - phase 2'),
(34007,0,5,6,61,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Brutusk - Near Kadrak at Splintertree Post - stop to follow'),
(34007,0,6,7,61,0,100,0,0,0,0,0,0,33,34007,0,0,0,0,0,18,60,0,0,0,0,0,0,'Brutusk - Near Kadrak at Splintertree Post - quest credit for the players near'),
(34007,0,7,0,61,0,100,0,0,0,0,0,0,41,20000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brutusk - Near Kadrak at Splintertree Post - despawn');
-- 13798 Rain of Destruction: the Accursed Ore needs the spell focus 1605 (194650) of the guard towers, which stood nowhere, and nothing attacked the post.
-- The two towers have it now (places of the guards on top). During the quest night elves and Raging Ancients attack from the west (phase 170). Where the ore lands, Draaka's projectile strikes after a moment: the attackers within 12 yards die and count.
-- Places and number of the attackers are ESTIMATES (they stand at the Raging Ancient Targets, 33697).
DELETE FROM `gameobject` WHERE `guid` IN (471900,471901);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(471900,194650,1,331,431,1,169,2247,-2496,123,0,0,0,0,1,300,255,1), -- Splintertree Tower, spell focus
(471901,194650,1,331,431,1,169,2254.5,-2581.6,125.8,0,0,0,0,1,300,255,1); -- Splintertree Tower, spell focus
DELETE FROM `phase_area` WHERE `AreaId`=431 AND `PhaseId` IN (169,170);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(431,169,'Ashenvale - Splintertree Post - Default phase'),
(431,170,'Ashenvale - Splintertree Post - Phase 170: attack of the night elves, quest 13798');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=170 AND `SourceEntry`=431 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,170,431,0,0,47,0,13798,8,0,0,0,0,'','Splintertree Post - phase 170 while quest 13798 is in progress');
DELETE FROM `creature_addon` WHERE `guid` IN (472440,472441,472442,472443,472444,472445,472446,472447,472448,472449,472450,472451,472452,472453,472454,472455,472456,472457,472458,472459,472460,472461,472462,472463);
DELETE FROM `creature` WHERE `guid` IN (472440,472441,472442,472443,472444,472445,472446,472447,472448,472449,472450,472451,472452,472453,472454,472455,472456,472457,472458,472459,472460,472461,472462,472463);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(472440,33195,1,331,431,1,170,2162.9,-2511.4,80.92,0,20,0,0), -- Ashenvale Bowman
(472441,33195,1,331,431,1,170,2165.9,-2500.4,79.94,0,20,0,0), -- Ashenvale Bowman
(472442,33195,1,331,431,1,170,2173.9,-2503.4,80.11,0,20,0,0), -- Ashenvale Bowman
(472443,33195,1,331,431,1,170,2162.9,-2504.4,79.9,0,20,0,0), -- Ashenvale Bowman
(472444,33195,1,331,431,1,170,2183.7,-2520.4,81.56,0,20,0,0), -- Ashenvale Bowman
(472445,33195,1,331,431,1,170,2186.7,-2509.4,81.42,0,20,0,0), -- Ashenvale Bowman
(472446,33195,1,331,431,1,170,2193.7,-2521.4,81.55,0,20,0,0), -- Ashenvale Bowman
(472447,33195,1,331,431,1,170,2174.3,-2532.9,83.55,0,20,0,0), -- Ashenvale Bowman
(472448,33195,1,331,431,1,170,2177.3,-2521.9,81.82,0,20,0,0), -- Ashenvale Bowman
(472449,33195,1,331,431,1,170,2184.3,-2533.9,83.85,0,20,0,0), -- Ashenvale Bowman
(472450,33195,1,331,431,1,170,2175.6,-2492.9,82.05,0,20,0,0), -- Ashenvale Bowman
(472451,33195,1,331,431,1,170,2178.6,-2481.9,86.68,0,20,0,0), -- Ashenvale Bowman
(472452,33195,1,331,431,1,170,2186.6,-2484.9,83.48,0,20,0,0), -- Ashenvale Bowman
(472453,33195,1,331,431,1,170,2175.6,-2485.9,83.63,0,20,0,0), -- Ashenvale Bowman
(472454,33195,1,331,431,1,170,2191.8,-2477.4,85.62,0,20,0,0), -- Ashenvale Bowman
(472455,33195,1,331,431,1,170,2194.8,-2466.4,87.54,0,20,0,0), -- Ashenvale Bowman
(472456,33195,1,331,431,1,170,2201.8,-2478.4,86.69,0,20,0,0), -- Ashenvale Bowman
(472457,33195,1,331,431,1,170,2179.9,-2559.0,91.6,0,20,0,0), -- Ashenvale Bowman
(472458,33195,1,331,431,1,170,2182.9,-2548.0,85.3,0,20,0,0), -- Ashenvale Bowman
(472459,33195,1,331,431,1,170,2189.9,-2560.0,86.52,0,20,0,0), -- Ashenvale Bowman
(472460,33688,1,331,431,1,170,2168.9,-2508.4,80.3,0,20,0,0), -- Raging Ancient
(472461,33688,1,331,431,1,170,2189.7,-2517.4,81.4,0,20,0,0), -- Raging Ancient
(472462,33688,1,331,431,1,170,2181.6,-2489.9,83.3,0,20,0,0), -- Raging Ancient
(472463,33688,1,331,431,1,170,2197.8,-2474.4,86.4,0,20,0,0); -- Raging Ancient
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33965,33195);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33965 AND `id` IN (0,1,2,3,4,5,6);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33195 AND `id` IN (10,11,12,13);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=33688 AND `id` IN (10,11,12,13);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33965,0,0,1,54,0,100,0,0,0,0,0,0,86,64080,2,19,33728,150,0,1,0,0,0,0,0,0,0,'Felfire Projectile Bunny - On summoned - Draaka fires at it'),
(33965,0,1,0,61,0,100,0,0,0,0,0,0,67,1,1500,1500,0,0,0,1,0,0,0,0,0,0,0,'Felfire Projectile Bunny - On summoned - timer 1'),
(33965,0,2,3,59,0,100,0,1,0,0,0,0,11,64079,2,0,0,0,0,1,0,0,0,0,0,0,0,'Felfire Projectile Bunny - On timer 1 - explosion'),
(33965,0,3,4,61,0,100,0,0,0,0,0,0,11,64108,2,0,0,0,0,1,0,0,0,0,0,0,0,'Felfire Projectile Bunny - On timer 1 - flames'),
(33965,0,4,5,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,33195,12,0,0,0,0,0,'Felfire Projectile Bunny - On timer 1 - the night elves near die'),
(33965,0,5,6,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,33688,12,0,0,0,0,0,'Felfire Projectile Bunny - On timer 1 - the ancients near die'),
(33965,0,6,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Felfire Projectile Bunny - On timer 1 - despawn'),
(33195,0,10,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ashenvale Bowman - On reset - phase 1'),
(33195,0,11,12,38,1,100,0,1,1,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ashenvale Bowman - On data 1 1 (felfire) - phase 2'),
(33195,0,12,13,61,0,100,0,0,0,0,0,0,33,33965,0,0,0,0,0,18,150,0,0,0,0,0,0,'Ashenvale Bowman - On data 1 1 (felfire) - quest credit for the players near'),
(33195,0,13,0,61,0,100,0,0,0,0,0,0,51,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ashenvale Bowman - On data 1 1 (felfire) - dies'),
(33688,0,10,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Raging Ancient - On reset - phase 1'),
(33688,0,11,12,38,1,100,0,1,1,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Raging Ancient - On data 1 1 (felfire) - phase 2'),
(33688,0,12,13,61,0,100,0,0,0,0,0,0,33,33969,0,0,0,0,0,18,150,0,0,0,0,0,0,'Raging Ancient - On data 1 1 (felfire) - quest credit for the players near'),
(33688,0,13,0,61,0,100,0,0,0,0,0,0,51,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Raging Ancient - On data 1 1 (felfire) - dies');
-- 824 Je'neu of the Earthen Ring (also the dungeon quests 26888 and 26891): Je'neu Sancrea (12736) stood nowhere. The quest map shows him at the entrance of Blackfathom Deeps. Only the Horde meets him there (phase 170), otherwise he would attack Alliance groups.
DELETE FROM `phase_area` WHERE `AreaId`=719 AND `PhaseId` IN (169,170);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(719,169,'Blackfathom Deeps - Default phase'),
(719,170,'Blackfathom Deeps - Phase 170: people of the Horde');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=170 AND `SourceEntry`=719 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,170,719,0,0,6,0,67,0,0,0,0,0,'','Blackfathom Deeps - phase 170 for the Horde');
DELETE FROM `creature_addon` WHERE `guid` IN (472470);
DELETE FROM `creature` WHERE `guid` IN (472470);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(472470,12736,48,719,719,1,170,-156,79,-38.9,1.43,300,0,0); -- Je'neu Sancrea
