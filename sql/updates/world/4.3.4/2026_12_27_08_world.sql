-- Ulduar, first half: match Flame Leviathan, Ignis, Razorscale, XT-002, the Assembly of Iron, Kologarn, Auriaya and their trash to the original encounters

-- Salvaged Choppers of the base camp: five in 25 players, in one even row with the two existing ones (136239, 136240)
DELETE FROM `creature` WHERE `guid` IN (411600, 411601, 411602);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `ScriptName`, `VerifiedBuild`) VALUES
(411600, 33062, 603, 4273, 4665, 2, 0, 1, 169, 0, -1, 25871, 0, -717.98, -110.46, 430.22, 0.122173, 180, 0, 0, 504000, 0, 0, '', 0),
(411601, 33062, 603, 4273, 4665, 2, 0, 1, 169, 0, -1, 25871, 0, -718.15, -114.36, 430.42, 0.122173, 180, 0, 0, 504000, 0, 0, '', 0),
(411602, 33062, 603, 4273, 4665, 2, 0, 1, 169, 0, -1, 25871, 0, -718.45, -122.14, 430.38, 0.08500, 180, 0, 0, 504000, 0, 0, '', 0);

-- Ignis: "BURN! Burn in the Maker's fire!" belongs to the Slag Pot alone, the other line of the group was not heard in any recording
UPDATE `creature_text` SET `GroupID`=8, `ID`=0, `Comment`='Ignis - unused' WHERE `CreatureID`=33118 AND `GroupID`=3 AND `ID`=0;
UPDATE `creature_text` SET `Comment`='Ignis SAY_JETS' WHERE `CreatureID`=33118 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `Comment`='Ignis SAY_SLAG_POT' WHERE `CreatureID`=33118 AND `GroupID`=3 AND `ID`=1;

-- Assembly of Iron: Brann yells that the Archivum is open about 10 s after the win, not after 4 s
UPDATE `smart_scripts` SET `action_type`=67,`action_param1`=1,`action_param2`=6300,`action_param3`=6300,`action_param4`=0,`action_param5`=0,`action_param6`=100,`comment`='Brann Bronzebeard - OOC - Create Timed Event 1' WHERE `entryorguid`=33235 AND `source_type`=0 AND `id`=12 AND `link`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=33235 AND `source_type`=0 AND `id`=13;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33235,0,13,0,59,0,100,0,1,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Brann Bronzebeard - On Timed Event 1 - Set Data 1 1 (Self)');

-- Kologarn: emotes when an arm has grown back; the lines at the loss of an arm depend on the order, not on the arm
DELETE FROM `creature_text` WHERE `CreatureID`=32930 AND `GroupID` IN (9,10);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(32930,9,0,'The Left Arm has regrown!',41,0,100,0,0,0,0,34295,0,'Kologarn EMOTE_LEFT_ARM_REGROWN'),
(32930,10,0,'The Right Arm has regrown!',41,0,100,0,0,0,0,34296,0,'Kologarn EMOTE_RIGHT_ARM_REGROWN');
UPDATE `creature_text` SET `comment`='Kologarn SAY_ARM_GONE_AGAIN' WHERE `CreatureID`=32930 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `comment`='Kologarn SAY_FIRST_ARM_GONE' WHERE `CreatureID`=32930 AND `GroupID`=3 AND `ID`=0;

-- Auriaya: four sentries with 25 players (the place of the second pair, behind the first one, is an estimate)
DELETE FROM `creature` WHERE `guid` IN (411603,411604);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `ScriptName`, `VerifiedBuild`) VALUES
(411603, 34014, 603, 4273, 4273, 2, 0, 1, 169, 0, -1, 25501, 0, 2006.4, 49.6, 417.73, 2.70377, 604800, 0, 0, 334680, 0, 0, '', 0),
(411604, 34014, 603, 4273, 4273, 2, 0, 1, 169, 0, -1, 25501, 0, 2002, 39.4, 417.725, 2.74932, 604800, 0, 0, 334680, 0, 0, '', 0);
DELETE FROM `creature_formations` WHERE `MemberGUID` IN (411603,411604);
INSERT INTO `creature_formations` (`LeaderGUID`, `MemberGUID`, `FollowDistance`, `FollowAngle`, `GroupAI`, `InversionPoint1`, `InversionPoint2`) VALUES
(137496, 411603, 7, 45, 515, -1, -1),
(137496, 411604, 7, 315, 515, -1, -1);

