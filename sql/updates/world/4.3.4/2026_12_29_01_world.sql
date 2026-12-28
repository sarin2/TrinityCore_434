-- bl_c3b: Stratholme (329), Scholomance (289) and Dire Maul (429)
-- Timmy the Cruel: after a wipe he comes back (state FAIL was not allowed)
UPDATE `instance_spawn_groups` SET `bossStates` = 21 WHERE `instanceMapId` = 329 AND `bossStateId` = 1 AND `spawnGroupId` = 461;
-- Stratholme: lines of Slaughter Square, of the acolytes, of Barthilas and of the two end scenes
DELETE FROM `creature_text` WHERE (`CreatureID` = 10394 AND `GroupID` = 0) OR (`CreatureID` = 10399 AND `GroupID` = 0) OR (`CreatureID` = 10435 AND `GroupID` = 0) OR (`CreatureID` = 10439 AND `GroupID` = 0) OR (`CreatureID` = 45200 AND `GroupID` = 0) OR (`CreatureID` = 45200 AND `GroupID` = 1) OR (`CreatureID` = 45200 AND `GroupID` = 2) OR (`CreatureID` = 45200 AND `GroupID` = 3) OR (`CreatureID` = 45200 AND `GroupID` = 4) OR (`CreatureID` = 45329 AND `GroupID` = 0) OR (`CreatureID` = 45329 AND `GroupID` = 1) OR (`CreatureID` = 45329 AND `GroupID` = 2) OR (`CreatureID` = 45329 AND `GroupID` = 3) OR (`CreatureID` = 45412 AND `GroupID` = 3) OR (`CreatureID` = 45412 AND `GroupID` = 4) OR (`CreatureID` = 45412 AND `GroupID` = 5) OR (`CreatureID` = 45412 AND `GroupID` = 6);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(45412, 3, 0, 'So you see fit to toy with the Lich King''s creations? Ramstein, be sure to give the intruders a proper greeting.', 14, 0, 100, 0, 0, 0, 6398, 3, 'Lord Aurius Rivendare - sends Ramstein'),
(45412, 4, 0, 'Time to take matters into my own hands. Come. Enter my domain and challenge the might of the Scourge!', 14, 0, 100, 0, 0, 0, 6401, 3, 'Lord Aurius Rivendare - the sentries are dead'),
(45412, 5, 0, 'The Ash''ari Crystals have been destroyed! The Slaughterhouse is vulnerable!', 14, 0, 100, 0, 0, 0, 6289, 3, 'Lord Aurius Rivendare - the last crystal has fallen'),
(45412, 6, 0, '%s raises an undead servant back to life!', 16, 0, 100, 0, 0, 0, 6511, 0, 'Lord Aurius Rivendare - Raise Dead'),
(10439, 0, 0, 'Ramstein hunger for flesh!', 14, 0, 100, 0, 0, 0, 6425, 0, 'Ramstein the Gorger - on appearing'),
(10394, 0, 0, 'Who dares disturb our master?', 14, 0, 100, 0, 0, 0, 6415, 0, 'Black Guard Sentry - on appearing'),
(10399, 0, 0, 'An Ash''ari Crystal has fallen! Stay true to the Lich King, my brethren, and attempt to resummon it.', 14, 0, 100, 0, 0, 0, 6526, 3, 'Thuzadin Acolyte - a crystal has fallen'),
(10399, 0, 1, 'One of the Ash''ari Crystals has been destroyed!  Slay the intruders!', 14, 0, 100, 0, 0, 0, 6492, 3, 'Thuzadin Acolyte - a crystal has fallen'),
(10399, 0, 2, 'An Ash''ari Crystal has been toppled! Restore the ziggurat before the Slaughterhouse is vulnerable!', 14, 0, 100, 0, 0, 0, 6527, 3, 'Thuzadin Acolyte - a crystal has fallen'),
(10435, 0, 0, 'Intruders at the Service Gate! Lord Rivendare must be warned!', 14, 0, 100, 0, 0, 0, 6162, 0, 'Magistrate Barthilas - runs to warn Rivendare'),
(45200, 0, 0, 'Well done, heroes. Balnazzar had been a threat for far too long. He had a hand in the Scourge and the Scarlet Crusade, two of our most difficult foes. The Risen may have tipped the balance against us, had they time to fester.', 12, 0, 100, 1, 0, 0, 45537, 0, 'Eligor Dawnbringer - after Balnazzar 1'),
(45200, 1, 0, 'Regrettably, Balnazzar is not yet finished. Defeating a dreadlord in the mortal plane only sends it back to the Twisting Nether. He will be back one day, perhaps even working again with his brothers, Varimathras and Detheroc.', 12, 0, 100, 1, 0, 0, 45538, 0, 'Eligor Dawnbringer - after Balnazzar 2'),
(45200, 2, 0, 'For now, we have regained control over this half of Stratholme and should rejoice for that. The former Bastion of the Silver Hand is back in the hands of its rightful owners. Countless treasures to the order reside here, and we now have a fortified location to launch our next assault.', 12, 0, 100, 1, 0, 0, 45539, 0, 'Eligor Dawnbringer - after Balnazzar 3'),
(45200, 3, 0, 'That is where you come in, heroes. The war for Stratholme is not yet over. Leave this area and travel east to the Eastwall Gate. It is the service entrance to the city, and the last remaining opening into Lord Aurius Rivendare''s scourge-infested domain. If we defeat him, Stratholme will be ours once more.', 12, 0, 100, 1, 0, 0, 45540, 0, 'Eligor Dawnbringer - after Balnazzar 4'),
(45200, 4, 0, 'I will meet you in Alonsus Chapel. It is the holy place where Uther the Lightbringer was ordained into the Silver Hand. It is the only building the Scourge cannot touch, and will be our forward base of operations in that half of the city. With your help, Stratholme will become the capital of the Light and a new beginning for Lordaeron.', 12, 0, 100, 1, 0, 0, 45541, 0, 'Eligor Dawnbringer - after Balnazzar 5'),
(45329, 0, 0, 'You''ve done it, heroes! Stratholme is ours! Come, we wait just outside the Slaughterhouse!', 14, 0, 100, 0, 0, 0, 45606, 3, 'Eligor Dawnbringer - Rivendare is dead'),
(45329, 1, 0, 'Your actions were pivotal in successfully reclaiming the city. Rivendare''s death signifies the beginning of a new era for the Plaguelands. The few remaining Scourge should fall easily, and the land will at last be reborn.', 12, 0, 100, 1, 0, 0, 45607, 0, 'Eligor Dawnbringer - after Rivendare 1'),
(45329, 2, 0, 'Stratholme may take quite some time to be rebuilt and fully cleansed, but it is an effort I will take great pleasure in watching unfold. Perhaps one day we will see the next great defender of the Light armed in the Bastion of the Silver Hand, or ordained in Alonsus Chapel. No matter the outcome, our work here will bear great fruit one day.', 12, 0, 100, 1, 0, 0, 45608, 0, 'Eligor Dawnbringer - after Rivendare 2'),
(45329, 3, 0, 'Thank you, brave heroes. Thank you for showing Azeroth that no matter how overhwelming the darkness becomes, a single Light can pierce through.', 12, 0, 100, 1, 0, 0, 45609, 0, 'Eligor Dawnbringer - after Rivendare 3');
-- Stratholme: every opened postbox is counted, the third one calls Postmaster Malown
DELETE FROM `smart_scripts` WHERE `source_type` = 1 AND `id` = 1 AND `entryorguid` IN (176346, 176349, 176350, 176351, 176352, 176353);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(176346, 1, 1, 0, 70, 0, 100, 0, 2, 0, 0, 0, 0, 34, 8, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Postbox - On Gameobject State Changed - Set Instance Data 8 to 1'),
(176349, 1, 1, 0, 70, 0, 100, 0, 2, 0, 0, 0, 0, 34, 8, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Postbox - On Gameobject State Changed - Set Instance Data 8 to 2'),
(176350, 1, 1, 0, 70, 0, 100, 0, 2, 0, 0, 0, 0, 34, 8, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Postbox - On Gameobject State Changed - Set Instance Data 8 to 3'),
(176351, 1, 1, 0, 70, 0, 100, 0, 2, 0, 0, 0, 0, 34, 8, 4, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Postbox - On Gameobject State Changed - Set Instance Data 8 to 4'),
(176352, 1, 1, 0, 70, 0, 100, 0, 2, 0, 0, 0, 0, 34, 8, 5, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Postbox - On Gameobject State Changed - Set Instance Data 8 to 5'),
(176353, 1, 1, 0, 70, 0, 100, 0, 2, 0, 0, 0, 0, 34, 8, 6, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Postbox - On Gameobject State Changed - Set Instance Data 8 to 6');
-- Magistrate Barthilas: the way from the service entrance to Slaughter Square
DELETE FROM `waypoint_data` WHERE `id` = 104350;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `move_type`) VALUES
(104350, 1, 3727, -3599, 142.1, NULL, 1),
(104350, 2, 3782, -3590, 144.1, NULL, 1),
(104350, 3, 3908, -3545, 135.8, NULL, 1),
(104350, 4, 4000, -3570, 126.3, NULL, 1),
(104350, 5, 4068.284, -3535.678, 122.771, 2.5, 1);
-- Stratholme: the Argent Crusade comes when Balnazzar (0) or Lord Aurius Rivendare (1) is dead (places of the crusaders are estimates)
DELETE FROM `creature_summon_groups` WHERE `summonerId` = 329 AND `summonerType` = 2 AND `groupId` IN (0, 1);
INSERT INTO `creature_summon_groups` (`summonerId`, `summonerType`, `groupId`, `entry`, `position_x`, `position_y`, `position_z`, `orientation`, `summonType`, `summonTime`) VALUES
(329, 2, 0, 45200, 3462, -3083, 135.2, 2.6, 7, 0),
(329, 2, 0, 45323, 3465, -3085, 135.9, 2.6, 7, 0),
(329, 2, 0, 45346, 3480, -3374, 135.1, 0, 7, 0),
(329, 2, 0, 45346, 3490, -3378, 135.2, 0, 7, 0),
(329, 2, 0, 45346, 3546, -3362, 131.2, 0, 7, 0),
(329, 2, 0, 45346, 3520, -3322, 131, 0, 7, 0),
(329, 2, 0, 45346, 3598, -3480, 135, 0, 7, 0),
(329, 2, 0, 45346, 3625, -3510, 137, 0, 7, 0),
(329, 2, 1, 45329, 4032.8, -3404, 115.6, 4.71, 7, 0),
(329, 2, 1, 45456, 3862, -3568, 140, 0, 7, 0),
(329, 2, 1, 45456, 3872, -3684, 142.6, 0, 7, 0),
(329, 2, 1, 45456, 3985, -3558, 125.8, 0, 7, 0),
(329, 2, 1, 45456, 3996, -3603, 129, 0, 7, 0),
(329, 2, 1, 45456, 4016, -3534, 122.6, 0, 7, 0),
(329, 2, 1, 45456, 3970, -3632, 131.5, 0, 7, 0);
-- Stratholme: Eligor Dawnbringer holds his speeches
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (45200, 45323, 45329);
DELETE FROM `smart_scripts` WHERE (`source_type` = 0 AND `entryorguid` IN (45200, 45323, 45329)) OR (`source_type` = 9 AND `entryorguid` IN (4520000, 4532900));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45200, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 4520000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Data Set 1 1 - Run Script'),
(45200, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 3431, -3060, 136.8, 0, 'Eligor Dawnbringer - On Data Set 1 1 - Move To Position'),
(45200, 0, 2, 0, 38, 0, 100, 0, 1, 2, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 3431, -3060, 136.8, 0, 'Eligor Dawnbringer - On Data Set 1 2 - Move To Position'),
(45323, 0, 0, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 3435, -3056, 136.8, 0, 'Packmaster Stonebruiser - On Data Set 1 1 - Move To Position'),
(45323, 0, 1, 0, 38, 0, 100, 0, 1, 2, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 3435, -3056, 136.8, 0, 'Packmaster Stonebruiser - On Data Set 1 2 - Move To Position'),
(45329, 0, 0, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Data Set 1 1 - Set Event Phase 1'),
(45329, 0, 1, 0, 10, 1, 100, 1, 0, 20, 0, 0, 1, 80, 4532900, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - Out Of Combat LoS - Run Script (Phase 1) (No Repeat)'),
(4520000, 9, 0, 0, 0, 0, 100, 0, 12000, 12000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Script - Say Line 0'),
(4520000, 9, 1, 0, 0, 0, 100, 0, 18000, 18000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Script - Say Line 1'),
(4520000, 9, 2, 0, 0, 0, 100, 0, 19000, 19000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Script - Say Line 2'),
(4520000, 9, 3, 0, 0, 0, 100, 0, 20000, 20000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Script - Say Line 3'),
(4520000, 9, 4, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Script - Say Line 4'),
(4532900, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Script - Say Line 1'),
(4532900, 9, 1, 0, 0, 0, 100, 0, 16000, 16000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Script - Say Line 2'),
(4532900, 9, 2, 0, 0, 0, 100, 0, 24000, 24000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eligor Dawnbringer - On Script - Say Line 3');
-- Hearthsinger Forresten: rhythm of the lullaby and the shout, shoots only from a distance
UPDATE `smart_scripts` SET `event_type` = 9, `event_param1` = 5, `event_param2` = 30, `event_param3` = 2300, `event_param4` = 3900, `comment` = 'Hearthsinger Forresten - Within 5-30 Range - Cast Shoot (Normal Dungeon)' WHERE `entryorguid` = 10558 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 8000, `event_param2` = 8000, `event_param3` = 11000, `event_param4` = 11000 WHERE `entryorguid` = 10558 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_param1` = 9500, `event_param2` = 9500, `event_param3` = 11100, `event_param4` = 11100 WHERE `entryorguid` = 10558 AND `source_type` = 0 AND `id` = 2;
-- Instructor Galford: rhythm of Fire Nova, Pyroblast and Burning Winds
UPDATE `smart_scripts` SET `event_param1` = 1400, `event_param2` = 1400, `event_param3` = 7300, `event_param4` = 7300 WHERE `entryorguid` = 10811 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 7000, `event_param2` = 7000, `event_param3` = 9700, `event_param4` = 9700, `event_chance` = 100 WHERE `entryorguid` = 10811 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_param1` = 7000, `event_param2` = 7000, `event_param3` = 9700, `event_param4` = 9700, `event_chance` = 100 WHERE `entryorguid` = 10811 AND `source_type` = 0 AND `id` = 2;
-- Commander Malor: rhythm of Ground Smash and Head Crack
UPDATE `smart_scripts` SET `event_param1` = 6200, `event_param2` = 6200, `event_param3` = 8000, `event_param4` = 8000 WHERE `entryorguid` = 11032 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 10100, `event_param2` = 10100, `event_param3` = 12500, `event_param4` = 12500 WHERE `entryorguid` = 11032 AND `source_type` = 0 AND `id` = 2;
-- Gordok Tribute: food, drink and potions always, one item for every ogre who was alive when the king died (loot modes 2 to 32 of the instance script)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 16577;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(16577, 8766, 0, 100, 0, 0, 1, 0, 15, 20, ''),
(16577, 8952, 0, 100, 0, 0, 1, 0, 15, 20, ''),
(16577, 13444, 0, 100, 0, 0, 1, 0, 2, 5, ''),
(16577, 13446, 0, 100, 0, 0, 1, 0, 2, 5, ''),
(16577, 1, 12007, 100, 0, 0, 2, 0, 1, 1, 'Gordok Tribute - 1. guard'),
(16577, 2, 12007, 100, 0, 0, 4, 0, 1, 1, 'Gordok Tribute - 2. guard'),
(16577, 3, 12007, 100, 0, 0, 8, 0, 1, 1, 'Gordok Tribute - 3. guard'),
(16577, 4, 12007, 100, 0, 0, 16, 0, 1, 1, 'Gordok Tribute - 4. guard'),
(16577, 5, 12007, 100, 0, 0, 32, 0, 1, 1, 'Gordok Tribute - 5. guard');
-- Gordok Tribute: Mizzle the Crafty is brought by the instance script, so that he also comes when Cho'Rush is dead and waits again after his grid was unloaded
DELETE FROM `smart_scripts` WHERE `entryorguid` = 14324 AND `source_type` = 0 AND `id` IN (30);
UPDATE `smart_scripts` SET `link` = 31 WHERE `entryorguid` = 14324 AND `source_type` = 0 AND `id` = 29;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 14353 AND `source_type` = 0 AND `id` IN (0, 10, 11);
UPDATE `smart_scripts` SET `link` = 11 WHERE `entryorguid` = 14353 AND `source_type` = 0 AND `id` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(14353, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 53, 0, 14353, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mizzle the Crafty - On Data Set 1 1 - Start WP'),
(14353, 0, 10, 0, 38, 0, 100, 0, 1, 2, 0, 0, 0, 81, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mizzle the Crafty - On Data Set 1 2 - Set NPC Flags'),
(14353, 0, 11, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 34, 1, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mizzle the Crafty - On Gossip Option Selected - Set Instance Data');
-- Gordok Tribute: the instance script remembers that the chest was opened
UPDATE `gameobject_template` SET `ScriptName` = 'go_dire_maul_gordok_tribute' WHERE `entry` = 179564;
-- Gordok Tribute: the whole list of items (the two percent of the epic one are an estimate)
DELETE FROM `reference_loot_template` WHERE `Entry` = 12007;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(12007, 18475, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18476, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18477, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18478, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18479, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18480, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18481, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18482, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18495, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18499, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18500, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18528, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18529, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18530, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18531, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18532, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18533, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18534, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18537, 0, 0, 0, 0, 1, 1, 1, 1, ''),
(12007, 18538, 0, 2, 0, 0, 1, 1, 1, 1, ''),
(12007, 18655, 0, 0, 0, 0, 1, 1, 1, 1, '');
-- Immol'thar: rhythm of Trample, Eye and Portal; his eyes vanish after a wipe and are not more than ten
UPDATE `smart_scripts` SET `event_param1` = 6500, `event_param2` = 6500, `event_param3` = 7300, `event_param4` = 7300 WHERE `entryorguid` = 11496 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 11300, `event_param2` = 11300, `event_param3` = 9700, `event_param4` = 9700 WHERE `entryorguid` = 11496 AND `source_type` = 0 AND `id` = 2;
UPDATE `smart_scripts` SET `event_param1` = 12900, `event_param2` = 12900, `event_param3` = 12100, `event_param4` = 12100 WHERE `entryorguid` = 11496 AND `source_type` = 0 AND `id` = 3;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 11496 AND `source_type` = 0 AND `id` IN (6);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(11496, 0, 6, 0, 7, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 11, 14396, 200, 1, 0, 0, 0, 0, 'Immol''thar - On Evade - Despawn ''Eye of Immol''thar''');
DELETE FROM `spell_script_names` WHERE `spell_id` = 22899 AND `ScriptName` = 'spell_immolthar_eye_of_immolthar';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(22899, 'spell_immolthar_eye_of_immolthar');
-- Tendris Warpwood: rhythm of Trample and Grasping Vines
UPDATE `smart_scripts` SET `event_param1` = 7100, `event_param2` = 7100, `event_param3` = 5600, `event_param4` = 5600 WHERE `entryorguid` = 11489 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 11800, `event_param2` = 11800, `event_param3` = 14500, `event_param4` = 14500 WHERE `entryorguid` = 11489 AND `source_type` = 0 AND `id` = 2;
-- Tendris Warpwood: calls every Ironbark Protector who is still alive (text of quest 27109)
DELETE FROM `creature_text` WHERE `CreatureID` = 11489;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(11489, 0, 0, 'You do not belong here! Ancients, rise against these intruders!', 14, 0, 100, 0, 0, 0, 11727, 0, 'Tendris Warpwood - Aggro');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 11489 AND `source_type` = 0 AND `id` IN (4, 5);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 11459 AND `source_type` = 0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(11489, 0, 4, 5, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tendris Warpwood - On Aggro - Say Line 0'),
(11489, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 11459, 300, 0, 0, 0, 0, 0, 'Tendris Warpwood - On Aggro - Set Data to ''Ironbark Protector'''),
(11459, 0, 3, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 38, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ironbark Protector - On Data Set 1 1 - Set In Combat With Zone');
-- Prince Tortheldrin: summons a player at the pull and every 10.9 seconds
UPDATE `smart_scripts` SET `event_param1` = 0, `event_param2` = 0, `event_param3` = 10900, `event_param4` = 10900 WHERE `entryorguid` = 11486 AND `source_type` = 0 AND `id` = 4;
-- King Gordok: charges again and again, rhythm of Sunder Armor, Mortal Strike and War Stomp
UPDATE `smart_scripts` SET `event_type` = 0, `event_flags` = 2, `event_param1` = 9400, `event_param2` = 9400, `event_param3` = 18200, `event_param4` = 18200, `target_type` = 2, `comment` = 'King Gordok - In Combat - Cast ''Berserker Charge'' (Normal Dungeon)' WHERE `entryorguid` = 11501 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 19100, `event_param2` = 19100, `event_param3` = 8500, `event_param4` = 8500, `action_param1` = 16856 WHERE `entryorguid` = 11501 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_param1` = 17900, `event_param2` = 17900, `event_param3` = 6100, `event_param4` = 6100 WHERE `entryorguid` = 11501 AND `source_type` = 0 AND `id` = 2;
UPDATE `smart_scripts` SET `event_param1` = 28800, `event_param2` = 28800, `event_param3` = 26700, `event_param4` = 26700 WHERE `entryorguid` = 11501 AND `source_type` = 0 AND `id` = 3;
-- Hydrospawn: rhythm of Massive Geyser and Riptide; the Hydrolings vanish after a wipe
UPDATE `smart_scripts` SET `event_param1` = 5700, `event_param2` = 5700, `event_param3` = 8500, `event_param4` = 8500 WHERE `entryorguid` = 13280 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_param1` = 6900, `event_param2` = 6900, `event_param3` = 6100, `event_param4` = 6100 WHERE `entryorguid` = 13280 AND `source_type` = 0 AND `id` = 2;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 13280 AND `source_type` = 0 AND `id` IN (4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(13280, 0, 4, 0, 7, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 11, 14350, 200, 1, 0, 0, 0, 0, 'Hydrospawn - On Evade - Despawn ''Hydroling''');
-- Lethtendris and Pimgib: rhythm of Immolate, Shadow Bolt Volley, Enlarge, Blast Wave and Flame Buffet
UPDATE `smart_scripts` SET `event_param1` = 3100, `event_param2` = 3100, `event_param3` = 14500, `event_param4` = 14500 WHERE `entryorguid` = 14327 AND `source_type` = 0 AND `id` = 10;
UPDATE `smart_scripts` SET `event_param1` = 18100, `event_param2` = 18100, `event_param3` = 17000, `event_param4` = 17000 WHERE `entryorguid` = 14327 AND `source_type` = 0 AND `id` = 11;
UPDATE `smart_scripts` SET `event_param1` = 17700, `event_param2` = 17700, `event_param3` = 32800, `event_param4` = 32800 WHERE `entryorguid` = 14327 AND `source_type` = 0 AND `id` = 14;
UPDATE `smart_scripts` SET `event_param1` = 9700, `event_param2` = 9700, `event_param3` = 18200, `event_param4` = 18200, `action_param1` = 15744 WHERE `entryorguid` = 14349 AND `source_type` = 0 AND `id` = 10;
UPDATE `smart_scripts` SET `event_param1` = 7200, `event_param2` = 7200, `event_param3` = 6100, `event_param4` = 6100 WHERE `entryorguid` = 14349 AND `source_type` = 0 AND `id` = 11;
-- Zevrim Thornhoof: rhythm of Intense Pain and Sacrifice, Shadow Bolt Volley
UPDATE `smart_scripts` SET `event_param1` = 3700, `event_param2` = 3700, `event_param3` = 8500, `event_param4` = 8500 WHERE `entryorguid` = 11490 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 7100, `event_param2` = 7100, `event_param3` = 17000, `event_param4` = 17000 WHERE `entryorguid` = 11490 AND `source_type` = 0 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 11490 AND `source_type` = 0 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(11490, 0, 2, 0, 0, 0, 100, 2, 8300, 8300, 17000, 17000, 0, 11, 17228, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Zevrim Thornhoof - In Combat - Cast ''Shadow Bolt Volley'' (Normal Dungeon)');
-- Guard Mol'dar: Shield Charge again and again, rhythm of Strike and Shield Bash, Frenzy at half of his health; Guard Fengus and Guard Slip'kik fight the same way (estimate)
UPDATE `smart_scripts` SET `event_type` = 9, `event_flags` = 2, `event_param1` = 8, `event_param2` = 25, `event_param3` = 15800, `event_param4` = 15800, `target_type` = 2, `comment` = 'Guard Mol''dar - Within 8-25 Range - Cast ''Shield Charge'' (Normal Dungeon)' WHERE `entryorguid` = 14326 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 11600, `event_param2` = 11600, `event_param3` = 11800, `event_param4` = 11800 WHERE `entryorguid` = 14326 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_flags` = 2, `event_param1` = 12100, `event_param2` = 12100 WHERE `entryorguid` = 14326 AND `source_type` = 0 AND `id` = 2;
UPDATE `smart_scripts` SET `event_param2` = 50 WHERE `entryorguid` = 14326 AND `source_type` = 0 AND `id` = 4;
UPDATE `smart_scripts` SET `event_type` = 9, `event_flags` = 2, `event_param1` = 8, `event_param2` = 25, `event_param3` = 15800, `event_param4` = 15800, `target_type` = 2, `comment` = 'Guard Fengus - Within 8-25 Range - Cast ''Shield Charge'' (Normal Dungeon)' WHERE `entryorguid` = 14321 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 11600, `event_param2` = 11600, `event_param3` = 11800, `event_param4` = 11800 WHERE `entryorguid` = 14321 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_flags` = 2, `event_param1` = 12100, `event_param2` = 12100 WHERE `entryorguid` = 14321 AND `source_type` = 0 AND `id` = 2;
UPDATE `smart_scripts` SET `event_param2` = 50 WHERE `entryorguid` = 14321 AND `source_type` = 0 AND `id` = 4;
UPDATE `smart_scripts` SET `event_type` = 9, `event_flags` = 2, `event_param1` = 8, `event_param2` = 25, `event_param3` = 15800, `event_param4` = 15800, `target_type` = 2, `comment` = 'Guard Slip''kik - Within 8-25 Range - Cast ''Shield Charge'' (Normal Dungeon)' WHERE `entryorguid` = 14323 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 11600, `event_param2` = 11600, `event_param3` = 11800, `event_param4` = 11800 WHERE `entryorguid` = 14323 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_flags` = 2, `event_param1` = 12100, `event_param2` = 12100 WHERE `entryorguid` = 14323 AND `source_type` = 0 AND `id` = 2;
UPDATE `smart_scripts` SET `event_param2` = 50 WHERE `entryorguid` = 14323 AND `source_type` = 0 AND `id` = 4;
-- Stomper Kreeg: rhythm of Whirlwind, Booze Spit and War Stomp, Drunken Rage at half of his health
UPDATE `smart_scripts` SET `event_param1` = 12200, `event_param2` = 12200, `event_param3` = 13400, `event_param4` = 13400, `action_param1` = 15578 WHERE `entryorguid` = 14322 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 8300, `event_param2` = 8300, `event_param3` = 19400, `event_param4` = 19400 WHERE `entryorguid` = 14322 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_param1` = 10700, `event_param2` = 10700, `event_param3` = 17000, `event_param4` = 17000 WHERE `entryorguid` = 14322 AND `source_type` = 0 AND `id` = 2;
UPDATE `smart_scripts` SET `event_param2` = 50 WHERE `entryorguid` = 14322 AND `source_type` = 0 AND `id` = 5;
-- Illyanna Ravenoak: rhythm of Concussive Shot and Immolation Trap
UPDATE `smart_scripts` SET `event_param1` = 14500, `event_param2` = 14500, `event_param3` = 15800, `event_param4` = 15800 WHERE `entryorguid` = 11488 AND `source_type` = 0 AND `id` = 2;
UPDATE `smart_scripts` SET `event_param1` = 7200, `event_param2` = 7200, `event_param3` = 15800, `event_param4` = 15800 WHERE `entryorguid` = 11488 AND `source_type` = 0 AND `id` = 3;
-- Magister Kalendris: Shadowform at half of his health
UPDATE `smart_scripts` SET `event_param2` = 50 WHERE `entryorguid` = 11487 AND `source_type` = 0 AND `id` = 4;
-- Arcane Aberration: explodes when it dies instead of burning mana (hotfix of 2010, the spell is an estimate)
UPDATE `smart_scripts` SET `action_param1` = 22938, `comment` = 'Arcane Aberration - On Just Died - Cast ''Arcane Explosion'' (No Repeat) (Normal Dungeon)' WHERE `entryorguid` = 11480 AND `source_type` = 0 AND `id` = 1;
