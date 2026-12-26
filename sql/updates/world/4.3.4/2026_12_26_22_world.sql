-- Quest objectives that nobody could fulfil, found by following every objective of the zone quest achievements back to something a player can reach

-- 1194 Into the Nether, 1189/1271, 1359, 41/40: update 2023_07_11_00 deleted the whole scripts of these creatures together with the obsolete quest event action.
-- Without them the emergency shutdown of the four manaforges (10299, 10321, 10322, 10323, 10329, 10330, 10338, 10365) never gave its credit, High Abbot Landgren (12274) did nothing,
-- Innkeeper Norman (8354) ignored the chicken, To'arch (10129) said nothing and the flying carpet of Garrosh's Landing (11636) kept its passenger. Rows of the original release, only without that action.
DELETE FROM `smart_scripts` WHERE (`source_type`= 0 AND `entryorguid` IN (20209, 20417, 20418, 20440, 27439, 6741, 19273)) OR (`source_type`= 9 AND `entryorguid`= 2546001);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20209,0,0,0,38,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,'B''naar Control Console - On Data Set 1 1 - Say'),
(20209,0,1,0,38,0,100,512,2,2,0,0,0,87,2020900,2020901,0,0,0,0,1,0,0,0,0,0,0,0,'B''naar Control Console - On Data Set 2 2 - Run Randomscript'),
(20209,0,2,0,38,0,100,0,3,3,0,0,0,1,1,0,0,0,0,0,12,1,0,0,0,0,0,0,'B''naar Control Console - On Data Set 3 3 - Say'),
(20209,0,3,4,38,0,100,0,4,4,0,0,0,1,2,0,0,0,0,0,12,1,0,0,0,0,0,0,'B''naar Control Console - On Data Set 4 4 - Say'),
(20209,0,4,5,61,0,100,0,0,0,0,0,0,12,20218,1,120000,1,0,0,8,0,0,0,2946.52,4201.42,163.47,3.54,'B''naar Control Console - Linked with Previous Event - Summon Sunfury Technician'),
(20209,0,5,6,61,0,100,512,0,0,0,0,0,100,1,0,0,0,0,0,9,20218,0,200,0,0,0,0,'B''naar Control Console - Linked with Previous Event - Send Target list to Sunfury Technician'),
(20209,0,6,0,61,0,100,512,0,0,0,0,0,45,1,1,0,0,0,0,9,20218,0,200,0,0,0,0,'B''naar Control Console - Linked with Previous Event - Set Data to to Sunfury Technician'),
(20209,0,7,0,38,0,100,0,5,5,0,0,0,1,3,0,0,0,0,0,12,1,0,0,0,0,0,0,'B''naar Control Console - On Data Set 5 5 - Say'),
(20209,0,8,10,38,0,100,0,6,6,0,0,0,1,4,0,0,0,0,0,12,1,0,0,0,0,0,0,'B''naar Control Console - On Data Set 6 6 - Say'),
(20209,0,9,0,38,0,100,512,7,7,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'B''naar Control Console - On Data Set 7 7 - Despawn'),
(20209,0,10,0,61,0,100,512,0,0,0,0,0,45,1,1,0,0,0,0,19,20226,0,0,0,0,0,0,'B''naar Control Console - On Data Set 6 6 - Set Data Manaforge Visual Trigger'),
(20209,0,11,0,38,0,100,512,8,8,0,0,0,33,20209,0,0,0,0,0,12,1,0,0,0,0,0,0,'B''naar Control Console Script - Give Kill Credit'),
(20417,0,0,0,38,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,'Coruu Control Console - On Data Set 1 1 - Say'),
(20417,0,1,0,38,0,100,512,2,2,0,0,0,80,2041700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Coruu Control Console - On Data Set 2 2 - Run Script'),
(20417,0,2,0,38,0,100,0,3,3,0,0,0,1,1,0,0,0,0,0,12,1,0,0,0,0,0,0,'Coruu Control Console - On Data Set 3 3 - Say'),
(20417,0,3,0,38,0,100,0,4,4,0,0,0,1,2,0,0,0,0,0,12,1,0,0,0,0,0,0,'Coruu Control Console - On Data Set 4 4 - Say'),
(20417,0,4,5,38,0,100,0,9,9,0,0,0,12,20218,1,120000,1,0,0,8,0,0,0,2453.88,2737.85,133.27,2.59,'Coruu Control Console - Linked with Previous Event - Summon Sunfury Technician'),
(20417,0,5,6,61,0,100,0,0,0,0,0,0,12,20218,1,120000,1,0,0,8,0,0,0,2441.62,2735.32,134.49,1.97,'Coruu Control Console - Linked with Previous Event - Summon Sunfury Technician'),
(20417,0,6,7,61,0,100,0,0,0,0,0,0,12,20218,1,120000,1,0,0,8,0,0,0,2450.73,2754.5,134.49,3.29,'Coruu Control Console - Linked with Previous Event - Summon Sunfury Technician'),
(20417,0,7,8,61,0,100,512,0,0,0,0,0,100,1,0,0,0,0,0,9,20218,0,200,0,0,0,0,'Coruu Control Console - Linked with Previous Event - Send Target list to Sunfury Technician'),
(20417,0,8,0,61,0,100,512,0,0,0,0,0,45,2,2,0,0,0,0,9,20218,0,200,0,0,0,0,'Coruu Control Console - Linked with Previous Event - Set Data to to Sunfury Technician'),
(20417,0,9,0,38,0,100,0,5,5,0,0,0,1,3,0,0,0,0,0,12,1,0,0,0,0,0,0,'Coruu Control Console - On Data Set 5 5 - Say'),
(20417,0,10,12,38,0,100,0,6,6,0,0,0,1,4,0,0,0,0,0,12,1,0,0,0,0,0,0,'Coruu Control Console - On Data Set 6 6 - Say'),
(20417,0,11,0,38,0,100,512,7,7,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Coruu Control Console - On Data Set 7 7 - Despawn'),
(20417,0,12,0,61,0,100,512,0,0,0,0,0,45,1,1,0,0,0,0,19,20226,0,0,0,0,0,0,'Coruu Control Console - On Data Set 6 6 - Set Data Manaforge Visual Trigger'),
(20417,0,13,0,38,0,100,512,8,8,0,0,0,33,20417,0,0,0,0,0,12,1,0,0,0,0,0,0,'Coruu Control Console Script - Give Kill Credit'),
(20418,0,0,0,38,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,'Duru Control Console - On Data Set 1 1 - Say'),
(20418,0,1,0,38,0,100,512,2,2,0,0,0,80,2041800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Duru Control Console - On Data Set 2 2 - Run Script'),
(20418,0,2,0,38,0,100,0,3,3,0,0,0,1,1,0,0,0,0,0,12,1,0,0,0,0,0,0,'Duru Control Console - On Data Set 3 3 - Say'),
(20418,0,3,4,38,0,100,0,4,4,0,0,0,1,2,0,0,0,0,0,12,1,0,0,0,0,0,0,'Duru Control Console - On Data Set 4 4 - Say'),
(20418,0,4,5,61,0,100,0,0,0,0,0,0,12,20218,1,120000,1,0,0,8,0,0,0,2956.18,2202.85,165.32,5.45,'Duru Control Console - Linked with Previous Event - Summon Sunfury Technician'),
(20418,0,5,6,61,0,100,0,0,0,0,0,0,12,20218,1,120000,1,0,0,8,0,0,0,2975.3,2211.5,165.32,4.55,'Duru Control Console - Linked with Previous Event - Summon Sunfury Technician'),
(20418,0,6,7,61,0,100,0,0,0,0,0,0,12,20436,1,120000,1,0,0,8,0,0,0,2965.02,2217.45,164.16,4.96,'Duru Control Console - Linked with Previous Event - Summon Sunfury Protector'),
(20418,0,7,8,61,0,100,512,0,0,0,0,0,100,1,0,0,0,0,0,9,20218,0,200,0,0,0,0,'Duru Control Console - Linked with Previous Event - Send Target list to Sunfury Technician'),
(20418,0,8,9,61,0,100,512,0,0,0,0,0,100,1,0,0,0,0,0,9,20436,0,200,0,0,0,0,'Duru Control Console - Linked with Previous Event - Send Target list to Sunfury Protector'),
(20418,0,9,10,61,0,100,512,0,0,0,0,0,45,3,3,0,0,0,0,9,20218,0,200,0,0,0,0,'Duru Control Console - Linked with Previous Event - Set Data to to Sunfury Technician'),
(20418,0,10,0,61,0,100,512,0,0,0,0,0,45,1,1,0,0,0,0,9,20436,0,200,0,0,0,0,'Duru Control Console - Linked with Previous Event - Set Data to to Sunfury Protector'),
(20418,0,11,0,38,0,100,0,5,5,0,0,0,1,3,0,0,0,0,0,12,1,0,0,0,0,0,0,'Duru Control Console - On Data Set 5 5 - Say'),
(20418,0,12,14,38,0,100,0,6,6,0,0,0,1,4,0,0,0,0,0,12,1,0,0,0,0,0,0,'Duru Control Console - On Data Set 6 6 - Say'),
(20418,0,13,0,38,0,100,512,7,7,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Duru Control Console - On Data Set 7 7 - Despawn'),
(20418,0,14,0,61,0,100,512,0,0,0,0,0,45,1,1,0,0,0,0,19,20226,0,0,0,0,0,0,'Duru Control Console - On Data Set 6 6 - Set Data Manaforge Visual Trigger'),
(20418,0,15,0,38,0,100,512,8,8,0,0,0,33,20418,0,0,0,0,0,12,1,0,0,0,0,0,0,'Duru Control Console Script - Give Kill Credit'),
(20440,0,0,0,38,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,'Ara Control Console - On Data Set 1 1 - Say'),
(20440,0,1,0,38,0,100,512,2,2,0,0,0,87,2044000,2044001,0,0,0,0,1,0,0,0,0,0,0,0,'Ara Control Console - On Data Set 2 2 - Run Random Script'),
(20440,0,2,0,38,0,100,0,3,3,0,0,0,1,1,0,0,0,0,0,12,1,0,0,0,0,0,0,'Ara Control Console - On Data Set 3 3 - Say'),
(20440,0,3,4,38,0,100,0,4,4,0,0,0,1,2,0,0,0,0,0,12,1,0,0,0,0,0,0,'Ara Control Console - On Data Set 4 4 - Say'),
(20440,0,4,5,61,0,100,0,0,0,0,0,0,12,20439,1,120000,1,0,0,8,0,0,0,3994.51,4020.46,192.18,0.91,'Ara Control Console - Linked with Previous Event - Summon Ara Engineer'),
(20440,0,5,6,61,0,100,0,0,0,0,0,0,12,20460,1,120000,1,0,0,8,0,0,0,4021.56,4059.35,193.59,4.44,'Ara Control Console - Linked with Previous Event - Summon Chief Engineer Gork lonn'),
(20440,0,6,7,61,0,100,512,0,0,0,0,0,100,1,0,0,0,0,0,9,20239,0,200,0,0,0,0,'Ara Control Console - Linked with Previous Event - Send Target list to Ara Engineer'),
(20440,0,7,8,61,0,100,512,0,0,0,0,0,100,1,0,0,0,0,0,9,20460,0,200,0,0,0,0,'Ara Control Console - Linked with Previous Event - Send Target list to Chief Engineer Gork lonn'),
(20440,0,8,9,61,0,100,512,0,0,0,0,0,45,4,4,0,0,0,0,9,20239,0,200,0,0,0,0,'Ara Control Console - Linked with Previous Event - Set Data to to Ara Engineer'),
(20440,0,9,0,61,0,100,512,0,0,0,0,0,45,1,1,0,0,0,0,9,20460,0,200,0,0,0,0,'Ara Control Console - Linked with Previous Event - Set Data to to Chief Engineer Gork lonn'),
(20440,0,10,0,38,0,100,0,5,5,0,0,0,1,3,0,0,0,0,0,12,1,0,0,0,0,0,0,'Ara Control Console - On Data Set 5 5 - Say'),
(20440,0,11,13,38,0,100,0,6,6,0,0,0,1,4,0,0,0,0,0,12,1,0,0,0,0,0,0,'Ara Control Console - On Data Set 6 6 - Say'),
(20440,0,12,0,38,0,100,512,7,7,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ara Control Console - On Data Set 7 7 - Despawn'),
(20440,0,13,0,61,0,100,512,0,0,0,0,0,45,1,1,0,0,0,0,19,20226,0,0,0,0,0,0,'Ara Control Console - On Data Set 6 6 - Set Data Manaforge Visual Trigger'),
(20440,0,14,0,38,0,100,512,8,8,0,0,0,33,20440,0,0,0,0,0,12,1,0,0,0,0,0,0,'Ara Control Console Script - Give Kill Credit'),
(27439,0,0,0,11,0,100,512,0,0,0,0,0,53,0,27439,0,0,0,0,1,0,0,0,0,0,0,0,'High Abbot Landgren - On Spawn - Start WP'),
(27439,0,1,2,40,0,100,0,2,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'High Abbot Landgren - On Reached WP2 - Say'),
(27439,0,2,0,61,0,100,512,0,0,0,0,0,54,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'High Abbot Landgren - Linked with Previous Event - Pause WP'),
(27439,0,3,4,40,0,100,512,9,0,0,0,0,66,0,0,0,0,0,0,1,0,0,0,0,0,0,4.5,'High Abbot Landgren - On Reached WP10 - Set Orientation'),
(27439,0,4,0,61,0,100,512,0,0,0,0,0,1,1,10000,0,0,0,0,21,50,0,0,0,0,0,0,'High Abbot Landgren - Linked with Previous Event - Say'),
(27439,0,5,0,52,0,100,0,1,27439,0,0,0,1,2,10000,0,0,0,0,21,50,0,0,0,0,0,0,'High Abbot Landgren - On Text Over Say - Say'),
(27439,0,6,0,52,0,100,0,2,27439,0,0,0,1,3,10000,0,0,0,0,21,50,0,0,0,0,0,0,'High Abbot Landgren - On Text Over Say - Say'),
(27439,0,7,0,52,0,100,0,3,27439,0,0,0,1,4,10000,0,0,0,0,21,50,0,0,0,0,0,0,'High Abbot Landgren - On Text Over Say - Say'),
(27439,0,8,9,52,0,100,0,4,27439,0,0,0,1,5,10000,0,0,0,0,21,50,0,0,0,0,0,0,'High Abbot Landgren - On Text Over Say - Say'),
(27439,0,9,11,61,0,100,0,0,0,0,0,0,11,48771,0,0,0,0,0,21,50,0,0,0,0,0,0,'High Abbot Landgren - Linked with Previous Event - Cast A Fall from Grace: Kill Credit'),
(27439,0,11,12,61,0,100,512,0,0,0,0,0,11,48773,0,0,0,0,0,1,0,0,0,0,0,0,0,'High Abbot Landgren - Linked with Previous Event - Cast A Fall from Grace: High Abbot Ride Vehicle'),
(27439,0,12,13,61,0,100,512,0,0,0,0,0,11,66733,2,0,0,0,0,1,0,0,0,0,0,0,0,'High Abbot Landgren - Linked with Previous Event - Cast Jump Back'),
(27439,0,13,0,61,0,100,512,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'High Abbot Landgren - Linked with Previous Event - Despawn After 2 Seconds'),
(6741,0,0,1,62,0,100,512,348,2,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Innkeeper Norman - On Gossip Option 2 Selected - Close Gossip'),
(6741,0,1,0,61,0,100,512,0,0,0,0,0,85,24751,0,0,0,0,0,7,0,0,0,0,0,0,0,'Innkeeper Norman - On Gossip Option 0 Selected - Invoker Cast ''Trick or Treat'''),
(6741,0,2,4,22,0,100,512,22,0,0,0,0,33,6741,0,0,0,0,0,7,0,0,0,0,0,0,0,'Innkeeper Norman - Received Emote 22 - Quest Credit ''Chicken Clucking for a Mint'''),
(6741,0,4,0,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Innkeeper Norman - Received Emote 22 - Talk 0'),
(19273,0,0,0,19,0,100,0,10129,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Forward Commander To''arch - On Quest Accepted (Mission: The Abyssal Shelf) - Say'),
(2546001,9,1,0,0,0,100,512,500,500,0,0,0,28,45602,0,0,0,0,0,23,0,0,0,0,0,0,0,'Amazing Flying Carpet - On Script - Remove Aura ''Ride Carpet'''),
(2546001,9,2,0,0,0,100,512,100,100,0,0,0,28,46598,0,0,0,0,0,23,0,0,0,0,0,0,0,'Amazing Flying Carpet - On Script - Remove Aura ''Ride Vehicle Hardcoded'''),
(2546001,9,3,0,0,0,100,512,200,200,0,0,0,41,200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amazing Flying Carpet - On Script - Despawn In 200 ms');
UPDATE `creature_template` SET `AIName`= 'SmartAI' WHERE `entry` IN (20209, 20417, 20418, 20440, 27439, 6741, 19273, 25460);

-- 4958 The First Rule of Ring of Blood is You Don't Talk About Ring of Blood, 4960 Round Three. Fight!: the last two rounds of the Crucible of Carnage
-- (27867 The Earl of Evisceration!, 27868 The Twilight Terror!) did not exist, script in zone_twilight_highlands.cpp
UPDATE `creature_template` SET `ScriptName`= 'npc_th_lord_geoffery_tulvan' WHERE `entry`= 46948;
UPDATE `creature_template` SET `ScriptName`= 'npc_th_emberscar_the_devourer' WHERE `entry`= 46949;
UPDATE `creature_template` SET `ScriptName`= 'npc_th_pool_of_lava' WHERE `entry`= 48549;
-- Melee damage and immunities like the other three challengers of the arena
UPDATE `creature_template` SET `DamageModifier`= 2.48, `mechanic_immune_mask`= 650854271 WHERE `entry` IN (46948, 46949, 47517);
DELETE FROM `creature_text` WHERE (`CreatureID`= 46935 AND `GroupID` BETWEEN 13 AND 18) OR `CreatureID` IN (46948, 46949, 47517);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT `n`.`c`, `n`.`g`, 0, `b`.`Text`, 14, 0, 100, 0, 0, 0, `b`.`ID`, 0, `n`.`t` FROM `broadcast_text` `b` JOIN (
SELECT 46935 `c`, 13 `g`, 46996 `i`, 'Gurgthock - Announces Lord Geoffery Tulvan' `t` UNION ALL
SELECT 46935, 14, 48580, 'Gurgthock - Lord Geoffery Tulvan defeated' UNION ALL
SELECT 46935, 15, 48582, 'Gurgthock - One more challenger' UNION ALL
SELECT 46935, 16, 46997, 'Gurgthock - Announces Emberscar the Devourer' UNION ALL
SELECT 46935, 17, 48584, 'Gurgthock - Start of the last battle' UNION ALL
SELECT 46935, 18, 46999, 'Gurgthock - Emberscar the Devourer defeated' UNION ALL
SELECT 46948, 0, 46972, 'Lord Geoffery Tulvan - Intro' UNION ALL
SELECT 46948, 1, 47741, 'Lord Geoffery Tulvan - Transformation' UNION ALL
SELECT 47517, 0, 47756, 'Lord Geoffery Wildwolf - Transformed' UNION ALL
SELECT 47517, 1, 47757, 'Lord Geoffery Wildwolf - Undying Frenzy' UNION ALL
SELECT 46949, 0, 46973, 'Emberscar the Devourer - Intro' UNION ALL
SELECT 46949, 1, 48796, 'Emberscar the Devourer - Activate Pools' UNION ALL
SELECT 46949, 2, 48809, 'Emberscar the Devourer - Rain of Fire') `n` ON `n`.`i`= `b`.`ID`;
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_th_pool_of_lava', 'spell_th_magmatic_fault');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(90406, 'spell_th_pool_of_lava'),
(90333, 'spell_th_magmatic_fault');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`= 13 AND `SourceEntry`= 90409;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(13, 1, 90409, 0, 0, 31, 0, 3, 48549, 0, 0, 'Activate Pools - Implicit Target Pool of Lava');

-- The summoned consoles vanished in the same moment in which they had to give the credit (after 120 seconds)
UPDATE `smart_scripts` SET `action_param3`=130000 WHERE `source_type`=1 AND `entryorguid` IN (183770, 183956, 184311, 184312) AND `id`=1 AND `action_type`=12;

-- =====================================================================================================================
-- Hallow's End: the fires in the villages. Quests 11131, 11219, 12135 and 12139 (achievement 289, The Savior of Hallow's End)
-- and the training quests 11360, 11361, 11439, 11440, 11449 and 11450. Nothing of the event existed: no shade, no burning
-- houses, no use for the water bucket. The scripts are in Events/hallows_end.cpp.
-- Fire places, barrels and flight paths of the villages without own data come from the AzerothCore database (GPL).
-- =====================================================================================================================
UPDATE `creature_template` SET `ScriptName`='npc_hallows_end_orphan_matron' WHERE `entry` IN (23973, 24519);
UPDATE `creature_template` SET `ScriptName`='npc_hallows_end_shade_of_the_horseman' WHERE `entry`=23543;
UPDATE `creature_template` SET `ScriptName`='npc_hallows_end_training_fire' WHERE `entry`=23537;
-- The fires on the houses of Razor Hill, Brill and Azure Watch
UPDATE `creature` SET `ScriptName`='npc_hallows_end_village_fire' WHERE `id`=23537 AND (`guid` IN (86849, 86850) OR `guid` BETWEEN 361993 AND 362033 OR `guid` BETWEEN 362044 AND 362087);

DELETE FROM `creature` WHERE `guid` BETWEEN 471640 AND 471757;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `ScriptName`) VALUES
(471640, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9465.54, 63.2228, 55.8587, 6.25841, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471641, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9459.64, 40.9507, 64.302, 4.70195, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471642, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9461.98, 42.2018, 62.6981, 4.39564, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471643, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9457.22, 42.1101, 63.0202, 4.39564, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471644, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9464.66, 32.6633, 72.6435, 2.92302, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471645, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9459.58, 32.001, 72.8428, 2.58137, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471646, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9456.21, 29.1498, 73.8424, 4.05007, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471647, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9447.45, 94.5027, 68.9181, 5.28707, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471648, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9452.72, 92.2579, 68.34, 2.69918, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471649, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9451.72, 89.4413, 66.4258, 2.69918, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471650, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9452.03, 85.3028, 66.0526, 1.46217, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471651, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9454.76, 84.8473, 67.1419, 0.888833, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471652, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9457.31, 81.8038, 68.5692, 0.0327492, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471653, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9460.92, 87.7924, 69.1864, 0.826001, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471654, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9460.53, 84.1486, 69.4261, 1.83131, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471655, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9463.92, 83.2453, 67.4807, 0.181975, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471656, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9464.64, 87.1281, 67.2725, 0.181975, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471657, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9467.97, 86.5149, 65.9091, 0.181975, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471658, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9467.35, 82.9501, 66.12, 4.74121, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471659, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9461.64, 82.7853, 62.8236, 1.68601, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471660, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9465.66, 82.2127, 63.5708, 1.39934, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471661, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9467.38, 82.495, 60.0019, 1.43075, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471662, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9464.43, 78.7046, 57.1723, 1.35221, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471663, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9475.2, 30.0327, 74.3358, 6.1078, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471664, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9480.12, 31.2321, 68.8904, 6.06853, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471665, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9479.79, 36.6747, 68.3554, 5.96251, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471666, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9476.73, 38.4616, 72.8948, 4.83153, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471667, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9475.68, 43.5785, 72.9378, 4.15217, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471668, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9472.14, 43.2766, 75.3386, 1.50145, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471669, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9469.59, 36.15, 73.544, 4.28176, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471670, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9468.08, 39.4386, 73.0729, 2.55781, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471671, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9464.36, 37.7416, 70.4258, 3.0212, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471672, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9453.91, 32.6336, 72.2759, 5.51876, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471673, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9454.65, 36.8722, 69.8408, 5.51876, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471674, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9457.34, 39.4545, 68.205, 5.51091, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Goldshire
(471675, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5574.76, -506.924, 411.857, 3.03056, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471676, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5611.94, -514.303, 408.835, 5.98344, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471677, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5611.25, -519.612, 413.429, 3.12459, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471678, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5608.77, -513.703, 413.382, 3.12459, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471679, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5604.14, -513.782, 413.307, 1.65982, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471680, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5598.68, -513.39, 414.025, 5.2648, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471681, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5599.48, -512.527, 408.986, 5.44544, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471682, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5592.6, -508.075, 403.549, 5.63393, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471683, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5591.12, -503.569, 413.127, 4.18881, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471684, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5588.98, -504.686, 417.844, 4.4205, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471685, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5584.89, -505.9, 418.015, 4.98991, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471686, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5585.14, -501.982, 411.204, 4.52654, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471687, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5579.4, -503.062, 411.204, 4.52654, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471688, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5581.88, -503.502, 412.972, 4.97814, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471689, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5568.61, -467.541, 401.123, 1.35745, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471690, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5577.59, -503.351, 412.58, 5.1038, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471691, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5584.31, -463.29, 402.817, 1.96613, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471692, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5573.77, -461.494, 406.449, 0.874428, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471693, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5573.51, -463.361, 412.5, 1.12183, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471694, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5573.96, -458.593, 414.022, 0.717348, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471695, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5580.72, -460.588, 414.27, 0.717348, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471696, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5584.24, -463.413, 413.694, 0.744837, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471697, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5586.42, -463.204, 413.173, 1.76193, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471698, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5584.51, -460.476, 414.328, 0.717348, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Kharanos
(471699, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4143.24, -12480.3, 59.1901, 3.6945, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471700, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4213.76, -12522.2, 49.9588, 2.51248, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471701, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4220.41, -12513.9, 55.3889, 4.21287, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471702, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4218.98, -12516.4, 57.0657, 4.28355, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471703, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4214.63, -12510.5, 45.8161, 4.28355, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471704, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4212.18, -12516.2, 47.8073, 4.07935, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471705, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4214.56, -12511.7, 50.0078, 4.07935, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471706, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4217.74, -12510.1, 49.9338, 4.07935, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471707, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4216.54, -12512.4, 55.5226, 3.39998, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471708, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4215.28, -12517.6, 54.9709, 3.39998, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471709, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4211.67, -12518.9, 45.71, 3.39998, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471710, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4131.52, -12495.8, 48.5822, 2.74417, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471711, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4139.22, -12494, 51.0504, 4.1736, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471712, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4139.9, -12488.4, 52.8402, 0.674645, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471713, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4143.31, -12491.2, 45.4552, 0.674645, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471714, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4149.02, -12488.3, 46.8758, 0.729623, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471715, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4150.42, -12483.7, 53.1023, 0.686426, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471716, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4143.13, -12484.7, 56.3242, 0.580398, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471717, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4145.57, -12481, 57.9442, 0.580398, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471718, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4148.24, -12473.6, 56.7172, 0.580398, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471719, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4146.32, -12476.6, 56.7172, 0.580398, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471720, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4150.45, -12479.5, 50.3434, 0.580398, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471721, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4151.89, -12477, 50.0254, 0.517566, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471722, 23537, 530, 3524, 3576, 1, 0, 169, 0, -1, 0, 0, -4155.03, -12472.6, 52.0268, 4.12647, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Azure Watch
(471723, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9505.5, -6841.49, 18.228, 4.45473, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471724, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9509.24, -6842.47, 17.0566, 4.45473, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471725, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9485.45, -6827.55, 16.6444, 3.39052, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471726, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9488.82, -6839.38, 33.1865, 3.96386, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471727, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9485.72, -6837.64, 33.1021, 5.80169, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471728, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9492.07, -6842.72, 33.1321, 2.33809, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471729, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9490.71, -6839.79, 30.2413, 3.65363, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471730, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9487.77, -6836.72, 29.9833, 3.65363, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471731, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9487.71, -6838.23, 24.0048, 3.6929, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471732, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9485, -6835.48, 21.9232, 3.79893, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471733, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9485.42, -6835.9, 18.184, 3.82249, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471734, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9489.2, -6839.72, 27.0619, 4.01491, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471735, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9492.48, -6843.05, 27.0625, 4.01491, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471736, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9493.01, -6843.59, 19.9351, 4.01491, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471737, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9493.61, -6841.92, 18.2747, 4.01491, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471738, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9517.58, -6851.59, 18.0884, 4.39583, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471739, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9537.31, -6859.92, 26.9436, 4.77675, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471740, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9527.1, -6861.42, 32.3293, 4.65108, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471741, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9530.93, -6861.8, 33.3419, 5.09483, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471742, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9523.08, -6861.09, 33.994, 4.18377, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471743, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9522.55, -6861.44, 18.7315, 4.37619, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471744, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9518.12, -6861.42, 18.7342, 4.37619, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471745, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9520.42, -6861.43, 23.6705, 4.37619, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471746, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9522.7, -6861.44, 28.1221, 4.71391, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471747, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9529.84, -6861.48, 28.1221, 4.71391, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471748, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9529.8, -6861.48, 21.5105, 4.9456, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471749, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9534.08, -6861.51, 23.6283, 4.67464, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'), -- Falconwing Square
(471750, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9534.31, -6856.01, 19.8163, 4.56076, 30, 0, 0, 0, 0, 0, 'npc_hallows_end_village_fire'); -- Falconwing Square
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `ScriptName`) VALUES
(471751, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5749.33, -528.28, 401.996, 0, 30, 0, 0, 0, 0, 0, ''), -- training place of Kharanos
(471752, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5759.62, -528.475, 404.934, 0, 30, 0, 0, 0, 0, 0, ''), -- training place of Kharanos
(471753, 23537, 0, 1, 131, 1, 0, 169, 0, -1, 0, 0, -5753.37, -532.95, 406.552, 0, 30, 0, 0, 0, 0, 0, ''), -- training place of Kharanos
(471754, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9328.42, 56.2903, 66.1476, 0, 30, 0, 0, 0, 0, 0, ''), -- training place of Goldshire
(471755, 23537, 0, 12, 87, 1, 0, 169, 0, -1, 0, 0, -9314.8, 52.3222, 76.3677, 0, 30, 0, 0, 0, 0, 0, ''), -- training place of Goldshire
(471756, 23537, 1, 14, 362, 1, 0, 169, 0, -1, 0, 0, 288.169, -4562.44, 31.05, 0, 30, 0, 0, 0, 0, 0, ''), -- training place of Razor Hill
(471757, 23537, 530, 3430, 3665, 1, 0, 169, 0, -1, 0, 0, 9234.65, -6785.25, 25.4626, 0, 30, 0, 0, 0, 0, 0, ''); -- training place of Falconwing Square

DELETE FROM `gameobject` WHERE `guid` BETWEEN 471640 AND 471647;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(471640, 186234, 0, 1, 131, 1, 0, 169, 0, -1, -5624.02, -478.674, 396.98, 0, 0, 0, 0, 1, 2, 255, 1), -- Kharanos
(471641, 186615, 0, 1, 131, 1, 0, 169, 0, -1, -5625.19, -477.314, 396.98, 0, 0, 0, 0, 1, 2, 255, 1), -- Kharanos
(471642, 186614, 0, 1, 131, 1, 0, 169, 0, -1, -5623.49, -477.086, 396.98, 0, 0, 0, 0, 1, 2, 255, 1), -- Kharanos
(471643, 186614, 0, 1, 131, 1, 0, 169, 0, -1, -5622.25, -478.181, 396.98, 0, 0, 0, 0, 1, 2, 255, 1), -- Kharanos
(471644, 186234, 0, 1, 131, 1, 0, 169, 0, -1, -5751.9, -483.793, 396.849, 0, 0, 0, 0, 1, 2, 255, 1), -- Kharanos, training place
(471645, 186234, 0, 12, 87, 1, 0, 169, 0, -1, -9374.96, 52.444, 60.9188, 0, 0, 0, 0, 1, 2, 255, 1), -- Goldshire, training place
(471646, 186234, 1, 14, 362, 1, 0, 169, 0, -1, 239.629, -4562.01, 14.2722, 0, 0, 0, 0, 1, 2, 255, 1), -- Razor Hill, training place
(471647, 186234, 1, 14, 362, 1, 0, 169, 0, -1, 310, -4735, 9.33, 0, 0, 0, 0, 1, 2, 255, 1); -- Razor Hill, estimate: the only other barrel is up to 90 yards away from the burning houses

-- All of it belongs to Hallow's End only, a part of it was also shown during Brewfest
DELETE FROM `game_event_creature` WHERE `eventEntry`=24 AND `guid` IN (SELECT `guid` FROM `creature` WHERE `id` IN (23537, 23973));
DELETE FROM `game_event_creature` WHERE `guid` BETWEEN 471640 AND 471757;
INSERT INTO `game_event_creature` (`eventEntry`, `guid`) SELECT 12, `guid` FROM `creature` WHERE `guid` BETWEEN 471640 AND 471757;
DELETE FROM `game_event_gameobject` WHERE `guid` BETWEEN 471640 AND 471647;
INSERT INTO `game_event_gameobject` (`eventEntry`, `guid`) SELECT 12, `guid` FROM `gameobject` WHERE `guid` BETWEEN 471640 AND 471647;

DELETE FROM `waypoint_data` WHERE `id` BETWEEN 235431 AND 235436;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `move_type`) VALUES
(235431, 1, -9493.13, 48.0931, 68.8011, NULL, 0, 1),
(235431, 2, -9472.48, 62.7176, 62.4377, NULL, 0, 1),
(235431, 3, -9449.23, 48.8853, 70.4465, NULL, 0, 1),
(235431, 4, -9449.31, 36.8767, 72.8573, NULL, 0, 1),
(235431, 5, -9469.2, 35.2593, 80.4789, NULL, 0, 1),
(235431, 6, -9476.5, 43.7763, 80.5768, NULL, 0, 1),
(235431, 7, -9464.59, 85.4764, 78.0436, NULL, 0, 1),
(235431, 8, -9452.45, 89.6347, 77.4558, NULL, 0, 1),
(235431, 9, -9445.35, 84.8708, 76.845, NULL, 0, 1),
(235431, 10, -9448.57, 73.954, 76.5538, NULL, 0, 1),
(235431, 11, -9474.75, 66.0551, 80.3692, NULL, 0, 1),
(235431, 12, -9473.75, 66.0551, 80.3692, NULL, 0, 1),
(235432, 1, -5572.09, -493.918, 413.088, NULL, 0, 1),
(235432, 2, -5602.24, -492.529, 411.327, NULL, 0, 1),
(235432, 3, -5635.16, -480.489, 401.794, NULL, 0, 1),
(235432, 4, -5633.83, -470.215, 404.044, NULL, 0, 1),
(235432, 5, -5622, -463.02, 407.823, NULL, 0, 1),
(235432, 6, -5603.51, -463.393, 412.264, NULL, 0, 1),
(235432, 7, -5596.9, -446.581, 416.874, NULL, 0, 1),
(235432, 8, -5590.26, -444.914, 425.917, NULL, 0, 1),
(235432, 9, -5575.62, -456.575, 424.062, NULL, 0, 1),
(235432, 10, -5562.93, -475.101, 429.47, NULL, 0, 1),
(235432, 11, -5587.02, -480.673, 419.712, NULL, 0, 1),
(235433, 1, -4158.92, -12474.5, 57.6877, NULL, 0, 1),
(235433, 2, -4149.9, -12499.8, 55.3287, NULL, 0, 1),
(235433, 3, -4160.06, -12528, 49.7539, NULL, 0, 1),
(235433, 4, -4189.31, -12524.3, 67.2411, NULL, 0, 1),
(235433, 5, -4205.74, -12532.1, 64.5351, NULL, 0, 1),
(235433, 6, -4216.64, -12528.2, 63.3098, NULL, 0, 1),
(235433, 7, -4207.4, -12503.8, 62.9955, NULL, 0, 1),
(235433, 8, -4186.86, -12492.8, 60.1848, NULL, 0, 1),
(235433, 9, -4174.64, -12499, 73.4966, NULL, 0, 1),
(235434, 1, 330.012, -4760.3, 25.6922, NULL, 0, 1),
(235434, 2, 304.91, -4765.39, 15.8638, NULL, 0, 1),
(235434, 3, 301.86, -4743.94, 20.7011, NULL, 0, 1),
(235434, 4, 309.97, -4716.32, 24.9401, NULL, 0, 1),
(235434, 5, 326.66, -4709.62, 27.1919, NULL, 0, 1),
(235434, 6, 345.85, -4713.88, 29.6655, NULL, 0, 1),
(235434, 7, 368.08, -4705.2, 32.3836, NULL, 0, 1),
(235434, 8, 374.094, -4720.59, 30.957, NULL, 0, 1),
(235434, 9, 325.143, -4733.62, 35.8289, NULL, 0, 1),
(235435, 1, 2219.06, 281.009, 52.45, NULL, 0, 1),
(235435, 2, 2241.25, 297.52, 43.7327, NULL, 0, 1),
(235435, 3, 2274.95, 305.308, 38.4187, NULL, 0, 1),
(235435, 4, 2278.97, 299.66, 52.3487, NULL, 0, 1),
(235435, 5, 2288.88, 280.746, 67.0288, NULL, 0, 1),
(235435, 6, 2269.29, 268.162, 56.6651, NULL, 0, 1),
(235435, 7, 2267.19, 239.023, 56.9931, NULL, 0, 1),
(235435, 8, 2238.28, 236.233, 55.7377, NULL, 0, 1),
(235435, 9, 2228.26, 253.414, 49.4476, NULL, 0, 1),
(235435, 10, 2241.27, 275.894, 41.3221, NULL, 0, 1),
(235435, 11, 2263.52, 296.479, 65.8, NULL, 0, 1),
(235435, 12, 2258.47, 292.451, 62.7599, NULL, 0, 1),
(235436, 1, 9541.06, -6838.29, 21.2302, NULL, 0, 1),
(235436, 2, 9528.65, -6852.61, 31.3788, NULL, 0, 1),
(235436, 3, 9514.61, -6853.57, 31.1926, NULL, 0, 1),
(235436, 4, 9498.61, -6836.72, 30.143, NULL, 0, 1),
(235436, 5, 9485.69, -6820.25, 29.7564, NULL, 0, 1),
(235436, 6, 9494.28, -6802.62, 23.1539, NULL, 0, 1),
(235436, 7, 9515.9, -6789.68, 30.1268, NULL, 0, 1),
(235436, 8, 9535.82, -6795.01, 26.1349, NULL, 0, 1),
(235436, 9, 9531.41, -6812.67, 22.2707, NULL, 0, 1),
(235436, 10, 9515.89, -6826.04, 28.0319, NULL, 0, 1),
(235436, 11, 9508.7, -6812.54, 41.3166, NULL, 0, 1);

DELETE FROM `creature_text` WHERE `CreatureID`=23543;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(23543, 0, 0, 'Prepare yourselves, the bells have tolled! Shelter your weak, your young and your old! Each of you shall pay the final sum. Cry for mercy, the reckoning has come!', 14, 0, 100, 0, 0, 11966, 22022, 0, 'Shade of the Horseman - Arrival'),
(23543, 1, 0, 'The sky is dark.  The fire burns.  You strive in vain as Fate''s wheel turns.', 14, 0, 100, 0, 0, 12570, 22034, 0, 'Shade of the Horseman - After two and a half minutes'),
(23543, 2, 0, 'The town still burns, a cleansing fire!  Time is short, I''ll soon retire!', 14, 0, 100, 0, 0, 12571, 22035, 0, 'Shade of the Horseman - Two minutes left'),
(23543, 3, 0, 'Fire consumes! You''ve tried and failed.  Let there be no doubt, justice prevailed!', 14, 0, 100, 0, 0, 11967, 22026, 0, 'Shade of the Horseman - The fires win'),
(23543, 4, 0, 'My flames have died, left not a spark. I shall send you myself, to the lifeless dark.', 14, 0, 100, 0, 0, 11968, 22027, 0, 'Shade of the Horseman - All fires are out'),
(23543, 5, 0, 'So eager you are, for my blood to spill. Yet to vanquish me, ''tis my head you must kill!', 14, 0, 100, 0, 0, 11969, 22757, 0, 'Shade of the Horseman - Death');

DELETE FROM `spell_script_names` WHERE `spell_id`=42339;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(42339, 'spell_hallows_end_bucket_lands');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (42079, 42242, 42339, 42348, 47775);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (11131, 11219, 12135, 12139);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 7, 42079, 0, 0, 31, 0, 3, 23537, 0, 0, 0, 0, '', 'Fire spreads to other fire places'),
(13, 7, 42079, 0, 0, 1, 0, 42074, 0, 0, 1, 0, 0, '', 'Fire spreads to fire places that do not burn'),
(13, 1, 42339, 0, 0, 31, 0, 3, 23537, 0, 0, 0, 0, '', 'Bucket Lands on fires'),
(13, 1, 42339, 0, 1, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Bucket Lands on players'),
(13, 3, 42348, 0, 0, 31, 0, 3, 23537, 0, 0, 0, 0, '', 'Water splash hits fires'),
(13, 3, 42242, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Quest credit for players'),
(13, 3, 47775, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Quest credit for players'),
(19, 0, 11131, 0, 0, 29, 0, 23543, 150, 0, 0, 0, 0, '', 'Stop the Fires! - Only while the Shade of the Horseman is there'),
(19, 0, 11219, 0, 0, 29, 0, 23543, 150, 0, 0, 0, 0, '', 'Stop the Fires! - Only while the Shade of the Horseman is there'),
(19, 0, 12135, 0, 0, 29, 0, 23543, 150, 0, 1, 0, 0, '', 'Let the Fires Come! - Only without the Shade of the Horseman'),
(19, 0, 12135, 0, 0, 30, 0, 186887, 150, 0, 1, 0, 0, '', 'Let the Fires Come! - Only without the Large Jack-o''-Lantern'),
(19, 0, 12139, 0, 0, 29, 0, 23543, 150, 0, 1, 0, 0, '', 'Let the Fires Come! - Only without the Shade of the Horseman'),
(19, 0, 12139, 0, 0, 30, 0, 186887, 150, 0, 1, 0, 0, '', 'Let the Fires Come! - Only without the Large Jack-o''-Lantern');

-- Only one of the two quests a day
UPDATE `quest_template_addon` SET `ExclusiveGroup`=11131 WHERE `ID` IN (11131, 12135);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=11219 WHERE `ID` IN (11219, 12139);

-- 12274 A Fall From Grace (Dragonblight, 1356): the disguise 48761/48763 has one proc charge that any positive spell uses up. The bell itself makes the player
-- cast 48753, the disguise was gone with it and High Abbot Landgren (Scarlet Onslaught, hostile) did not talk to anybody. Spells that neither heal nor hurt keep it now.
DELETE FROM `spell_proc` WHERE `SpellId` IN (48761, 48763);
INSERT INTO `spell_proc` (`SpellId`, `SpellTypeMask`, `SpellPhaseMask`) VALUES
(48761, 3, 2),
(48763, 3, 2);