-- Flame Leviathan: raid emotes of the four towers and of the end of the shutdown
DELETE FROM `creature_text` WHERE `CreatureID`=33113 AND `GroupID` BETWEEN 15 AND 19;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33113,15,0,'%s activates Hodir''s Fury.',41,0,100,0,0,0,0,33494,0,'Flame Leviathan EMOTE_TOWER_FROST'),
(33113,16,0,'%s activates Mimiron''s Inferno.',41,0,100,0,0,0,0,33496,0,'Flame Leviathan EMOTE_TOWER_FLAME'),
(33113,17,0,'%s activates Freya''s Ward.',41,0,100,0,0,0,0,33498,0,'Flame Leviathan EMOTE_TOWER_NATURE'),
(33113,18,0,'%s activates Thorim''s Hammer.',41,0,100,0,0,0,0,33500,0,'Flame Leviathan EMOTE_TOWER_STORM'),
(33113,19,0,'%s reactivated. Resuming combat functions.',41,0,100,0,0,0,0,33305,0,'Flame Leviathan EMOTE_REACTIVATED');

-- Flame Leviathan: the number of overloads for a shutdown is counted by the script (two with 10, four with 25 players)
DELETE FROM `spell_script_names` WHERE `spell_id`=62399 AND `ScriptName`='spell_overload_circuit';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(62399,'spell_overload_circuit');

-- Ulduar, base camp: talk at the release of the shield, Dellorah after the choice of the hard mode, talk after the end of Flame Leviathan (heard in the whole raid), radio
DELETE FROM `creature_text` WHERE (`CreatureID`=33579 AND `GroupID` BETWEEN 0 AND 9) OR (`CreatureID`=33624 AND `GroupID` BETWEEN 0 AND 1) OR (`CreatureID`=33696 AND `GroupID` BETWEEN 2 AND 6) OR (`CreatureID`=33701 AND `GroupID` BETWEEN 7 AND 8) OR (`CreatureID`=34054 AND `GroupID` BETWEEN 0 AND 3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33579,0,0,'Pentarus, you heard the $gman:woman;. Have your mages release the shield and let these brave souls through!',14,0,100,0,0,0,0,33671,0,'Brann Bronzebeard SAY_BRANN_PENTARUS'),
(33579,1,0,'Okay! Let''s move out. Get into your machines; I''ll speak to you from here via the radio!',12,0,100,0,0,0,0,34157,0,'Brann Bronzebeard SAY_BRANN_MOVE_OUT'),
(33579,2,0,'Our allies are ready. Bring down the shield and make way!',14,0,100,0,0,0,0,33687,0,'Brann Bronzebeard SAY_BRANN_BRING_DOWN_SHIELD'),
(33579,3,0,'The iron dwarves have been seen emerging from the bunkers at the base of the pillars straight ahead of you! Destroy the bunkers, and they''ll be forced to fall back!',12,0,100,0,0,0,0,34145,0,'Brann Bronzebeard SAY_BRANN_BUNKERS'),
(33579,4,0,'What a battle! Did you see that, Rhydian?!',14,0,100,0,0,0,0,34225,3,'Brann Bronzebeard SAY_BRANN_VICTORY_1'),
(33579,5,0,'Perhaps so, but it''s only a matter of time until we break back into Ulduar. Any luck finding a way to teleport inside?',14,0,100,0,0,0,0,34226,3,'Brann Bronzebeard SAY_BRANN_VICTORY_2'),
(33579,6,0,'Oi. So we''ll have to contend with that thing after all then?',14,0,100,0,0,0,0,34229,3,'Brann Bronzebeard SAY_BRANN_VICTORY_3'),
(33579,7,0,'What about the plated proto-drake and the fire giant that were spotted nearby? Think your mages can handle those?',14,0,100,0,0,0,0,34231,3,'Brann Bronzebeard SAY_BRANN_VICTORY_4'),
(33579,8,0,'Sneak?! What do you think we are, marmots?',14,0,100,0,0,0,0,34233,3,'Brann Bronzebeard SAY_BRANN_VICTORY_5'),
(33579,9,0,'Fine. If our allies are going to be the ones getting their hands dirty, we''ll leave it to them to decide how to proceed.',14,0,100,0,0,0,0,34235,3,'Brann Bronzebeard SAY_BRANN_VICTORY_6'),
(33624,0,0,'Of course, Brann. We will have the shield down momentarily.',14,0,100,0,0,0,0,33673,0,'Archmage Pentarus SAY_PENTARUS_OF_COURSE'),
(33624,1,0,'Mages of the Kirin Tor, on Brann''s Command, release the shield! Defend this platform and our allies with your lives! For Dalaran!',14,0,100,0,0,0,0,33677,0,'Archmage Pentarus SAY_PENTARUS_RELEASE'),
(33696,2,0,'Our friends fought well, Brann, but we''re not done yet.',14,0,100,0,0,0,0,34227,3,'Archmage Rhydian SAY_RHYDIAN_VICTORY_1'),
(33696,3,0,'None at all. I suspect it has something to do with that giant mechanical construct that our scouts spotted in front of the gate.',14,0,100,0,0,0,0,34228,3,'Archmage Rhydian SAY_RHYDIAN_VICTORY_2'),
(33696,4,0,'The Kirin Tor can''t possibly spare any additional resources to take on anything that size. We may not have to though.',14,0,100,0,0,0,0,34230,3,'Archmage Rhydian SAY_RHYDIAN_VICTORY_3'),
(33696,5,0,'We can sneak past them. As long as we can take down that construct in front of the gate, we should be able to get inside.',14,0,100,0,0,0,0,34232,3,'Archmage Rhydian SAY_RHYDIAN_VICTORY_4'),
(33696,6,0,'We''re hunting an old god, Brann.',14,0,100,0,0,0,0,34234,3,'Archmage Rhydian SAY_RHYDIAN_VICTORY_5'),
(33701,7,0,'What... What did you just do, $n?! Brann! Braaaaannn!',14,0,100,0,0,0,0,34446,0,'High Explorer Dellorah SAY_DELLORAH_WHAT'),
(33701,8,0,'Brann! $n just activated the orbital defense system! If we don''t get out of here soon, we''re going to be toast!',14,0,100,0,0,0,0,34447,0,'High Explorer Dellorah SAY_DELLORAH_DEFENSES'),
(34054,0,0,'You''ve done it! You''ve broken the defenses of Ulduar. In a few moments, we will be dropping in to...',12,0,100,0,0,0,0,34154,3,'Bronzebeard Radio SAY_RADIO_DEFENSES_BROKEN'),
(34054,1,0,'What is that? Be careful! Something''s headed your way!',12,0,100,0,0,0,0,34155,3,'Bronzebeard Radio SAY_RADIO_BE_CAREFUL'),
(34054,2,0,'Quickly! Evasive action! Evasive act--',12,0,100,0,0,0,0,34156,3,'Bronzebeard Radio SAY_RADIO_EVASIVE_ACTION'),
(34054,3,0,'Watch out! Our air scouts report that the generators for the missile silos are coming online!',12,0,100,0,0,0,0,34146,3,'Bronzebeard Radio SAY_RADIO_GENERATORS');
UPDATE `creature_template` SET `ScriptName`='npc_bronzebeard_radio' WHERE `entry`=34054;

-- High Explorer Dellorah: her talk with the Lore Keeper breaks off when the hard mode is chosen
DELETE FROM `smart_scripts` WHERE `entryorguid`=33701 AND `source_type`=0 AND `id`=1;
DELETE FROM `smart_scripts` WHERE `entryorguid`=3370101 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33701,0,1,0,38,0,100,0,1,1,0,0,0,80,3370101,2,1,0,0,0,1,0,0,0,0,0,0,0,'High Explorer Dellorah - On Data Set 1 1 - Run Script (replaces the talk with the Lore Keeper)'),
(3370101,9,0,0,0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'High Explorer Dellorah - Script - Set Event Phase 1');


-- Ulduar, gauntlet and trash of the first half: abilities of creatures that only hit. The spells have no difficulty entries, so every raid size has its own row
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (33264,34069,34085,34086,34164,34190,34194,34196,34197,34198,34199,34203,34234,34267,34269,34271,34273,34288) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` BETWEEN 3423400 AND 3423405 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33264,0,0,0,0,0,100,0,1000,3000,3000,5000,0,11,62395,0,0,0,0,0,5,200,0,0,0,0,0,0,'Ironwork Cannon - In Combat - Cast Flame Cannon'),
(33264,0,1,0,1,0,100,0,2000,3000,2000,3000,0,49,0,0,0,0,0,0,25,100,0,0,0,0,0,0,'Ironwork Cannon - Out of Combat - Start Attack (closest enemy within 100 yards)'),
(33264,0,2,0,9,0,100,0,130,5000,1000,1000,0,24,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ironwork Cannon - Target farther away than 130 yards - Evade'),
(34164,0,0,0,0,0,100,0,2000,4000,4000,6000,0,11,64692,0,0,0,0,0,5,200,0,0,0,0,0,0,'Mechagnome Battletank - In Combat - Cast Flame Cannon'),
(34164,0,1,0,0,0,100,0,10000,15000,15000,20000,0,11,64953,0,0,0,0,0,5,150,0,0,0,0,0,0,'Mechagnome Battletank - In Combat - Cast Jump Attack'),
(34086,0,0,0,0,0,100,0,5000,8000,15000,20000,0,11,64746,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magma Rager - In Combat - Cast Superheated Winds'),
(34086,0,1,0,0,0,100,0,3000,5000,8000,12000,0,11,64773,0,0,0,0,0,5,20,0,0,0,0,0,0,'Magma Rager - In Combat - Cast Fire Blast'),
(34194,0,0,0,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Superheated Winds - On Just Summoned - Set Reactstate Passive'),
(34194,0,1,0,54,0,100,0,0,0,0,0,0,11,64724,2,0,0,0,0,1,0,0,0,0,0,0,0,'Superheated Winds - On Just Summoned - Cast Superheated Winds'),
(34194,0,2,0,54,0,100,0,0,0,0,0,0,89,15,0,0,0,0,0,1,0,0,0,0,0,0,0,'Superheated Winds - On Just Summoned - Start Random Movement'),
(34085,0,0,0,0,0,100,0,5000,8000,12000,16000,0,11,64719,0,0,0,0,0,5,100,0,0,0,0,0,0,'Forge Construct - In Combat - Cast Charge'),
(34085,0,1,0,0,0,100,2,3000,6000,8000,11000,0,11,64720,0,0,0,0,0,2,0,0,0,0,0,0,0,'Forge Construct - In Combat - Cast Flame Emission (10 players)'),
(34085,0,2,0,0,0,100,4,3000,6000,8000,11000,0,11,64721,0,0,0,0,0,2,0,0,0,0,0,0,0,'Forge Construct - In Combat - Cast Flame Emission (25 players)'),
(34069,0,0,0,4,0,100,0,0,0,0,0,0,11,64700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Molten Colossus - On Aggro - Cast Magma Splash'),
(34069,0,1,0,0,0,100,0,10000,14000,20000,25000,0,11,64697,0,0,0,0,0,1,0,0,0,0,0,0,0,'Molten Colossus - In Combat - Cast Earthquake'),
(34069,0,2,0,0,0,100,0,4000,7000,10000,14000,0,11,64698,0,0,0,0,0,5,40,0,0,0,0,0,0,'Molten Colossus - In Combat - Cast Pyroblast'),
(34069,0,3,0,2,0,100,1,0,20,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Molten Colossus - Between 0-20% Health - Say Line 0 (No Repeat)'),
(34190,0,0,0,0,0,100,2,4000,7000,9000,13000,0,11,64874,0,0,0,0,0,2,0,0,0,0,0,0,0,'Hardened Iron Golem - In Combat - Cast Rune Punch (10 players)'),
(34190,0,1,0,0,0,100,4,4000,7000,9000,13000,0,11,64967,0,0,0,0,0,2,0,0,0,0,0,0,0,'Hardened Iron Golem - In Combat - Cast Rune Punch (25 players)'),
(34190,0,2,0,0,0,100,0,10000,14000,22000,28000,0,11,64877,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hardened Iron Golem - In Combat - Cast Harden Fists'),
(34234,0,0,0,0,0,100,2,3000,6000,6000,9000,0,87,3423400,3423401,3423402,0,0,0,1,0,0,0,0,0,0,0,'Runeforged Sentry - In Combat - Run Random Script (10 players)'),
(34234,0,1,0,0,0,100,4,3000,6000,6000,9000,0,87,3423403,3423404,3423405,0,0,0,1,0,0,0,0,0,0,0,'Runeforged Sentry - In Combat - Run Random Script (25 players)'),
(34196,0,0,0,0,0,100,2,3000,6000,6000,9000,0,87,3423400,3423401,3423402,0,0,0,1,0,0,0,0,0,0,0,'Rune Etched Sentry - In Combat - Run Random Script (10 players)'),
(34196,0,1,0,0,0,100,4,3000,6000,6000,9000,0,87,3423403,3423404,3423405,0,0,0,1,0,0,0,0,0,0,0,'Rune Etched Sentry - In Combat - Run Random Script (25 players)'),
(3423400,9,0,0,0,0,100,0,0,0,0,0,0,11,64847,0,0,0,0,0,2,0,0,0,0,0,0,0,'Runeforged Sentry - Script - Cast Runed Flame Jets'),
(3423401,9,0,0,0,0,100,0,0,0,0,0,0,11,64852,0,0,0,0,0,5,60,0,0,0,0,0,0,'Runeforged Sentry - Script - Cast Flaming Rune'),
(3423402,9,0,0,0,0,100,0,0,0,0,0,0,11,64870,0,0,0,0,0,5,45,0,0,0,0,0,0,'Runeforged Sentry - Script - Cast Lava Burst'),
(3423403,9,0,0,0,0,100,0,0,0,0,0,0,11,64988,0,0,0,0,0,2,0,0,0,0,0,0,0,'Runeforged Sentry - Script - Cast Runed Flame Jets'),
(3423404,9,0,0,0,0,100,0,0,0,0,0,0,11,64990,0,0,0,0,0,5,60,0,0,0,0,0,0,'Runeforged Sentry - Script - Cast Flaming Rune'),
(3423405,9,0,0,0,0,100,0,0,0,0,0,0,11,64991,0,0,0,0,0,5,45,0,0,0,0,0,0,'Runeforged Sentry - Script - Cast Lava Burst'),
(34273,0,0,0,0,0,100,2,3000,6000,10000,14000,0,11,65080,0,0,0,0,0,5,40,0,0,0,0,0,0,'XB-488 Disposalbot - In Combat - Cast Cut Scrap Metal (10 players)'),
(34273,0,1,0,0,0,100,4,3000,6000,10000,14000,0,11,65104,0,0,0,0,0,5,40,0,0,0,0,0,0,'XB-488 Disposalbot - In Combat - Cast Cut Scrap Metal (25 players)'),
(34273,0,2,3,2,0,100,1,0,25,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'XB-488 Disposalbot - Between 0-25% Health - Say Line 0 (No Repeat)'),
(34273,0,3,0,61,0,100,0,0,0,0,0,0,11,65084,1,0,0,0,0,1,0,0,0,0,0,0,0,'XB-488 Disposalbot - Between 0-25% Health - Cast Self Destruct (No Repeat)'),
(34269,0,0,0,0,0,100,0,4000,6000,8000,10000,0,11,65099,0,0,0,0,0,1,0,0,0,0,0,0,0,'XR-949 Salvagebot - In Combat - Cast Deploy Salvage Saws'),
(34288,0,0,0,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salvagebot Sawblade - On Just Summoned - Set Reactstate Passive'),
(34288,0,1,0,54,0,100,2,0,0,0,0,0,11,65090,2,0,0,0,0,1,0,0,0,0,0,0,0,'Salvagebot Sawblade - On Just Summoned - Cast Sawblade (10 players)'),
(34288,0,2,0,54,0,100,4,0,0,0,0,0,11,65103,2,0,0,0,0,1,0,0,0,0,0,0,0,'Salvagebot Sawblade - On Just Summoned - Cast Sawblade (25 players)'),
(34267,0,0,0,0,0,100,0,5000,9000,20000,26000,0,11,65070,0,0,0,0,0,1,0,0,0,0,0,0,0,'Parts Recovery Technician - In Combat - Cast Defense Matrix'),
(34271,0,0,0,0,0,100,2,4000,7000,12000,16000,0,11,65073,0,0,0,0,0,28,40,0,1,0,0,0,0,'XD-175 Compactobot - In Combat - Cast Trash Compactor (10 players)'),
(34271,0,1,0,0,0,100,4,4000,7000,12000,16000,0,11,65106,0,0,0,0,0,28,40,0,1,0,0,0,0,'XD-175 Compactobot - In Combat - Cast Trash Compactor (25 players)'),
(34197,0,0,1,0,0,100,2,6000,9000,18000,18000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chamber Overseer - In Combat - Say Line 0 (10 players)'),
(34197,0,1,0,61,0,100,2,0,0,0,0,0,11,64825,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chamber Overseer - In Combat - Cast Staggering Roar (10 players)'),
(34197,0,2,3,0,0,100,4,6000,9000,18000,18000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chamber Overseer - In Combat - Say Line 0 (25 players)'),
(34197,0,3,0,61,0,100,4,0,0,0,0,0,11,64944,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chamber Overseer - In Combat - Cast Staggering Roar (25 players)'),
(34197,0,4,0,0,0,100,2,10000,14000,15000,20000,0,11,64820,0,0,0,0,0,28,80,0,1,0,0,0,0,'Chamber Overseer - In Combat - Cast Devastating Leap (10 players)'),
(34197,0,5,0,0,0,100,4,10000,14000,15000,20000,0,11,64943,0,0,0,0,0,28,80,0,1,0,0,0,0,'Chamber Overseer - In Combat - Cast Devastating Leap (25 players)'),
(34197,0,6,0,0,0,100,0,4000,8000,20000,25000,0,11,64783,0,0,0,0,0,5,50,0,0,0,0,0,0,'Chamber Overseer - In Combat - Cast Displacement Device'),
(34203,0,0,0,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Displacement Device - On Just Summoned - Set Reactstate Passive'),
(34203,0,1,0,54,0,100,2,0,0,0,0,0,11,64793,2,0,0,0,0,1,0,0,0,0,0,0,0,'Displacement Device - On Just Summoned - Cast Displacement (10 players)'),
(34203,0,2,0,54,0,100,4,0,0,0,0,0,11,64941,2,0,0,0,0,1,0,0,0,0,0,0,0,'Displacement Device - On Just Summoned - Cast Displacement (25 players)'),
(34198,0,0,0,74,0,100,2,0,70,20,12000,16000,11,64897,0,0,0,0,0,7,0,0,0,0,0,0,0,'Iron Mender - Friendly Between 0-70% Health - Cast Fuse Metal (10 players)'),
(34198,0,1,0,74,0,100,4,0,70,20,12000,16000,11,64968,0,0,0,0,0,7,0,0,0,0,0,0,0,'Iron Mender - Friendly Between 0-70% Health - Cast Fuse Metal (25 players)'),
(34198,0,2,0,0,0,100,2,3000,6000,15000,20000,0,11,64903,0,0,0,0,0,5,45,0,0,0,0,0,0,'Iron Mender - In Combat - Cast Fuse Lightning (10 players)'),
(34198,0,3,0,0,0,100,4,3000,6000,15000,20000,0,11,64970,0,0,0,0,0,5,45,0,0,0,0,0,0,'Iron Mender - In Combat - Cast Fuse Lightning (25 players)'),
(34198,0,4,0,0,0,100,2,7000,10000,12000,16000,0,11,64918,0,0,0,0,0,5,60,0,0,0,0,0,0,'Iron Mender - In Combat - Cast Electro Shock (10 players)'),
(34198,0,5,0,0,0,100,4,7000,10000,12000,16000,0,11,64971,0,0,0,0,0,5,60,0,0,0,0,0,0,'Iron Mender - In Combat - Cast Electro Shock (25 players)'),
(34199,0,0,0,0,0,100,2,500,1500,60000,60000,0,11,64889,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lightning Charged Iron Dwarf - In Combat - Cast Lightning Charged (10 players)'),
(34199,0,1,0,0,0,100,4,500,1500,20000,25000,0,11,64975,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lightning Charged Iron Dwarf - In Combat - Cast Lightning Charged (25 players)');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33264,34069,34085,34086,34164,34190,34194,34196,34197,34198,34199,34203,34234,34267,34269,34271,34273,34288);

-- Raid emotes of the trash
DELETE FROM `creature_text` WHERE `CreatureID` IN (34069,34197,34273,33699,33722) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(34069,0,0,'As the Molten Colossus weakens, a single ominous word rumbles through the air like rolling thunder: "BURN"',41,0,100,0,0,0,0,34370,0,'Molten Colossus EMOTE_BURN'),
(34197,0,0,'The %s prepares to unleash a staggering shout!',41,0,100,0,0,0,0,34399,0,'Chamber Overseer EMOTE_ROAR'),
(34273,0,0,'The %s begins to self destruct!',41,0,100,0,0,0,0,34468,0,'XB-488 Disposalbot EMOTE_SELF_DESTRUCT'),
(33699,0,0,'%s surges with power as its companion perishes!',41,0,100,0,0,0,0,33770,0,'Storm Tempered Keeper EMOTE_VENGEFUL_SURGE'),
(33722,0,0,'%s surges with power as its companion perishes!',41,0,100,0,0,0,0,33770,0,'Storm Tempered Keeper EMOTE_VENGEFUL_SURGE');

-- Storm Tempered Keepers and their Charged Spheres; Supercharged (63528) looks for the next keeper by entry
UPDATE `creature_template` SET `ScriptName`='npc_storm_tempered_keeper' WHERE `entry` IN (33699,33722);
UPDATE `creature_template` SET `ScriptName`='npc_charged_sphere' WHERE `entry`=33715;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=63528;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,63528,0,0,31,0,3,33722,0,0,0,0,'','Supercharged - targets Storm Tempered Keeper'),
(13,3,63528,0,1,31,0,3,33699,0,0,0,0,'','Supercharged - targets Storm Tempered Keeper'),
(13,3,63528,0,2,31,0,3,33723,0,0,0,0,'','Supercharged - targets Storm Tempered Keeper (25 players)'),
(13,3,63528,0,3,31,0,3,33700,0,0,0,0,'','Supercharged - targets Storm Tempered Keeper (25 players)');
