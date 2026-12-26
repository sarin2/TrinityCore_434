-- Quest objectives that nobody could finish
-- Cape of Stranglethorn (4905), Northern Stranglethorn (4906), Badlands (4900), Searing Gorge (4910), Westfall (4903),
-- Blasted Lands (4909), Swamp of Sorrows (4904). creature guids 472850-472999, gameobject guids 472060-472119
SET NAMES utf8mb4;

-- ===== templates, menus, relations =====
-- 26633 Swabbing Duty: the mops on the deck do nothing (spell 81358 has no effect); they now start the original round: controller 43512 (spell 81347, aura 81349 = 120 s with the mop)
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=204422 AND `ScriptName`='';
UPDATE `gameobject` SET `spawntimesecs`=30 WHERE `guid` BETWEEN 200739 AND 200742 AND `id`=204422; -- a mop is gone after one use, 300 s was too long for four mops
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43512,43511,2545) AND `ScriptName`='';
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=12723 AND `OptionID`=0; -- type 0 is never shown
-- 26697 / 26703: Kebok had no answers, the wind riders were no vehicles, crew, boats and Firallon's ship were missing. Vehicle ids are the two free records that fit (one control seat, with and without spells)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (737,43777,43717,43790) AND `ScriptName`='';
UPDATE `creature_template` SET `VehicleId`=982,`spell1`=81886,`spell2`=81887 WHERE `entry`=43777;
UPDATE `creature_template` SET `VehicleId`=998 WHERE `entry`=43855;
UPDATE `creature_template_addon` SET `auras`='48602' WHERE `entry` IN (43777,43855,47467); -- vehicle flight
DELETE FROM `gossip_menu_option` WHERE `MenuID`=737 AND `OptionID` IN (0,1);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`) SELECT 737,IF(`ID`=43820,0,1),0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1 FROM `broadcast_text` WHERE `ID` IN (43820,44118);
-- 81885 (blast of the handbomb): 1st and 2nd effect hit the crew, all of them the boats
DELETE FROM `phase_area` WHERE (`AreaId` IN (35,312,1578) AND `PhaseId` IN (239,427)) OR (`AreaId` IN (312,1578) AND `PhaseId`=169);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES (35,239,'Booty Bay - Brashtide fleet, quest 26697'),(312,239,'Janeiro''s Point - Brashtide fleet, quest 26697'),(1578,239,'Southern Savage Coast - Brashtide fleet, quest 26697'),(35,427,'Booty Bay - ship of Firallon, quest 26703'),(312,427,'Janeiro''s Point - ship of Firallon, quest 26703'),(1578,427,'Southern Savage Coast - ship of Firallon, quest 26703'),(312,169,'Janeiro''s Point - Default phase'),(1578,169,'Southern Savage Coast - Default phase');
-- 26747 / 26330: Gan'zulah's Body had no source; 26332: Skullsplitter Mojo had no source
DELETE FROM `creature_loot_template` WHERE (`Entry`=1061 AND `Item`=58179) OR (`Entry` IN (667,669,670,672,696,780,781,782,783,784) AND `Item`=58201);
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES (1061,58179,0,100,1,1,0,1,1,'Gan''zulah''s Body - quests 26747, 26330'),(667,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332'),(669,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332'),(670,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332'),(672,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332'),(696,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332'),(780,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332'),(781,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332'),(782,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332'),(783,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332'),(784,58201,0,50,1,1,0,1,1,'Skullsplitter Mojo - quest 26332');
-- 26362 / 26775 Be Raptor (and 26773 See Raptor, which gave credit only at the Horde priestess): the Mind Control ritual, the hatchling as vehicle and the three old raptors were missing
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (44017,42840,42870,42881,42882,42883,42884) AND `ScriptName`='';
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11661 AND `OptionID`=0; -- type 0 is never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11661 AND `OptionID`=1; -- type 0 is never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11785 AND `OptionID`=0; -- type 0 is never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11785 AND `OptionID`=1; -- type 0 is never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11664 AND `OptionID`=0; -- type 0 is never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11665 AND `OptionID`=0; -- type 0 is never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11665 AND `OptionID`=1; -- type 0 is never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11666 AND `OptionID`=0; -- type 0 is never shown
UPDATE `creature_template` SET `VehicleId`=928 WHERE `entry`=42870; -- free record of this time with a hidden control seat and gossip allowed
DELETE FROM `phase_area` WHERE `AreaId`=19 AND `PhaseId`=235;
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|768 WHERE `entry`=42884; -- 26362 / 26775: only a watcher at the gate, no fight
-- 27789 Troggish Troubles: the Blam Turrets could not be entered, no waves. Original spells: 87027 (seat), 87030 / 87034 (the two weapons), 87029 / 87031 (troggs), 87073-87076 (credit per wave)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46707,46711,46712) AND `ScriptName`='';
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216,`spell1`=87030,`spell2`=87034 WHERE `entry`=46707;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=46707;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (46707,87027,1,0);
-- 28052 Operation: Stir the Cauldron: the answer of both flight masters was never shown (type 0), the flying machine was no vehicle, no defenders on the Slag Pit
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=5967 AND `OptionID`=1; -- type 0 is never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=5968 AND `OptionID`=1; -- type 0 is never shown
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47467,47470) AND `ScriptName`='';
UPDATE `creature_template` SET `VehicleId`=1268 WHERE `entry`=47467; -- one control seat, spell 88496 was already set
-- the defenders are there while the quest is in progress; afterwards Rendan (47393) waits at the entrance of the Slag Pit, as the quest log says, until quest 28057 is taken. He keeps his place at Iron Summit, 230 yards away
DELETE FROM `phase_area` WHERE `AreaId` IN (246,1443,5615) AND `PhaseId` IN (169,429);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(246,169,'The Cauldron - Default phase'),(246,429,'The Cauldron - Cauldron Defenders, quest 28052'),
(1443,169,'The Slag Pit - Default phase'),(1443,429,'The Slag Pit - Cauldron Defenders, quest 28052'),
(5615,169,'Rim of the Cauldron - Default phase'),(5615,429,'Rim of the Cauldron - Cauldron Defenders, quest 28052');
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area` IN (246,1443,5615) AND `quest_start`=28052;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(49416,246,28052,28057,0,0,2,3,66,1),(49416,1443,28052,28057,0,0,2,3,66,1),(49416,5615,28052,28057,0,0,2,3,66,1);
-- 27984 Lunthistle's Tale: the answers were bound to the retired quest 3377
-- 26320 A Vision of the Past: the incense burner (58147, spell 79586) needs focus 1673 = object 204039 'Entrance of the Deadmines', it stood nowhere; the vision was empty
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42693,42699,42697) AND `ScriptName`='';
UPDATE `creature_template` SET `VehicleId`=916 WHERE `entry`=42693;
-- 26322 Rise of the Brotherhood: accepting did nothing. Stand-in for the personal scene: Hope Saldean (42575) and Horatio (42308), who already stand here, play it once for everybody who has the quest
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42575) AND `ScriptName`='';
-- 25715 A Closer Look: no area trigger was linked. 26160 / 26170 and 25686 / 25700: the rituals of Kasim and Lynnore were missing
DELETE FROM `areatrigger_involvedrelation` WHERE `id` IN (5981,6327);
INSERT INTO `areatrigger_involvedrelation` (`id`,`quest`) VALUES (5981,25715),(6327,27704); -- 25715 Shattershore wrecks; 27704 Hall of Masks (Temple of Atal'Hakkar)
DELETE FROM `gossip_menu_option` WHERE `MenuID`=820 AND `OptionID` IN (0,1);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`) SELECT 820,IF(`ID`=41149,0,1),0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1 FROM `broadcast_text` WHERE `ID` IN (41149,41390);
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11613 AND `OptionID`=0; -- type 0 is never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11613 AND `OptionID`=1; -- type 0 is never shown
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42298,7506) AND `ScriptName`='';
-- 26161 / 25687: the third cache (204, one part of Loramus) was not in the world
-- 25707 The Future of the Rockpool: the crate could not be dragged. Stand-in: the crate (41403) follows the player, at the place in the sea the original credit spell 77563 is cast
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (41402,41403,41359) AND `ScriptName`='';
UPDATE `creature_template` SET `speed_run`=2.5,`flags_extra`=`flags_extra`|0x20000000 WHERE `entry`=41403; -- keeps up with a mounted player; straight ways, because the path finder leads a crate in deep water back to the shore
-- 27795, 27843, 27845, 27849, 27851, 27855, 27856, 27857: the battle around Stonard and the Marshtide camp had no fighters, no fallen soldiers and no supplies
UPDATE `creature_template_addon` SET `StandState`=7 WHERE `entry` IN (46881,46882); -- fallen soldiers
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46881,46882) AND `ScriptName`='';
DELETE FROM `phase_area` WHERE `AreaId`=75 AND `PhaseId` IN (169,429);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES (75,169,'Stonard - Default phase'),(75,429,'Stonard - Marshtide attack, quest 27857');
-- 27600 In With a Bang: no answer, no goods. Stand-in: the shot is a teleport onto the wreck
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=12099 AND `OptionID`=0; -- type 0 is never shown
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46245) AND `ScriptName`='';
-- 26647 Ol' Blasty: the cannons could not be entered and had no spells. Original spells: 81513 (load), 81514 (aim), 81541 (fire), credit 81524
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216,`spell1`=81513,`spell2`=81514,`spell3`=81541 WHERE `entry`=43562;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=43562;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (43562,46598,1,0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43560) AND `ScriptName`='';
-- 26649 Drive-By Piracy: the oarsman had no answers, the attack boat was no vehicle. Boat 43588 (free vehicle record 974 of this time: oarsman and cannon seat), oarsman 43587, cannon 43595; 81506 (fire), 81570 (back to the shore). The way of the boat is an estimate
UPDATE `creature_template` SET `VehicleId`=974 WHERE `entry`=43588;
UPDATE `creature_template` SET `VehicleId`=972,`spell1`=81513,`spell2`=81514,`spell3`=81506,`spell4`=81570 WHERE `entry`=43595;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=43588;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (43588,46598,1,0); -- seats the oarsman and the cannon
DELETE FROM `vehicle_template_accessory` WHERE `entry`=43588;
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`) VALUES (43588,43587,0,1,'Bloodsail Attack Boat - Bloodsail Oarsman (quest 26649)',8,0),(43588,43595,1,1,'Bloodsail Attack Boat - Portable Ol'' Blasty (quest 26649)',8,0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43588,43595) AND `ScriptName`='';
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (11748,11755);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`) SELECT IF(`ID`=43706,11755,11748),IF(`ID`=43681,1,0),0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1 FROM `broadcast_text` WHERE `ID` IN (43680,43681,43706);
-- 26664 Making Mutiny: the corsairs could not be accused, and a player who is friendly to the Bloodsail (reward of 26624) cannot attack them
-- 25688 / 26162 The Altar of Storms: the body lay on the altar and nothing happened. Original spells: 77092, 77115, 77116, 77118, 77120 (summon the obstructors, places are in spell_target_position), 77250 (credit). Times are an estimate
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (41193) AND `ScriptName`='';
-- 24913 Remember the Light: nothing happened after the quest was accepted. Original spells: 87534 (Avuun), 87538 (Magtoor), 87536 (Velen); while the scene plays the player does not see the other Avuun
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (17127,47001) AND `ScriptName`='';
DELETE FROM `spell_area` WHERE `spell`=49417 AND `area`=657;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49417,657,0,24913,0,0,2,3,0,1); -- dying Magtoor (1776) is there until the quest is accepted
-- 27959 / 27983 Lunk's Adventure: the travelling Lunk (47280, 47332), who offers these quests after a kill, never came, and nobody rode the tired spiders. When he comes (2 minutes) is an estimate; vehicle record 584 of the spider has no seat, Lunk stands on it
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47280,47332) AND `ScriptName`='';

-- ===== spawns =====
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 472850 AND 472999;
DELETE FROM `creature` WHERE `guid` BETWEEN 472850 AND 472999;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(472850,43790,0,5287,1578,1,239,-14115.0,622.0,0.1,3.422,30,0,0),
(472851,43717,0,5287,1578,1,239,-14118.07,621.11,0.6,3.422,30,0,0),
(472852,43717,0,5287,1578,1,239,-14116.63,620.8,0.6,3.422,30,0,0),
(472853,43717,0,5287,1578,1,239,-14117.02,622.15,0.6,3.422,30,0,0),
(472854,43717,0,5287,1578,1,239,-14114.23,621.49,0.6,3.422,30,0,0),
(472855,43717,0,5287,1578,1,239,-14114.62,622.84,0.6,3.422,30,0,0),
(472856,43717,0,5287,1578,1,239,-14112.69,622.67,0.6,3.422,30,0,0),
(472857,43790,0,5287,1578,1,239,-14085.0,655.0,0.1,3.512,30,0,0),
(472858,43717,0,5287,1578,1,239,-14087.98,653.84,0.6,3.512,30,0,0),
(472859,43717,0,5287,1578,1,239,-14086.52,653.66,0.6,3.512,30,0,0),
(472860,43717,0,5287,1578,1,239,-14087.02,654.97,0.6,3.512,30,0,0),
(472861,43717,0,5287,1578,1,239,-14084.19,654.56,0.6,3.512,30,0,0),
(472862,43717,0,5287,1578,1,239,-14084.69,655.87,0.6,3.512,30,0,0),
(472863,43717,0,5287,1578,1,239,-14082.76,655.87,0.6,3.512,30,0,0),
(472864,43790,0,5287,1578,1,239,-14115.0,690.0,0.1,3.685,30,0,0),
(472865,43717,0,5287,1578,1,239,-14117.74,688.34,0.6,3.685,30,0,0),
(472866,43717,0,5287,1578,1,239,-14116.26,688.42,0.6,3.685,30,0,0),
(472867,43717,0,5287,1578,1,239,-14116.99,689.62,0.6,3.685,30,0,0),
(472868,43717,0,5287,1578,1,239,-14114.12,689.71,0.6,3.685,30,0,0),
(472869,43717,0,5287,1578,1,239,-14114.85,690.91,0.6,3.685,30,0,0),
(472870,43717,0,5287,1578,1,239,-14112.95,691.24,0.6,3.685,30,0,0),
(472871,43790,0,5287,1578,1,239,-14075.0,715.0,0.1,3.688,30,0,0),
(472872,43717,0,5287,1578,1,239,-14077.73,713.34,0.6,3.688,30,0,0),
(472873,43717,0,5287,1578,1,239,-14076.26,713.41,0.6,3.688,30,0,0),
(472874,43717,0,5287,1578,1,239,-14076.99,714.61,0.6,3.688,30,0,0),
(472875,43717,0,5287,1578,1,239,-14074.12,714.71,0.6,3.688,30,0,0),
(472876,43717,0,5287,1578,1,239,-14074.85,715.91,0.6,3.688,30,0,0),
(472877,43717,0,5287,1578,1,239,-14072.95,716.25,0.6,3.688,30,0,0),
(472878,43790,0,5287,1578,1,239,-14110.0,755.0,0.1,3.867,30,0,0),
(472879,43717,0,5287,1578,1,239,-14112.39,752.88,0.6,3.867,30,0,0),
(472880,43717,0,5287,1578,1,239,-14110.96,753.22,0.6,3.867,30,0,0),
(472881,43717,0,5287,1578,1,239,-14111.89,754.26,0.6,3.867,30,0,0),
(472882,43717,0,5287,1578,1,239,-14109.09,754.87,0.6,3.867,30,0,0),
(472883,43717,0,5287,1578,1,239,-14110.02,755.92,0.6,3.867,30,0,0),
(472884,43717,0,5287,1578,1,239,-14108.2,756.59,0.6,3.867,30,0,0),
(472885,43790,0,5287,1578,1,239,-14060.0,770.0,0.1,3.803,30,0,0),
(472886,43717,0,5287,1578,1,239,-14062.53,768.04,0.6,3.803,30,0,0),
(472887,43717,0,5287,1578,1,239,-14061.07,768.28,0.6,3.803,30,0,0),
(472888,43717,0,5287,1578,1,239,-14061.93,769.39,0.6,3.803,30,0,0),
(472889,43717,0,5287,1578,1,239,-14059.1,769.82,0.6,3.803,30,0,0),
(472890,43717,0,5287,1578,1,239,-14059.96,770.92,0.6,3.803,30,0,0),
(472891,43717,0,5287,1578,1,239,-14058.11,771.47,0.6,3.803,30,0,0),
(472892,2546,0,5287,35,1,427,-14277.0,706.0,12.0,4.7,60,0,0),
(472893,42840,0,33,19,1,169,-12155.0,-1920.5,153.65,3.765,60,0,0),
(472894,42881,0,33,19,1,235,-12282.0,-1909.0,130.3,1.0,120,0,0),
(472895,42882,0,33,19,1,235,-12237.0,-1820.0,129.4,1.0,120,0,0),
(472896,42883,0,33,19,1,235,-12043.0,-1652.0,40.65,1.0,120,0,0),
(472897,42884,0,33,19,1,235,-11916.0,-1264.0,77.3,1.9,60,0,0),
(472898,47470,0,51,246,1,429,-6906.0,-1285.0,216.6,0,60,0,0),
(472899,47470,0,51,246,1,429,-6906.0,-1277.0,215.7,1.3,60,0,0),
(472900,47470,0,51,246,1,429,-6906.0,-1269.0,214.35,2.6,60,0,0),
(472901,47470,0,51,246,1,429,-6906.0,-1261.0,214.05,3.9,60,0,0),
(472902,47470,0,51,246,1,429,-6906.0,-1253.0,214.55,5.2,60,0,0),
(472903,47470,0,51,246,1,429,-6906.0,-1245.0,214.5,0.22,60,0,0),
(472904,47470,0,51,246,1,429,-6898.0,-1277.0,215.65,1.52,60,0,0),
(472905,47470,0,51,246,1,429,-6898.0,-1261.0,215.85,2.82,60,0,0),
(472906,47470,0,51,246,1,429,-6898.0,-1245.0,215.7,4.12,60,0,0),
(472907,47470,0,51,246,1,429,-6898.0,-1229.0,215.05,5.42,60,0,0),
(472908,47470,0,51,246,1,429,-6890.0,-1253.0,217.25,0.44,60,0,0),
(472909,47470,0,51,246,1,429,-6890.0,-1237.0,216.15,1.74,60,0,0),
(472910,47470,0,51,246,1,429,-6882.0,-1245.0,217.2,3.04,60,0,0),
(472911,47470,0,51,246,1,429,-6882.0,-1237.0,216.5,4.34,60,0,0),
(472912,41359,0,4,5096,1,169,-12693.0,-3786.0,0,0,60,0,0),
(472913,46765,0,8,8,1,169,-10366.0,-3586.0,23.1,0,120,5,1),
(472914,46765,0,8,8,1,169,-10366.0,-3503.0,21.6,0.7,120,5,1),
(472915,46765,0,8,8,1,169,-10366.0,-3461.0,22.3,1.4,120,5,1),
(472916,46765,0,8,8,1,169,-10324.0,-3503.0,22.9,2.1,120,5,1),
(472917,46765,0,8,8,1,169,-10324.0,-3461.0,23.7,2.8,120,5,1),
(472918,46765,0,8,8,1,169,-10324.0,-3419.0,19.8,3.5,120,5,1),
(472919,46765,0,8,8,1,169,-10283.0,-3503.0,22.6,4.2,120,5,1),
(472920,46765,0,8,8,1,169,-10241.0,-3461.0,23.3,4.9,120,5,1),
(472921,46770,0,8,8,1,169,-10362.0,-3506.0,23.0,0,90,4,1),
(472922,46770,0,8,8,1,169,-10349.0,-3493.0,22.2,1.4,90,4,1),
(472923,46770,0,8,8,1,169,-10335.0,-3466.0,23.6,2.8,90,4,1),
(472924,46770,0,8,8,1,169,-10362.0,-3480.0,22.8,4.2,90,4,1),
(472925,46775,0,8,8,1,169,-10284.0,-3650.0,20.6,0,90,4,1),
(472926,46775,0,8,8,1,169,-10257.0,-3650.0,22.4,1.4,90,4,1),
(472927,46775,0,8,8,1,169,-10243.0,-3636.0,22.9,2.8,90,4,1),
(472928,46775,0,8,8,1,169,-10230.0,-3636.0,23.8,4.2,90,4,1),
(472929,46881,0,8,8,1,169,-10266.0,-3641.0,23.4,0,60,0,0),
(472930,46881,0,8,8,1,169,-10250.0,-3625.0,22.6,0.8,60,0,0),
(472931,46881,0,8,8,1,169,-10234.0,-3625.0,24.0,1.6,60,0,0),
(472932,46881,0,8,8,1,169,-10234.0,-3609.0,24.7,2.4,60,0,0),
(472933,46881,0,8,8,1,169,-10234.0,-3593.0,24.9,3.2,60,0,0),
(472934,46881,0,8,8,1,169,-10218.0,-3609.0,24.7,4.0,60,0,0),
(472935,46881,0,8,8,1,169,-10218.0,-3593.0,24.7,4.8,60,0,0),
(472936,46881,0,8,8,1,169,-10202.0,-3609.0,21.1,5.6,60,0,0),
(472937,46882,0,8,8,1,169,-10345.0,-3580.0,19.8,0,60,0,0),
(472938,46882,0,8,8,1,169,-10345.0,-3540.0,20.75,0.8,60,0,0),
(472939,46882,0,8,8,1,169,-10325.0,-3540.0,22.55,1.6,60,0,0),
(472940,46882,0,8,8,1,169,-10305.0,-3620.0,22.7,2.4,60,0,0),
(472941,46882,0,8,8,1,169,-10285.0,-3620.0,22.6,3.2,60,0,0),
(472942,46882,0,8,8,1,169,-10265.0,-3580.0,21.95,4.0,60,0,0),
(472943,46882,0,8,8,1,169,-10245.0,-3580.0,24.4,4.8,60,0,0),
(472944,46882,0,8,8,1,169,-10245.0,-3655.0,24.6,5.6,60,0,0),
(472945,46870,0,8,75,1,169,-10496.0,-3321.0,20.3,0,60,3,1),
(472946,46869,0,8,75,1,429,-10491.0,-3327.0,20.3,3.0,45,3,1),
(472947,46870,0,8,75,1,169,-10496.0,-3275.0,22.0,0.7,60,3,1),
(472948,46869,0,8,75,1,429,-10491.0,-3281.0,21.15,3.7,45,3,1),
(472949,46870,0,8,75,1,169,-10473.0,-3298.0,20.2,1.4,60,3,1),
(472950,46869,0,8,75,1,429,-10468.0,-3304.0,20.2,4.4,45,3,1),
(472951,46870,0,8,75,1,169,-10473.0,-3275.0,21.4,2.1,60,3,1),
(472952,46869,0,8,75,1,429,-10468.0,-3281.0,21.4,5.1,45,3,1),
(472953,46870,0,8,75,1,169,-10473.0,-3252.0,21.6,2.8,60,3,1),
(472954,46869,0,8,75,1,429,-10468.0,-3258.0,21.2,5.8,45,3,1),
(472955,46870,0,8,75,1,169,-10450.0,-3298.0,20.2,3.5,60,3,1),
(472956,46869,0,8,75,1,429,-10445.0,-3304.0,20.2,6.5,45,3,1),
(472957,46870,0,8,75,1,169,-10450.0,-3275.0,21.1,4.2,60,3,1),
(472958,46869,0,8,75,1,429,-10445.0,-3281.0,20.2,7.2,45,3,1),
(472959,46870,0,8,75,1,169,-10450.0,-3252.0,20.2,4.9,60,3,1),
(472960,46869,0,8,75,1,429,-10445.0,-3258.0,20.2,7.9,45,3,1),
(472961,46870,0,8,75,1,169,-10427.0,-3252.0,20.2,5.6,60,3,1),
(472962,47393,0,51,246,1,169,-6881.0,-1232.0,216.6,3.6,300,0,0);
INSERT INTO `creature_addon` (`guid`,`SheathState`,`StandState`,`auras`) VALUES
(472892,1,0,''),
(472897,1,0,''),
(472962,1,0,'49414');
DELETE FROM `gameobject` WHERE `guid` BETWEEN 472060 AND 472119;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472060,204418,0,5287,1578,1,427,-14277.0,672.0,0,1.5708,0.707108,0.707105,300,255,1),
(472061,204039,36,1581,1581,3,169,-16.4,-383.1,61.7,1.57,0.706825,0.707388,300,255,1),
(472062,203204,0,4,2517,1,169,-11241.0,-2905.0,21.93,2.2,0.891207,0.453596,300,255,1),
(472063,206391,0,8,75,1,169,-10500.0,-3316.0,20.3,0,0,1.0,60,255,1),
(472064,206391,0,8,75,1,169,-10500.0,-3270.0,22.0,0.7,0.342898,0.939373,60,255,1),
(472065,206391,0,8,75,1,169,-10477.0,-3293.0,20.2,1.4,0.644218,0.764842,60,255,1),
(472066,206391,0,8,75,1,169,-10478.0,-3280.0,20.2,2.1,0.867423,0.497571,60,255,1),
(472067,206391,0,8,75,1,169,-10477.0,-3247.0,20.6,2.8,0.98545,0.169967,60,255,1),
(472068,206391,0,8,75,1,169,-10454.0,-3293.0,20.2,3.5,0.983986,-0.178246,60,255,1),
(472069,206391,0,8,75,1,169,-10454.0,-3270.0,20.8,4.2,0.863209,-0.504846,60,255,1),
(472070,206391,0,8,75,1,169,-10454.0,-3247.0,20.2,4.9,0.637765,-0.770231,60,255,1),
(472071,206391,0,8,75,1,169,-10431.0,-3247.0,20.2,5.6,0.334988,-0.942222,60,255,1),
(472072,205826,0,8,5718,1,169,-9954.0,-4538.0,12.1,1.0,0.479426,0.877583,30,255,1),
(472073,205827,0,8,5718,1,169,-9996.0,-4562.0,17.95,1.0,0.479426,0.877583,30,255,1),
(472074,205828,0,8,5718,1,169,-9984.0,-4558.0,16.4,1.0,0.479426,0.877583,30,255,1);

-- ===== ways =====
DELETE FROM `waypoints` WHERE `entry` BETWEEN 236200 AND 236299;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`velocity`,`delay`,`smoothTransition`,`point_comment`) VALUES
(236200,1,-14848.0,240.0,0.2,20.0,0,0,'Drive-By Piracy (26649): from the shore to the oil rigs, estimated'),
(236200,2,-14840.0,160.0,0.2,20.0,0,0,'Drive-By Piracy (26649): from the shore to the oil rigs, estimated'),
(236200,3,-14790.0,100.0,0.2,20.0,0,0,'Drive-By Piracy (26649): from the shore to the oil rigs, estimated'),
(236200,4,-14700.0,50.0,0.2,20.0,0,0,'Drive-By Piracy (26649): from the shore to the oil rigs, estimated'),
(236200,5,-14600.0,20.0,0.2,20.0,0,0,'Drive-By Piracy (26649): from the shore to the oil rigs, estimated'),
(236200,6,-14500.0,-20.0,0.2,20.0,0,0,'Drive-By Piracy (26649): from the shore to the oil rigs, estimated'),
(236200,7,-14430.0,-60.0,0.2,20.0,0,0,'Drive-By Piracy (26649): from the shore to the oil rigs, estimated'),
(236201,1,-14418.0,-100.0,0.2,20.0,22000,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,2,-14370.0,-160.0,0.2,20.0,0,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,3,-14335.0,-245.0,0.2,20.0,22000,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,4,-14270.0,-300.0,0.2,20.0,0,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,5,-14200.0,-305.0,0.2,20.0,22000,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,6,-14080.0,-330.0,0.2,20.0,0,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,7,-13980.0,-345.0,0.2,20.0,22000,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,8,-14000.0,-430.0,0.2,20.0,0,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,9,-14110.0,-440.0,0.2,20.0,15000,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,10,-14220.0,-370.0,0.2,20.0,0,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,11,-14300.0,-290.0,0.2,20.0,0,0,'Drive-By Piracy (26649): round the oil rigs, estimated'),
(236201,12,-14380.0,-180.0,0.2,20.0,0,0,'Drive-By Piracy (26649): round the oil rigs, estimated');

-- ===== texts: words come from broadcast_text (koKR included) =====
DELETE FROM `creature_text` WHERE `CreatureID`=234 AND `GroupID` IN (10,11,12);
DELETE FROM `creature_text` WHERE `CreatureID`=7506 AND `GroupID` IN (0,1,2,3);
DELETE FROM `creature_text` WHERE `CreatureID`=42298 AND `GroupID` IN (0,1,2,3);
DELETE FROM `creature_text` WHERE `CreatureID`=42308 AND `GroupID` IN (10,11);
DELETE FROM `creature_text` WHERE `CreatureID`=42575 AND `GroupID` IN (10,11,12,13,14,15,16,17);
DELETE FROM `creature_text` WHERE `CreatureID`=42697 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID`=42699 AND `GroupID` IN (0,1);
DELETE FROM `creature_text` WHERE `CreatureID`=43512 AND `GroupID` IN (0,1,2,3);
DELETE FROM `creature_text` WHERE `CreatureID`=43587 AND `GroupID` IN (0,1,2,3);
DELETE FROM `creature_text` WHERE `CreatureID`=43636 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID`=46986 AND `GroupID` IN (0,1,2,3,4,5);
DELETE FROM `creature_text` WHERE `CreatureID`=47001 AND `GroupID` IN (0,1,2,3);
DELETE FROM `creature_text` WHERE `CreatureID`=47004 AND `GroupID` IN (0,1);
DELETE FROM `creature_text` WHERE `CreatureID`=47280 AND `GroupID` IN (0,1);
DELETE FROM `creature_text` WHERE `CreatureID`=47332 AND `GroupID` IN (0,1);
DELETE FROM `creature_text` WHERE `CreatureID`=47333 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 43512,0,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,`ID`,0,'Swabbing Duty Controller - start' FROM `broadcast_text` WHERE `ID`=43610
UNION ALL SELECT 43512,1,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,`ID`,0,'Swabbing Duty Controller - stain is old' FROM `broadcast_text` WHERE `ID`=43604
UNION ALL SELECT 43512,2,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,`ID`,0,'Swabbing Duty Controller - failed' FROM `broadcast_text` WHERE `ID`=43608
UNION ALL SELECT 43512,3,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,`ID`,0,'Swabbing Duty Controller - new stain' FROM `broadcast_text` WHERE `ID`=43605
UNION ALL SELECT 42699,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,`ID`,0,'Alliance Warrior - vision, quest 26320' FROM `broadcast_text` WHERE `ID`=42593
UNION ALL SELECT 42699,1,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,`ID`,0,'Alliance Warrior - vision, quest 26320' FROM `broadcast_text` WHERE `ID`=42603
UNION ALL SELECT 42697,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,`ID`,0,'Edwin VanCleef - vision, quest 26320' FROM `broadcast_text` WHERE `ID`=42595
UNION ALL SELECT 42575,10,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Hope Saldean - quest 26322' FROM `broadcast_text` WHERE `ID`=42656
UNION ALL SELECT 42575,11,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Hope Saldean - quest 26322' FROM `broadcast_text` WHERE `ID`=42658
UNION ALL SELECT 42575,12,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Hope Saldean - quest 26322' FROM `broadcast_text` WHERE `ID`=42659
UNION ALL SELECT 42575,13,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Hope Saldean - quest 26322' FROM `broadcast_text` WHERE `ID`=42676
UNION ALL SELECT 42575,14,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Hope Saldean - quest 26322' FROM `broadcast_text` WHERE `ID`=42677
UNION ALL SELECT 42575,15,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,`ID`,0,'Hope Saldean - quest 26322' FROM `broadcast_text` WHERE `ID`=42660
UNION ALL SELECT 42575,16,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,`ID`,0,'Hope Saldean - quest 26322' FROM `broadcast_text` WHERE `ID`=42672
UNION ALL SELECT 42575,17,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Hope Saldean - quest 26322' FROM `broadcast_text` WHERE `ID`=42673
UNION ALL SELECT 234,10,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Marshal Gryan Stoutmantle - quest 26322' FROM `broadcast_text` WHERE `ID`=42655
UNION ALL SELECT 234,11,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Marshal Gryan Stoutmantle - quest 26322' FROM `broadcast_text` WHERE `ID`=42657
UNION ALL SELECT 234,12,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Marshal Gryan Stoutmantle - quest 26322' FROM `broadcast_text` WHERE `ID`=42681
UNION ALL SELECT 42308,10,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lieutenant Horatio Laine - quest 26322' FROM `broadcast_text` WHERE `ID`=42674
UNION ALL SELECT 42308,11,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lieutenant Horatio Laine - quest 26322' FROM `broadcast_text` WHERE `ID`=42675
UNION ALL SELECT 42298,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Kasim Sharim - rituals' FROM `broadcast_text` WHERE `ID`=42214
UNION ALL SELECT 42298,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Kasim Sharim - rituals' FROM `broadcast_text` WHERE `ID`=42215
UNION ALL SELECT 42298,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Kasim Sharim - rituals' FROM `broadcast_text` WHERE `ID`=42217
UNION ALL SELECT 42298,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Kasim Sharim - rituals' FROM `broadcast_text` WHERE `ID`=42218
UNION ALL SELECT 7506,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodmage Lynnore - rituals' FROM `broadcast_text` WHERE `ID`=41381
UNION ALL SELECT 7506,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodmage Lynnore - rituals' FROM `broadcast_text` WHERE `ID`=41380
UNION ALL SELECT 7506,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodmage Lynnore - rituals' FROM `broadcast_text` WHERE `ID`=41391
UNION ALL SELECT 7506,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodmage Lynnore - rituals' FROM `broadcast_text` WHERE `ID`=41392
UNION ALL SELECT 43587,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Oarsman - start' FROM `broadcast_text` WHERE `ID`=43664
UNION ALL SELECT 43587,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Oarsman - first rig' FROM `broadcast_text` WHERE `ID`=43665
UNION ALL SELECT 43587,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Oarsman - next rig' FROM `broadcast_text` WHERE `ID`=43672
UNION ALL SELECT 43587,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Oarsman - back to the shore' FROM `broadcast_text` WHERE `ID`=43677
UNION ALL SELECT 43636,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Corsair - accused' FROM `broadcast_text` WHERE `ID`=43707
UNION ALL SELECT 43636,0,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Corsair - accused' FROM `broadcast_text` WHERE `ID`=43708
UNION ALL SELECT 43636,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Corsair - accused' FROM `broadcast_text` WHERE `ID`=43709
UNION ALL SELECT 43636,0,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Corsair - accused' FROM `broadcast_text` WHERE `ID`=43710
UNION ALL SELECT 43636,0,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Corsair - accused' FROM `broadcast_text` WHERE `ID`=43711
UNION ALL SELECT 43636,0,5,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Corsair - accused' FROM `broadcast_text` WHERE `ID`=43712
UNION ALL SELECT 43636,0,6,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Corsair - accused' FROM `broadcast_text` WHERE `ID`=43713
UNION ALL SELECT 43636,0,7,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Bloodsail Corsair - accused' FROM `broadcast_text` WHERE `ID`=43714
UNION ALL SELECT 47001,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 0' FROM `broadcast_text` WHERE `ID`=46964
UNION ALL SELECT 47004,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 1' FROM `broadcast_text` WHERE `ID`=46965
UNION ALL SELECT 47001,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 2' FROM `broadcast_text` WHERE `ID`=47047
UNION ALL SELECT 47001,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 4' FROM `broadcast_text` WHERE `ID`=47048
UNION ALL SELECT 46986,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 5' FROM `broadcast_text` WHERE `ID`=47042
UNION ALL SELECT 46986,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 6' FROM `broadcast_text` WHERE `ID`=47043
UNION ALL SELECT 46986,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 7' FROM `broadcast_text` WHERE `ID`=47041
UNION ALL SELECT 46986,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 8' FROM `broadcast_text` WHERE `ID`=47044
UNION ALL SELECT 47004,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 9' FROM `broadcast_text` WHERE `ID`=47051
UNION ALL SELECT 46986,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 10' FROM `broadcast_text` WHERE `ID`=47045
UNION ALL SELECT 46986,5,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 11' FROM `broadcast_text` WHERE `ID`=47046
UNION ALL SELECT 47001,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Remember the Light - 12' FROM `broadcast_text` WHERE `ID`=47049
UNION ALL SELECT 47280,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - after a kill' FROM `broadcast_text` WHERE `ID`=47699
UNION ALL SELECT 47280,0,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - after a kill' FROM `broadcast_text` WHERE `ID`=47700
UNION ALL SELECT 47280,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - after a kill' FROM `broadcast_text` WHERE `ID`=47703
UNION ALL SELECT 47332,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - after a kill' FROM `broadcast_text` WHERE `ID`=47701
UNION ALL SELECT 47332,0,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - after a kill' FROM `broadcast_text` WHERE `ID`=47702
UNION ALL SELECT 47280,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - quest accepted' FROM `broadcast_text` WHERE `ID`=51068
UNION ALL SELECT 47332,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - quest accepted' FROM `broadcast_text` WHERE `ID`=51068
UNION ALL SELECT 47333,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - sits on a dwarf' FROM `broadcast_text` WHERE `ID`=47529
UNION ALL SELECT 47333,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - dwarf asleep' FROM `broadcast_text` WHERE `ID`=47526
UNION ALL SELECT 47333,1,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - dwarf asleep' FROM `broadcast_text` WHERE `ID`=47525
UNION ALL SELECT 47333,1,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - dwarf asleep' FROM `broadcast_text` WHERE `ID`=47527
UNION ALL SELECT 47333,1,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,`ID`,0,'Lunk - dwarf asleep' FROM `broadcast_text` WHERE `ID`=47528;

-- ===== SmartAI =====
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` BETWEEN -472999 AND -472850;
DELETE FROM `smart_scripts` WHERE `entryorguid`=204422 AND `source_type`=1 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43512 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4351200 AND `source_type`=9 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4351201 AND `source_type`=9 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4351202 AND `source_type`=9 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4351203 AND `source_type`=9 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4351204 AND `source_type`=9 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4351205 AND `source_type`=9 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4351206 AND `source_type`=9 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4351207 AND `source_type`=9 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43511 AND `source_type`=0 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=2545 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=737 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43777 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43717 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43790 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=-472892 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42812 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=44017 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42840 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42870 AND `source_type`=0 AND `id` IN (0,1,2,5,3,6,4,7);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42881 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42882 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42883 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=-472897 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46707 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4670700 AND `source_type`=9 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4670701 AND `source_type`=9 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46711 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46712 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=2941 AND `source_type`=0 AND `id` IN (3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=3305 AND `source_type`=0 AND `id` IN (3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47467 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47470 AND `source_type`=0 AND `id` IN (1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8436 AND `source_type`=0 AND `id` IN (2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42693 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4269300 AND `source_type`=9 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid`=234 AND `source_type`=0 AND `id` IN (5);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42575 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4257500 AND `source_type`=9 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42298 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4229800 AND `source_type`=9 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4229801 AND `source_type`=9 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7506 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=750600 AND `source_type`=9 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=750601 AND `source_type`=9 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41402 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41403 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=-472912 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46881 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46882 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46245 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43560 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43605 AND `source_type`=0 AND `id` IN (2,3,4,5,6,7,8,9,10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43588 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5,6,7,8);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4358800 AND `source_type`=9 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43595 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43636 AND `source_type`=0 AND `id` IN (2,3,4,5,6);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41193 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41191 AND `source_type`=0 AND `id` IN (1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=17127 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47001 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4700100 AND `source_type`=9 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5856 AND `source_type`=0 AND `id` IN (10,11,12,13,14,15,16,17,18,19,20,21);
DELETE FROM `smart_scripts` WHERE `entryorguid`=585690 AND `source_type`=9 AND `id` IN (0,1,2,3,4,5,6);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47280 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5840 AND `source_type`=0 AND `id` IN (10,11,12,13,14,15,16,17,18,19,20,21);
DELETE FROM `smart_scripts` WHERE `entryorguid`=584090 AND `source_type`=9 AND `id` IN (0,1,2,3,4,5,6);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47332 AND `source_type`=0 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(234,0,5,0,19,0,100,0,26322,0,0,0,0,45,1,1,0,0,0,0,19,42575,60,0,0,0,0,0,'Marshal Gryan Stoutmantle - quest 26322 accepted - Hope Saldean starts the scene'),
(737,0,0,1,62,0,100,0,737,0,0,0,0,134,81883,2,0,0,0,0,7,0,0,0,0,0,0,0,'Kebok - option 0 - summons the Bold Wind Rider for the player (81883)'),
(737,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kebok - option 0 - close gossip'),
(737,0,2,3,62,0,100,0,737,1,0,0,0,134,82051,2,0,0,0,0,7,0,0,0,0,0,0,0,'Kebok - option 1 - summons the Brave Wind Rider for the player (82051)'),
(737,0,3,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kebok - option 1 - close gossip'),
(2545,0,0,1,62,0,100,0,12723,0,0,0,0,134,96202,2,0,0,0,0,7,0,0,0,0,0,0,0,'"Pretty Boy" Duncan - paid 1 gold - he swabs, credit 43511 (96202)'),
(2545,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'"Pretty Boy" Duncan - paid - close gossip'),
(2941,0,3,4,62,0,100,0,5967,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lanie Reed - flight into the Cauldron - close gossip'),
(2941,0,4,0,61,0,100,0,0,0,0,0,0,134,88498,2,0,0,0,0,7,0,0,0,0,0,0,0,'Lanie Reed - flight into the Cauldron - summons the flying machine for the player (88498, quest 28052)'),
(3305,0,3,4,62,0,100,0,5968,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grisha - flight into the Cauldron - close gossip'),
(3305,0,4,0,61,0,100,0,0,0,0,0,0,134,88498,2,0,0,0,0,7,0,0,0,0,0,0,0,'Grisha - flight into the Cauldron - summons the flying machine for the player (88498, quest 28052)'),
(5840,0,10,0,6,0,100,0,0,0,0,0,0,12,47332,3,120000,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - killed - Lunk comes with quest 27983'),
(5840,0,11,17,32,0,100,0,1,9999999,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dark Iron Steamsmith - hit by a player with quest 27983 - remember the player'),
(5840,0,12,13,2,1,100,1,0,25,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - 25% health or less - too tired to fight (quest 27983)'),
(5840,0,13,14,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - weakened - passive'),
(5840,0,14,15,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - weakened - fight is over'),
(5840,0,15,16,61,0,100,0,0,0,0,0,0,12,47333,3,20000,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - weakened - Lunk jumps on it'),
(5840,0,16,0,61,0,100,0,0,0,0,0,0,80,584090,2,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - weakened - Lunk''s turn'),
(5840,0,17,18,61,0,100,0,0,0,0,0,0,42,0,20,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - hit by a player with quest 27983 - a hard blow does not kill it, it is only weakened'),
(5840,0,18,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - hit by a player with quest 27983 - may get tired (phase 1)'),
(5840,0,19,20,25,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - reset - phase 0'),
(5840,0,20,0,61,0,100,0,0,0,0,0,0,42,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Iron Steamsmith - reset - can be killed'),
(5840,0,21,0,8,0,100,0,88918,0,0,0,0,56,18959,1,0,0,0,0,7,0,0,0,0,0,0,0,'Dark Iron Steamsmith - 88918 from the player - Lunk hands over the Smithing Tuyere (quest 27977 in progress)'),
(5856,0,10,0,6,0,100,0,0,0,0,0,0,12,47280,3,120000,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - killed - Lunk comes with quest 27959'),
(5856,0,11,17,32,0,100,0,1,9999999,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Glassweb Spider - hit by a player with quest 27959 - remember the player'),
(5856,0,12,13,2,1,100,1,0,25,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - 25% health or less - too tired to fight (quest 27959)'),
(5856,0,13,14,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - weakened - passive'),
(5856,0,14,15,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - weakened - fight is over'),
(5856,0,15,16,61,0,100,0,0,0,0,0,0,12,47281,3,20000,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - weakened - Lunk jumps on it'),
(5856,0,16,0,61,0,100,0,0,0,0,0,0,80,585690,2,0,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - weakened - Lunk''s turn'),
(5856,0,17,18,61,0,100,0,0,0,0,0,0,42,0,20,0,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - hit by a player with quest 27959 - a hard blow does not kill it, it is only weakened'),
(5856,0,18,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - hit by a player with quest 27959 - may get tired (phase 1)'),
(5856,0,19,20,25,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - reset - phase 0'),
(5856,0,20,0,61,0,100,0,0,0,0,0,0,42,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Glassweb Spider - reset - can be killed'),
(5856,0,21,0,8,0,100,0,88918,0,0,0,0,56,62809,1,0,0,0,0,7,0,0,0,0,0,0,0,'Glassweb Spider - 88918 from the player - Lunk hands over Glassweb Venom (quest 27958 in progress)'),
(7506,0,0,1,62,0,100,0,820,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodmage Lynnore - blood ritual - close gossip'),
(7506,0,1,0,61,0,100,0,0,0,0,0,0,80,750600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodmage Lynnore - blood ritual - start (quest 25686)'),
(7506,0,2,3,62,0,100,0,820,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodmage Lynnore - amulet ritual - close gossip'),
(7506,0,3,0,61,0,100,0,0,0,0,0,0,80,750601,2,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodmage Lynnore - amulet ritual - start (quest 25700)'),
(8436,0,2,0,62,0,100,0,1286,0,0,0,0,26,27984,0,0,0,0,0,7,0,0,0,0,0,0,0,'Zamael Lunthistle - end of the tale - quest 27984 complete'),
(17127,0,0,2,19,0,100,0,24913,0,0,0,0,134,87534,2,0,0,0,0,7,0,0,0,0,0,0,0,'Anchorite Avuun - quest 24913 - accepted - own Avuun for the player (87534)'),
(17127,0,1,2,10,0,100,0,1,8,3000,3000,1,134,87534,2,0,0,0,0,7,0,0,0,0,0,0,0,'Anchorite Avuun - quest 24913 - player with the open quest comes back - scene once more (87534)'),
(17127,0,2,3,61,0,100,0,0,0,0,0,0,134,87538,2,0,0,0,0,7,0,0,0,0,0,0,0,'Anchorite Avuun - quest 24913 - own Magtoor for the player (87538)'),
(17127,0,3,0,61,0,100,0,0,0,0,0,0,28,80695,0,0,0,0,0,7,0,0,0,0,0,0,0,'Anchorite Avuun - quest 24913 - this Avuun is not seen during the scene'),
(41191,0,1,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,23,0,0,0,0,0,0,0,'Shadowsworn Obstructor - summoned - attacks the body on the altar'),
(41193,0,0,0,60,0,100,0,4000,4000,60000,60000,0,11,77092,2,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - ritual - Shadowsworn Obstructor (77092)'),
(41193,0,1,0,60,0,100,0,16000,16000,60000,60000,0,11,77116,2,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - ritual - Shadowsworn Obstructor (77116)'),
(41193,0,2,0,60,0,100,0,28000,28000,60000,60000,0,11,77115,2,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - ritual - Shadowsworn Obstructor (77115)'),
(41193,0,3,0,60,0,100,0,40000,40000,60000,60000,0,11,77118,2,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - ritual - Shadowsworn Obstructor (77118)'),
(41193,0,4,0,60,0,100,0,52000,52000,60000,60000,0,11,77120,2,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - ritual - Shadowsworn Obstructor (77120)'),
(41193,0,5,6,60,0,100,1,90000,90000,0,0,0,11,77250,2,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - ritual done after 90 s - credit within 40 yards (77250, quests 25688, 26162)'),
(41193,0,6,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - ritual done - gone'),
(41193,0,7,8,60,0,100,1,200,200,0,0,0,2,290,0,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - summoned - faction that the Shadowsworn can attack (1683 is neutral to them)'),
(41193,0,8,9,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - summoned - does not fight back'),
(41193,0,9,0,61,0,100,0,0,0,0,0,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - summoned - no melee attacks'),
(41193,0,10,0,6,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Loramus'' Body on the Altar of Storms - destroyed - ritual failed, no credit; the altar can be used again after 140 s'),
(41402,0,0,1,19,0,100,0,25707,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Abandoned Bloodwash Crate - quest 25707 accepted - remember the player'),
(41402,0,1,2,61,0,100,0,0,0,0,0,0,12,41403,1,900000,0,0,0,7,0,0,0,0,0,0,0,'Abandoned Bloodwash Crate - quest 25707 accepted - a crate on the rope'),
(41402,0,2,3,61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,41403,20,0,0,0,0,0,'Abandoned Bloodwash Crate - quest 25707 accepted - tell the crate who drags it'),
(41402,0,3,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,41403,20,0,0,0,0,0,'Abandoned Bloodwash Crate - quest 25707 accepted - the crate starts to move'),
(41403,0,0,1,38,0,100,0,1,1,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodwash Crate Visual - keeps up with the player'),
(41403,0,1,2,61,0,100,0,0,0,0,0,0,119,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodwash Crate Visual - may leave the ground, so that it floats after a swimmer'),
(41403,0,2,0,61,0,100,0,0,0,0,0,0,29,3,180,0,0,0,0,12,1,0,0,0,0,0,0,'Bloodwash Crate Visual - follows the player who drags it (quest 25707)'),
(42298,0,0,1,62,0,100,0,11613,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kasim Sharim - blood ritual - close gossip'),
(42298,0,1,0,61,0,100,0,0,0,0,0,0,80,4229800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Kasim Sharim - blood ritual - start (quest 26160)'),
(42298,0,2,3,62,0,100,0,11613,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kasim Sharim - amulet ritual - close gossip'),
(42298,0,3,0,61,0,100,0,0,0,0,0,0,80,4229801,2,0,0,0,0,1,0,0,0,0,0,0,0,'Kasim Sharim - amulet ritual - start (quest 26170)'),
(42575,0,0,0,37,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - spawn - ready for the scene (phase 1)'),
(42575,0,1,2,38,1,100,0,1,1,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - runs only once at a time'),
(42575,0,2,0,61,0,100,0,0,0,0,0,0,80,4257500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - start'),
(42575,0,3,0,34,0,100,0,8,2,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,1.326,'Hope Saldean - back at her place - looks into the room'),
(42693,0,0,0,54,0,100,512,0,0,0,0,0,80,4269300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vision of the Past - summoned by the player - the end of Edwin VanCleef'),
(42812,0,0,1,62,0,100,0,11661,0,0,0,0,33,42840,0,0,0,0,0,7,0,0,0,0,0,0,0,'Priestess Hu''rala - Mind Vision - credit 42840 (quest 26359)'),
(42812,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Priestess Hu''rala - Mind Vision - close gossip'),
(42812,0,2,3,62,0,100,0,11661,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Priestess Hu''rala - Mind Control - close gossip'),
(42812,0,3,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,-12156.4,-1919.0,153.65,3.765,'Priestess Hu''rala - Mind Control - into Zul''Gurub, beside the caged hatchling (quest 26362)'),
(42840,0,0,1,10,0,100,0,1,5,3000,3000,1,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Captured Lashtail Hatchling in the cage - player beside the cage (quests 26362, 26775) - remember the player'),
(42840,0,1,0,61,0,100,0,0,0,0,0,0,67,1,1500,1500,0,0,100,1,0,0,0,0,0,0,0,'Captured Lashtail Hatchling in the cage - player beside the cage - wait 1.5 s (never at once: the player may just be leaving a hatchling)'),
(42840,0,2,0,59,0,100,0,1,0,0,0,0,86,79952,2,12,1,0,0,12,1,0,0,0,0,0,0,'Captured Lashtail Hatchling in the cage - Mind Control - the player takes over a hatchling (79952)'),
(42870,0,0,0,27,0,100,512,0,0,0,0,0,134,79975,2,0,0,0,0,7,0,0,0,0,0,0,0,'Captured Lashtail Hatchling (vehicle) - player in control - Zul''Gurub Mind Control, phase 235 (79975)'),
(42870,0,1,0,28,0,100,512,0,0,0,0,0,28,79975,0,0,0,0,0,7,0,0,0,0,0,0,0,'Captured Lashtail Hatchling (vehicle) - player leaves - end of the Mind Control'),
(42870,0,2,0,25,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Lashtail Hatchling (vehicle) - reset - passive'),
(42870,0,3,0,54,0,100,512,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Lashtail Hatchling (vehicle) - summoned by a player with quest 26362 - phase 1'),
(42870,0,4,0,54,0,100,512,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Lashtail Hatchling (vehicle) - summoned by a player with quest 26775 - phase 2'),
(42870,0,5,0,38,0,100,512,1,1,0,0,0,28,79975,0,0,0,0,0,29,0,0,0,0,0,0,0,'Captured Lashtail Hatchling (vehicle) - escaped - end of the Mind Control'),
(42870,0,6,0,38,1,100,512,1,1,0,0,0,62,0,0,0,0,0,0,29,0,0,0,-12086.5,-859.5,51.4,5.5,'Captured Lashtail Hatchling (vehicle) - escaped - the player wakes up beside Priestess Hu''rala'),
(42870,0,7,0,38,2,100,512,1,1,0,0,0,62,0,0,0,0,0,0,29,0,0,0,-12839.5,-450.0,13.1,2.2,'Captured Lashtail Hatchling (vehicle) - escaped - the player wakes up beside Priestess Thaalia'),
(42881,0,0,1,62,0,100,0,11664,0,0,0,0,33,42881,0,0,0,0,0,7,0,0,0,0,0,0,0,'Tan''shang - answer chosen - credit 42881 (quests 26362, 26775)'),
(42881,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Tan''shang - answer chosen - close gossip'),
(42882,0,0,1,62,0,100,0,11665,1,0,0,0,33,42882,0,0,0,0,0,7,0,0,0,0,0,0,0,'Tenjiyu - answer chosen - credit 42882 (quests 26362, 26775)'),
(42882,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Tenjiyu - answer chosen - close gossip'),
(42883,0,0,1,62,0,100,0,11666,0,0,0,0,33,42883,0,0,0,0,0,7,0,0,0,0,0,0,0,'Chiyu - answer chosen - credit 42883 (quests 26362, 26775)'),
(42883,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Chiyu - answer chosen - close gossip'),
(43511,0,0,1,10,0,100,0,1,4,1000,1000,1,134,81353,2,0,0,0,0,1,0,0,0,0,0,0,0,'Deck Stain - player with a mop within 4 yards - mops it (81353)'),
(43511,0,1,0,61,0,100,0,0,0,0,0,0,41,700,0,0,0,0,0,1,0,0,0,0,0,0,0,'Deck Stain - mopped - despawn'),
(43511,0,2,0,60,0,100,1,15000,15000,0,0,0,45,1,1,0,0,0,0,23,0,0,0,0,0,0,0,'Deck Stain - after 15 s - tells the controller'),
(43511,0,3,4,60,0,100,1,25000,25000,0,0,0,45,1,2,0,0,0,0,23,0,0,0,0,0,0,0,'Deck Stain - after 25 s - deck ruined'),
(43511,0,4,0,61,0,100,0,0,0,0,0,0,41,700,0,0,0,0,0,1,0,0,0,0,0,0,0,'Deck Stain - deck ruined - despawn'),
(43512,0,0,0,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty Controller - summoned - whisper: look for stains'),
(43512,0,1,0,60,0,100,0,5000,5000,12000,12000,0,88,4351200,4351207,0,0,0,0,1,0,0,0,0,0,0,0,'Swabbing Duty Controller - every 12 s - a stain on the deck'),
(43512,0,2,3,60,0,100,1,119000,119000,0,0,0,11,81357,2,0,0,0,0,1,0,0,0,0,0,0,0,'Swabbing Duty Controller - after 2 minutes - credit 43511 for the summoner (81357)'),
(43512,0,3,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Swabbing Duty Controller - done - despawn'),
(43512,0,4,0,38,0,100,0,1,1,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty Controller - a stain is old - whisper: about to ruin the deck'),
(43512,0,5,6,38,0,100,0,1,2,0,0,0,1,2,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty Controller - deck ruined - whisper: try again'),
(43512,0,6,7,61,0,100,0,0,0,0,0,0,28,81349,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty Controller - deck ruined - take the mop away'),
(43512,0,7,0,61,0,100,0,0,0,0,0,0,41,500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Swabbing Duty Controller - deck ruined - despawn'),
(43560,0,0,0,25,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Smilin'' Timmy Sticks - reset - passive target'),
(43560,0,1,0,8,0,100,0,81540,0,0,0,0,134,81524,2,0,0,0,0,7,0,0,0,0,0,0,0,'Smilin'' Timmy Sticks - hit by a cannonball - credit for the gunner (81524, quest 26647)'),
(43588,0,0,1,38,0,100,0,1,1,0,0,0,119,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodsail Attack Boat - ready - straight ways over the water'),
(43588,0,1,2,61,0,100,0,0,0,0,0,0,136,1,20,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodsail Attack Boat - ready - speed'),
(43588,0,2,0,61,0,100,0,0,0,0,0,0,67,1,800,800,0,0,100,1,0,0,0,0,0,0,0,'Bloodsail Attack Boat - ready - cannon and oarsman are seated after a moment'),
(43588,0,3,0,59,0,100,0,1,0,0,0,0,80,4358800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodsail Attack Boat - player comes on board'),
(43588,0,4,0,58,0,100,0,0,236200,0,0,0,53,1,236201,1,0,0,0,1,0,0,0,0,0,0,0,'Bloodsail Attack Boat - at the oil rigs - goes round them until the player wants to go home'),
(43588,0,5,0,40,0,100,0,1,236201,0,0,0,1,1,0,0,0,0,0,19,43587,10,0,0,0,0,0,'Bloodsail Attack Boat - beside a rig - oarsman talks'),
(43588,0,6,0,40,0,100,0,3,236201,0,0,0,1,2,0,0,0,0,0,19,43587,10,0,0,0,0,0,'Bloodsail Attack Boat - beside a rig - oarsman talks'),
(43588,0,7,0,40,0,100,0,5,236201,0,0,0,1,2,0,0,0,0,0,19,43587,10,0,0,0,0,0,'Bloodsail Attack Boat - beside a rig - oarsman talks'),
(43588,0,8,0,40,0,100,0,7,236201,0,0,0,1,2,0,0,0,0,0,19,43587,10,0,0,0,0,0,'Bloodsail Attack Boat - beside a rig - oarsman talks'),
(43595,0,0,0,27,0,100,512,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Portable Ol'' Blasty - player on board - remember the player'),
(43595,0,1,2,8,0,100,512,81570,0,0,0,0,1,3,0,0,0,0,0,19,43587,10,0,0,0,0,0,'Portable Ol'' Blasty - Return to shore (81570) - oarsman: aye-aye'),
(43595,0,2,0,61,0,100,512,0,0,0,0,0,28,46598,0,0,0,0,0,1,0,0,0,0,0,0,0,'Portable Ol'' Blasty - Return to shore - player leaves the cannon'),
(43595,0,3,0,28,0,100,512,0,0,0,0,0,67,1,500,500,0,0,100,1,0,0,0,0,0,0,0,'Portable Ol'' Blasty - player has left - wait a moment'),
(43595,0,4,5,59,0,100,512,1,0,0,0,0,62,0,0,0,0,0,0,12,1,0,0,-14874.5,293.5,0.3,2.4,'Portable Ol'' Blasty - player has left - back on the shore beside the oarsman'),
(43595,0,5,6,61,0,100,512,0,0,0,0,0,41,0,0,0,0,0,0,19,43587,10,0,0,0,0,0,'Portable Ol'' Blasty - player has left - oarsman is gone'),
(43595,0,6,7,61,0,100,512,0,0,0,0,0,41,0,0,0,0,0,0,23,0,0,0,0,0,0,0,'Portable Ol'' Blasty - player has left - boat is gone'),
(43595,0,7,0,61,0,100,512,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Portable Ol'' Blasty - player has left - cannon is gone'),
(43605,0,2,3,62,0,100,0,11748,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodsail Oarsman - answer 0 - close gossip'),
(43605,0,3,4,61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodsail Oarsman - answer 0 - remember the player'),
(43605,0,4,5,61,0,100,0,0,0,0,0,0,12,43588,3,1200000,0,0,0,8,0,0,0,-14850.0,272.0,0.2,4.9,'Bloodsail Oarsman - answer 0 - attack boat on the shore (quest 26649)'),
(43605,0,5,6,61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,43588,80,0,0,0,0,0,'Bloodsail Oarsman - answer 0 - tell the boat who comes along'),
(43605,0,6,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,43588,80,0,0,0,0,0,'Bloodsail Oarsman - answer 0 - boat gets ready'),
(43605,0,7,8,62,0,100,0,11748,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodsail Oarsman - answer 1 - close gossip'),
(43605,0,8,9,61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodsail Oarsman - answer 1 - remember the player'),
(43605,0,9,10,61,0,100,0,0,0,0,0,0,12,43588,3,1200000,0,0,0,8,0,0,0,-14850.0,272.0,0.2,4.9,'Bloodsail Oarsman - answer 1 - attack boat on the shore (quest 26649)'),
(43605,0,10,11,61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,43588,80,0,0,0,0,0,'Bloodsail Oarsman - answer 1 - tell the boat who comes along'),
(43605,0,11,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,43588,80,0,0,0,0,0,'Bloodsail Oarsman - answer 1 - boat gets ready'),
(43636,0,2,3,62,0,100,0,11755,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodsail Corsair - accused of mutiny - close gossip'),
(43636,0,3,4,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodsail Corsair - accused of mutiny - answers'),
(43636,0,4,5,61,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodsail Corsair - accused of mutiny - hostile'),
(43636,0,5,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodsail Corsair - accused of mutiny - attacks'),
(43636,0,6,0,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodsail Corsair - reset - one of the crew again'),
(43717,0,0,0,25,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brashtide Crewman - reset - passive, stays in the boat'),
(43717,0,1,2,8,0,100,0,81885,0,3000,3000,0,33,43717,0,0,0,0,0,7,0,0,0,0,0,0,0,'Brashtide Crewman - hit by a handbomb - credit for the rider'),
(43717,0,2,3,61,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brashtide Crewman - hit by a handbomb - dies'),
(43717,0,3,0,61,0,100,0,0,0,0,0,0,41,4000,25,0,0,0,0,1,0,0,0,0,0,0,0,'Brashtide Crewman - hit by a handbomb - gone after 4 s, back after 25 s'),
(43777,0,0,0,8,0,100,512,81887,0,0,0,0,62,0,0,0,0,0,0,29,0,0,0,-14447.5,512.5,26.7,3.1,'Bold Wind Rider - Return to Booty Bay - passenger back to Kebok'),
(43790,0,0,0,25,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brashtide Attack Boat - reset - passive, stays in the boat'),
(43790,0,1,2,8,0,100,0,81885,0,3000,3000,0,33,43790,0,0,0,0,0,7,0,0,0,0,0,0,0,'Brashtide Attack Boat - hit by a handbomb - credit for the rider'),
(43790,0,2,3,61,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Brashtide Attack Boat - hit by a handbomb - dies'),
(43790,0,3,0,61,0,100,0,0,0,0,0,0,41,4000,25,0,0,0,0,1,0,0,0,0,0,0,0,'Brashtide Attack Boat - hit by a handbomb - gone after 4 s, back after 25 s'),
(44017,0,0,1,62,0,100,0,11785,0,0,0,0,33,42840,0,0,0,0,0,7,0,0,0,0,0,0,0,'Priestess Thaalia - Mind Vision - credit 42840 (quest 26773)'),
(44017,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Priestess Thaalia - Mind Vision - close gossip'),
(44017,0,2,3,62,0,100,0,11785,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Priestess Thaalia - Mind Control - close gossip'),
(44017,0,3,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,-12156.4,-1919.0,153.65,3.765,'Priestess Thaalia - Mind Control - into Zul''Gurub, beside the caged hatchling (quest 26775)'),
(46245,0,0,1,62,0,100,0,12099,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lil'' Crazy Jerry - to the ship - close gossip'),
(46245,0,1,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,-9972.0,-4554.0,12.2,0.6,'Lil'' Crazy Jerry - shoots the player onto the wreck (quest 27600)'),
(46707,0,0,0,27,0,100,512,0,0,0,0,0,80,4670700,2,1,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - player takes the seat - four waves of troggs'),
(46707,0,1,0,28,0,100,512,0,0,0,0,0,80,4670701,2,1,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - player leaves - waves end'),
(46711,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,23,0,0,0,0,0,0,0,'Stonevault Ruffian - summoned - attacks the turret'),
(46711,0,1,0,6,0,100,0,0,0,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stonevault Ruffian - death - corpse gone after 6 s'),
(46712,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,23,0,0,0,0,0,0,0,'Stonevault Goon - summoned - attacks the turret'),
(46712,0,1,0,6,0,100,0,0,0,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stonevault Goon - death - corpse gone after 6 s'),
(46881,0,0,1,8,0,100,0,87293,0,5000,5000,0,33,46909,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fallen Marshtide Footman - marked with the flag - credit 46909 (quest 27845)'),
(46881,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fallen Marshtide Footman - marked - carried away'),
(46882,0,0,1,8,0,100,0,87296,0,5000,5000,0,33,46913,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fallen Stonard Warrior - marked with the flag - credit 46913 (quest 27856)'),
(46882,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fallen Stonard Warrior - marked - carried away'),
(47001,0,0,0,54,0,100,0,0,0,0,0,0,80,4700100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Remember the Light - scene'),
(47280,0,0,0,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lunk (47280) - comes - please no killing'),
(47280,0,1,2,19,0,100,0,27959,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lunk (47280) - quest 27959 accepted - Lunk helps'),
(47280,0,2,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lunk (47280) - quest 27959 accepted - goes ahead'),
(47332,0,0,0,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lunk (47332) - comes - please no killing'),
(47332,0,1,2,19,0,100,0,27983,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lunk (47332) - quest 27983 accepted - Lunk helps'),
(47332,0,2,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lunk (47332) - quest 27983 accepted - goes ahead'),
(47467,0,0,0,77,0,100,512,1,12,0,0,0,33,47467,0,0,0,0,0,29,0,0,0,0,0,0,0,'Brotherhood Flying Machine - 12 defenders dead - credit 47467 for the pilot'),
(47470,0,1,0,6,0,100,0,0,0,0,0,0,63,1,1,0,0,0,0,7,0,0,0,0,0,0,0,'Cauldron Defender - death - counts for the flying machine that killed him (quest 28052)'),
(204422,1,0,0,64,0,100,0,1,0,0,0,0,134,81347,2,0,0,0,0,7,0,0,0,0,0,0,0,'Swabbie''s Mop - used, quest 26633 - player summons the controller and takes the mop (81347)'),
(-472892,0,0,1,25,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fleet Master Firallon on his ship (26703) - reset - hostile to everybody'),
(-472892,0,1,2,61,0,100,0,0,0,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fleet Master Firallon on his ship (26703) - reset - no quest giver here'),
(-472892,0,2,0,61,0,100,0,0,0,0,0,0,103,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fleet Master Firallon on his ship (26703) - reset - holds his place on the quarterdeck (a ship has no movement mesh, he would sink through the deck)'),
(-472892,0,3,0,0,0,100,0,500,1400,30000,30000,0,11,32064,32,0,0,0,0,1,0,0,0,0,0,0,0,'Fleet Master Firallon on his ship (26703) - in combat - Battle Shout'),
(-472892,0,4,0,9,0,100,0,6,40,2500,3500,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,'Fleet Master Firallon on his ship (26703) - enemy out of reach - Shoot'),
(-472892,0,5,0,6,0,100,0,0,0,0,0,0,33,43794,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fleet Master Firallon on his ship (26703) - death - credit 43794 for the group that owns the kill'),
(-472897,0,0,1,25,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shade of the Hexxer at the gate - reset - passive'),
(-472897,0,1,0,61,0,100,0,0,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shade of the Hexxer at the gate - reset - friendly, he only watches the escape'),
(-472897,0,2,3,10,0,100,0,1,25,3000,3000,0,33,42884,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shade of the Hexxer at the gate - hatchling reaches the gate - credit 42884 for its rider (quests 26362, 26775)'),
(-472897,0,3,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,7,0,0,0,0,0,0,0,'Shade of the Hexxer at the gate - escape done - the hatchling lets its rider go'),
(-472912,0,0,1,10,0,100,0,1,60,2000,2000,1,134,77563,2,0,0,0,0,7,0,0,0,0,0,0,0,'Forbidden Sea - player drags the crate here - credit and end of quest 25707 (77563)'),
(-472912,0,1,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,19,41403,80,0,0,0,0,0,'Forbidden Sea - the crate is gone'),
(584090,9,0,0,0,0,100,0,200,200,0,0,0,86,46598,2,19,47333,10,0,1,0,0,0,0,0,0,0,'Lunk''s Adventure 27983 - list - Lunk sits down on the dwarf'),
(584090,9,1,0,0,0,100,0,300,300,0,0,0,1,0,0,0,0,0,0,19,47333,10,0,0,0,0,0,'Lunk''s Adventure 27983 - list - Lunk has fun'),
(584090,9,2,0,0,0,100,0,4500,4500,0,0,0,33,47381,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lunk''s Adventure 27983 - list - credit 47381'),
(584090,9,3,0,0,0,100,0,500,500,0,0,0,1,1,0,0,0,0,0,19,47333,10,0,0,0,0,0,'Lunk''s Adventure 27983 - list - Lunk has something for the player'),
(584090,9,4,0,0,0,100,0,0,0,0,0,0,86,88918,2,12,1,0,0,1,0,0,0,0,0,0,0,'Lunk''s Adventure 27983 - list - dwarf''s things for the player (row 21 of 5840 checks quest 27977)'),
(584090,9,5,0,0,0,100,0,3500,3500,0,0,0,41,0,0,0,0,0,0,19,47333,10,0,0,0,0,0,'Lunk''s Adventure 27983 - list - Lunk walks on'),
(584090,9,6,0,0,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lunk''s Adventure 27983 - list - end'),
(585690,9,0,0,0,0,100,0,200,200,0,0,0,103,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lunk''s Adventure 27959 - list - spider holds still'),
(585690,9,1,0,0,0,100,0,300,300,0,0,0,1,0,0,0,0,0,0,19,47281,10,0,0,0,0,0,'Lunk''s Adventure 27959 - list - Lunk has fun'),
(585690,9,2,0,0,0,100,0,4500,4500,0,0,0,33,47279,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lunk''s Adventure 27959 - list - credit 47279'),
(585690,9,3,0,0,0,100,0,500,500,0,0,0,1,1,0,0,0,0,0,19,47281,10,0,0,0,0,0,'Lunk''s Adventure 27959 - list - Lunk has something for the player'),
(585690,9,4,0,0,0,100,0,0,0,0,0,0,86,88918,2,12,1,0,0,1,0,0,0,0,0,0,0,'Lunk''s Adventure 27959 - list - venom for the player (row 21 of 5856 checks quest 27958)'),
(585690,9,5,0,0,0,100,0,3500,3500,0,0,0,41,0,0,0,0,0,0,19,47281,10,0,0,0,0,0,'Lunk''s Adventure 27959 - list - Lunk walks on'),
(585690,9,6,0,0,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lunk''s Adventure 27959 - list - end'),
(750600,9,0,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodmage Lynnore - blood ritual - first line'),
(750600,9,1,0,0,0,100,0,2500,2500,0,0,0,11,77573,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodmage Lynnore - blood ritual - cast 77573'),
(750600,9,2,0,0,0,100,0,5500,5500,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodmage Lynnore - blood ritual - second line'),
(750600,9,3,0,0,0,100,0,1500,1500,0,0,0,15,25686,0,0,0,0,0,18,20,0,0,0,0,0,0,'Bloodmage Lynnore - blood ritual - quest 25686 complete for everybody who takes part'),
(750601,9,0,0,0,0,100,0,500,500,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodmage Lynnore - amulet ritual - first line'),
(750601,9,1,0,0,0,100,0,2500,2500,0,0,0,11,77581,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodmage Lynnore - amulet ritual - cast 77581'),
(750601,9,2,0,0,0,100,0,5500,5500,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bloodmage Lynnore - amulet ritual - second line'),
(750601,9,3,0,0,0,100,0,1500,1500,0,0,0,15,25700,0,0,0,0,0,18,20,0,0,0,0,0,0,'Bloodmage Lynnore - amulet ritual - quest 25700 complete for everybody who takes part'),
(4229800,9,0,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kasim Sharim - blood ritual - first line'),
(4229800,9,1,0,0,0,100,0,2500,2500,0,0,0,11,77573,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kasim Sharim - blood ritual - cast 77573'),
(4229800,9,2,0,0,0,100,0,5500,5500,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kasim Sharim - blood ritual - second line'),
(4229800,9,3,0,0,0,100,0,1500,1500,0,0,0,15,26160,0,0,0,0,0,18,20,0,0,0,0,0,0,'Kasim Sharim - blood ritual - quest 26160 complete for everybody who takes part'),
(4229801,9,0,0,0,0,100,0,500,500,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kasim Sharim - amulet ritual - first line'),
(4229801,9,1,0,0,0,100,0,2500,2500,0,0,0,11,77581,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kasim Sharim - amulet ritual - cast 77581'),
(4229801,9,2,0,0,0,100,0,5500,5500,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kasim Sharim - amulet ritual - second line'),
(4229801,9,3,0,0,0,100,0,1500,1500,0,0,0,15,26170,0,0,0,0,0,18,20,0,0,0,0,0,0,'Kasim Sharim - amulet ritual - quest 26170 complete for everybody who takes part'),
(4257500,9,0,0,0,0,100,0,1000,1000,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - run'),
(4257500,9,1,0,0,0,100,0,200,200,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-10505.6,1046.2,60.55,3.3,'Hope Saldean - scene of quest 26322 - goes to Gryan'),
(4257500,9,2,0,0,0,100,0,2500,2500,0,0,0,1,10,0,0,0,0,0,19,234,60,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - Gryan: stay alert'),
(4257500,9,3,0,0,0,100,0,5500,5500,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - you will burn'),
(4257500,9,4,0,0,0,100,0,4500,4500,0,0,0,1,11,0,0,0,0,0,19,234,60,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - Gryan: Hope, wha..'),
(4257500,9,5,0,0,0,100,0,3000,3000,0,0,0,1,11,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - is that what I was supposed to feel'),
(4257500,9,6,0,0,0,100,0,8000,8000,0,0,0,1,12,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - there is only Vanessa'),
(4257500,9,7,0,0,0,100,0,8500,8500,0,0,0,1,10,0,0,0,0,0,19,42308,60,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - Horatio: tell me one thing'),
(4257500,9,8,0,0,0,100,0,4000,4000,0,0,0,1,11,0,0,0,0,0,19,42308,60,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - Horatio: the Furlbrows'),
(4257500,9,9,0,0,0,100,0,4500,4500,0,0,0,1,13,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - I had no choice'),
(4257500,9,10,0,0,0,100,0,8000,8000,0,0,0,1,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - no pleasure'),
(4257500,9,11,0,0,0,100,0,4500,4500,0,0,0,1,15,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - rise up brotherhood'),
(4257500,9,12,0,0,0,100,0,5000,5000,0,0,0,1,16,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - burn Sentinel Hill'),
(4257500,9,13,0,0,0,100,0,5500,5500,0,0,0,1,17,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - I spare your life'),
(4257500,9,14,0,0,0,100,0,7500,7500,0,0,0,1,12,0,0,0,0,0,19,234,60,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - Gryan: get to Stormwind'),
(4257500,9,15,0,0,0,100,0,4000,4000,0,0,0,15,26322,0,0,0,0,0,18,60,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - quest 26322 complete for all witnesses'),
(4257500,9,16,0,0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hope Saldean - scene of quest 26322 - ready again'),
(4257500,9,17,0,0,0,100,0,500,500,0,0,0,69,2,0,0,0,0,0,8,0,0,0,-10499.1,1022.7,60.6,1.33,'Hope Saldean - scene of quest 26322 - goes back'),
(4269300,9,0,0,0,0,100,0,300,300,0,0,0,12,42697,3,40000,0,0,0,8,0,0,0,-18.8,-374.8,60.95,4.9,'Vision of the Past - VanCleef appears'),
(4269300,9,1,0,0,0,100,0,300,300,0,0,0,12,42699,3,40000,0,0,0,8,0,0,0,-17.6,-379.0,60.8,1.8,'Vision of the Past - Alliance Warrior appears'),
(4269300,9,2,0,0,0,100,0,300,300,0,0,0,12,42700,3,40000,0,0,0,8,0,0,0,-15.3,-375.9,60.95,2.9,'Vision of the Past - Alliance Rogue appears'),
(4269300,9,3,0,0,0,100,0,300,300,0,0,0,12,42702,3,40000,0,0,0,8,0,0,0,-12.0,-379.0,61.1,2.6,'Vision of the Past - Alliance Mage appears'),
(4269300,9,4,0,0,0,100,0,300,300,0,0,0,12,42703,3,40000,0,0,0,8,0,0,0,-20.4,-381.6,61.2,1.3,'Vision of the Past - Alliance Priest appears'),
(4269300,9,5,0,0,0,100,0,2500,2500,0,0,0,1,0,0,0,0,0,0,19,42699,40,0,0,0,0,0,'Vision of the Past - Alliance Warrior: nowhere left to hide'),
(4269300,9,6,0,0,0,100,0,4000,4000,0,0,0,1,0,0,0,0,0,0,19,42697,40,0,0,0,0,0,'Vision of the Past - VanCleef: none may challenge the Brotherhood'),
(4269300,9,7,0,0,0,100,0,12000,12000,0,0,0,51,0,0,0,0,0,0,19,42697,40,0,0,0,0,0,'Vision of the Past - VanCleef falls'),
(4269300,9,8,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,19,42699,40,0,0,0,0,0,'Vision of the Past - Alliance Warrior: back to Sentinel Hill'),
(4269300,9,9,0,0,0,100,0,6000,6000,0,0,0,15,26320,0,0,0,0,0,23,0,0,0,0,0,0,0,'Vision of the Past - quest 26320 complete for the summoner'),
(4269300,9,10,0,0,0,100,0,1500,1500,0,0,0,28,79587,0,0,0,0,0,23,0,0,0,0,0,0,0,'Vision of the Past - end of the vision'),
(4269300,9,11,0,0,0,100,0,500,500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vision of the Past - despawn'),
(4351200,9,0,0,0,0,100,0,0,0,0,0,0,12,43511,3,30000,0,0,0,8,0,0,0,-14955.0,345.0,12.9,0,'Swabbing Duty - list - stain on the deck of the Riptide'),
(4351200,9,1,0,0,0,100,0,500,500,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty - list - whisper: a stain on the deck'),
(4351201,9,0,0,0,0,100,0,0,0,0,0,0,12,43511,3,30000,0,0,0,8,0,0,0,-14960.0,350.0,12.97,0,'Swabbing Duty - list - stain on the deck of the Riptide'),
(4351201,9,1,0,0,0,100,0,500,500,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty - list - whisper: a stain on the deck'),
(4351202,9,0,0,0,0,100,0,0,0,0,0,0,12,43511,3,30000,0,0,0,8,0,0,0,-14965.0,345.0,13.07,0,'Swabbing Duty - list - stain on the deck of the Riptide'),
(4351202,9,1,0,0,0,100,0,500,500,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty - list - whisper: a stain on the deck'),
(4351203,9,0,0,0,0,100,0,0,0,0,0,0,12,43511,3,30000,0,0,0,8,0,0,0,-14970.0,350.0,13.0,0,'Swabbing Duty - list - stain on the deck of the Riptide'),
(4351203,9,1,0,0,0,100,0,500,500,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty - list - whisper: a stain on the deck'),
(4351204,9,0,0,0,0,100,0,0,0,0,0,0,12,43511,3,30000,0,0,0,8,0,0,0,-14975.0,344.0,13.25,0,'Swabbing Duty - list - stain on the deck of the Riptide'),
(4351204,9,1,0,0,0,100,0,500,500,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty - list - whisper: a stain on the deck'),
(4351205,9,0,0,0,0,100,0,0,0,0,0,0,12,43511,3,30000,0,0,0,8,0,0,0,-14980.0,348.0,13.3,0,'Swabbing Duty - list - stain on the deck of the Riptide'),
(4351205,9,1,0,0,0,100,0,500,500,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty - list - whisper: a stain on the deck'),
(4351206,9,0,0,0,0,100,0,0,0,0,0,0,12,43511,3,30000,0,0,0,8,0,0,0,-14966.0,352.0,12.92,0,'Swabbing Duty - list - stain on the deck of the Riptide'),
(4351206,9,1,0,0,0,100,0,500,500,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty - list - whisper: a stain on the deck'),
(4351207,9,0,0,0,0,100,0,0,0,0,0,0,12,43511,3,30000,0,0,0,8,0,0,0,-14971.0,341.0,13.1,0,'Swabbing Duty - list - stain on the deck of the Riptide'),
(4351207,9,1,0,0,0,100,0,500,500,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swabbing Duty - list - whisper: a stain on the deck'),
(4358800,9,0,0,0,0,100,0,0,0,0,0,0,86,46598,2,12,1,0,0,19,43595,10,0,0,0,0,0,'Drive-By Piracy - list - the player sits down behind the cannon'),
(4358800,9,1,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,19,43587,10,0,0,0,0,0,'Drive-By Piracy - list - oarsman: I''ll steer'),
(4358800,9,2,0,0,0,100,0,1500,1500,0,0,0,53,1,236200,0,0,0,0,1,0,0,0,0,0,0,0,'Drive-By Piracy - list - boat starts'),
(4670700,9,0,0,0,0,100,512,3000,3000,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 1 - trogg'),
(4670700,9,1,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 1 - trogg'),
(4670700,9,2,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 1 - trogg'),
(4670700,9,3,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 1 - trogg'),
(4670700,9,4,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 1 - trogg'),
(4670700,9,5,0,0,0,100,512,20000,20000,0,0,0,11,87073,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 1 survived - credit (87073)'),
(4670700,9,6,0,0,0,100,512,5000,5000,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 2 - trogg'),
(4670700,9,7,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 2 - trogg'),
(4670700,9,8,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 2 - trogg'),
(4670700,9,9,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 2 - trogg'),
(4670700,9,10,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 2 - trogg'),
(4670700,9,11,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 2 - trogg'),
(4670700,9,12,0,0,0,100,512,20000,20000,0,0,0,11,87074,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 2 survived - credit (87074)'),
(4670700,9,13,0,0,0,100,512,5000,5000,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 3 - trogg'),
(4670700,9,14,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 3 - trogg'),
(4670700,9,15,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 3 - trogg'),
(4670700,9,16,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 3 - trogg'),
(4670700,9,17,0,0,0,100,512,800,800,0,0,0,11,87031,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 3 - trogg'),
(4670700,9,18,0,0,0,100,512,800,800,0,0,0,11,87031,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 3 - trogg'),
(4670700,9,19,0,0,0,100,512,20000,20000,0,0,0,11,87075,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 3 survived - credit (87075)'),
(4670700,9,20,0,0,0,100,512,5000,5000,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 4 - trogg'),
(4670700,9,21,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 4 - trogg'),
(4670700,9,22,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 4 - trogg'),
(4670700,9,23,0,0,0,100,512,800,800,0,0,0,11,87029,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 4 - trogg'),
(4670700,9,24,0,0,0,100,512,800,800,0,0,0,11,87031,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 4 - trogg'),
(4670700,9,25,0,0,0,100,512,800,800,0,0,0,11,87031,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 4 - trogg'),
(4670700,9,26,0,0,0,100,512,800,800,0,0,0,11,87031,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 4 - trogg'),
(4670700,9,27,0,0,0,100,512,20000,20000,0,0,0,11,87076,2,0,0,0,0,1,0,0,0,0,0,0,0,'Blam Turret - wave 4 survived - credit (87076)'),
(4670701,9,0,0,0,0,100,512,500,500,0,0,0,41,0,0,0,0,0,0,11,46711,70,0,0,0,0,0,'Blam Turret - left - troggs run off'),
(4670701,9,1,0,0,0,100,512,0,0,0,0,0,41,0,0,0,0,0,0,11,46712,70,0,0,0,0,0,'Blam Turret - left - troggs run off'),
(4700100,9,0,0,0,0,100,0,1500,1500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Remember the Light - list - line 1'),
(4700100,9,1,0,0,0,100,0,5000,5000,0,0,0,1,0,0,0,0,0,0,19,47004,15,0,0,0,0,0,'Remember the Light - list - line 2'),
(4700100,9,2,0,0,0,100,0,6000,6000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Remember the Light - list - line 3'),
(4700100,9,3,0,0,0,100,0,6000,6000,0,0,0,11,87536,2,0,0,0,0,1,0,0,0,0,0,0,0,'Remember the Light - list - Prophet Velen comes (87536)'),
(4700100,9,4,0,0,0,100,0,1500,1500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Remember the Light - list - line 5'),
(4700100,9,5,0,0,0,100,0,4000,4000,0,0,0,1,0,0,0,0,0,0,19,46986,20,0,0,0,0,0,'Remember the Light - list - line 6'),
(4700100,9,6,0,0,0,100,0,8000,8000,0,0,0,1,1,0,0,0,0,0,19,46986,20,0,0,0,0,0,'Remember the Light - list - line 7'),
(4700100,9,7,0,0,0,100,0,11000,11000,0,0,0,1,2,0,0,0,0,0,19,46986,20,0,0,0,0,0,'Remember the Light - list - line 8'),
(4700100,9,8,0,0,0,100,0,8000,8000,0,0,0,1,3,0,0,0,0,0,19,46986,20,0,0,0,0,0,'Remember the Light - list - line 9'),
(4700100,9,9,0,0,0,100,0,7000,7000,0,0,0,1,1,0,0,0,0,0,19,47004,15,0,0,0,0,0,'Remember the Light - list - line 10'),
(4700100,9,10,0,0,0,100,0,3000,3000,0,0,0,1,4,0,0,0,0,0,19,46986,20,0,0,0,0,0,'Remember the Light - list - line 11'),
(4700100,9,11,0,0,0,100,0,5000,5000,0,0,0,1,5,0,0,0,0,0,19,46986,20,0,0,0,0,0,'Remember the Light - list - line 12'),
(4700100,9,12,0,0,0,100,0,6000,6000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Remember the Light - list - line 13'),
(4700100,9,13,0,0,0,100,0,7000,7000,0,0,0,33,47541,0,0,0,0,0,23,0,0,0,0,0,0,0,'Remember the Light - list - credit 47541 for the player (quest 24913)'),
(4700100,9,14,0,0,0,100,0,500,500,0,0,0,41,0,0,0,0,0,0,19,46986,30,0,0,0,0,0,'Remember the Light - list - Velen leaves'),
(4700100,9,15,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,19,47004,30,0,0,0,0,0,'Remember the Light - list - Magtoor is gone'),
(4700100,9,16,0,0,0,100,0,0,0,0,0,0,75,80695,0,0,0,0,0,23,0,0,0,0,0,0,0,'Remember the Light - list - the player sees the usual Avuun again'),
(4700100,9,17,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Remember the Light - list - end');

-- ===== conditions =====
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` BETWEEN -472999 AND -472850;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=77250 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=4;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=81507 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=3;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=87293 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=3;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=87296 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=3;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=3 AND `SourceEntry`=81540 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=3;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=7 AND `SourceEntry`=81885 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=3;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=7 AND `SourceEntry`=81885 AND `SourceId`=0 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=3;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=737 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26697;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=737 AND `SourceEntry`=1 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26703;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=820 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=25686;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=820 AND `SourceEntry`=1 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=25700;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=1285 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=9 AND `ConditionTarget`=0 AND `ConditionValue1`=27984;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=5967 AND `SourceEntry`=1 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=28052;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=5968 AND `SourceEntry`=1 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=28052;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11613 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26160;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11613 AND `SourceEntry`=1 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26170;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11661 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26359;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11661 AND `SourceEntry`=1 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26362;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11748 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26649;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11748 AND `SourceEntry`=1 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26649;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11755 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26664;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11785 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26773;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11785 AND `SourceEntry`=1 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26775;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12099 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=27600;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12723 AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26633;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=43562 AND `SourceEntry`=46598 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26647;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=46707 AND `SourceEntry`=87027 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=27789;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=-472912 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=29 AND `ConditionTarget`=0 AND `ConditionValue1`=41403;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=-472912 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=25707;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=17127 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=1 AND `ConditionTarget`=0 AND `ConditionValue1`=80695;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=42840 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=1 AND `ConditionTarget`=0 AND `ConditionValue1`=79975;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=42840 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26362;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=42840 AND `SourceId`=0 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=1 AND `ConditionTarget`=0 AND `ConditionValue1`=79975;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=42840 AND `SourceId`=0 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26775;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=43511 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=1 AND `ConditionTarget`=0 AND `ConditionValue1`=81349;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=204422 AND `SourceId`=1 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=1 AND `ConditionTarget`=0 AND `ConditionValue1`=81349;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=204422 AND `SourceId`=1 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26633;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=17127 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=1 AND `ConditionTarget`=0 AND `ConditionValue1`=80695;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=17127 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=24913;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=-472897 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=3;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=42870 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26362;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=42870 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26775;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5840 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=27 AND `ConditionTarget`=0 AND `ConditionValue1`=46;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5840 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=29 AND `ConditionTarget`=0 AND `ConditionValue1`=47332;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5840 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=27983;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5856 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=27 AND `ConditionTarget`=0 AND `ConditionValue1`=46;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5856 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=29 AND `ConditionTarget`=0 AND `ConditionValue1`=47280;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5856 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=27958;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5856 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=27959;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=12 AND `SourceEntry`=5840 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=38 AND `ConditionTarget`=1 AND `ConditionValue1`=25;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=12 AND `SourceEntry`=5840 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=27983;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=22 AND `SourceEntry` IN (5840,5856) AND `SourceId`=0 AND `ElseGroup`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=12 AND `SourceEntry`=5856 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=38 AND `ConditionTarget`=1 AND `ConditionValue1`=25;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=12 AND `SourceEntry`=5856 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=27959;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=239 AND `SourceEntry`=35 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26697;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=239 AND `SourceEntry`=312 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26697;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=239 AND `SourceEntry`=1578 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26697;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=427 AND `SourceEntry`=35 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26703;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=427 AND `SourceEntry`=312 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26703;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=427 AND `SourceEntry`=1578 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=26703;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=429 AND `SourceEntry` IN (246,1443,5615) AND `SourceId`=0 AND `ElseGroup`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=429 AND `SourceEntry`=75 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=47 AND `ConditionTarget`=0 AND `ConditionValue1`=27857;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,204422,1,0,47,0,26633,8,0,0,'Swabbie''s Mop - only with quest 26633 in progress'),
(22,1,204422,1,0,1,0,81349,0,0,1,'Swabbie''s Mop - not while the player already has a mop'),
(22,1,43511,0,0,1,0,81349,0,0,0,'Deck Stain - only for players with the mop (81349)'),
(15,12723,0,0,0,47,0,26633,8,0,0,'Duncan swabs the deck - quest 26633 in progress'),
(15,737,0,0,0,47,0,26697,8,0,0,'Kebok - wind rider - quest 26697 in progress'),
(15,737,1,0,0,47,0,26703,8,0,0,'Kebok - another wind rider - quest 26703 in progress'),
(26,239,35,0,0,47,0,26697,10,0,0,'Phase 239: Brashtide fleet while quest 26697 is in the log'),
(26,427,35,0,0,47,0,26703,10,0,0,'Phase 427: ship of Firallon while quest 26703 is in the log'),
(26,239,312,0,0,47,0,26697,10,0,0,'Phase 239: Brashtide fleet while quest 26697 is in the log'),
(26,427,312,0,0,47,0,26703,10,0,0,'Phase 427: ship of Firallon while quest 26703 is in the log'),
(26,239,1578,0,0,47,0,26697,10,0,0,'Phase 239: Brashtide fleet while quest 26697 is in the log'),
(26,427,1578,0,0,47,0,26703,10,0,0,'Phase 427: ship of Firallon while quest 26703 is in the log'),
(13,7,81885,0,0,31,0,3,43717,0,0,'Handbomb hits Brashtide Crewman'),
(13,7,81885,0,1,31,0,3,43790,0,0,'Handbomb hits Brashtide Attack Boat'),
(15,11661,0,0,0,47,0,26359,8,0,0,'Priestess Hu''rala - Mind Vision - quest 26359'),
(15,11661,1,0,0,47,0,26362,8,0,0,'Priestess Hu''rala - Mind Control - quest 26362'),
(15,11785,0,0,0,47,0,26773,8,0,0,'Priestess Thaalia - Mind Vision - quest 26773'),
(15,11785,1,0,0,47,0,26775,8,0,0,'Priestess Thaalia - Mind Control - quest 26775'),
(22,1,42840,0,0,47,0,26362,8,0,0,'Hatchling cage - quest 26362 in progress'),
(22,1,42840,0,0,1,0,79975,0,0,1,'Hatchling cage - not while in control of a hatchling'),
(22,1,42840,0,1,47,0,26775,8,0,0,'Hatchling cage - quest 26775 in progress'),
(22,1,42840,0,1,1,0,79975,0,0,1,'Hatchling cage - not while in control of a hatchling'),
(22,3,-472897,0,0,31,0,3,42870,0,0,'Gate of Zul''Gurub - only a hatchling with a rider (42870)'),
(22,4,42870,0,0,47,0,26362,10,0,0,'Hatchling - its player has quest 26362'),
(22,5,42870,0,0,47,0,26775,10,0,0,'Hatchling - its player has quest 26775'),
(18,46707,87027,0,0,47,0,27789,8,0,0,'Blam Turret - quest 27789 in progress'),
(15,5967,1,0,0,47,0,28052,8,0,0,'Lanie Reed - flight into the Cauldron - quest 28052'),
(15,5968,1,0,0,47,0,28052,8,0,0,'Grisha - flight into the Cauldron - quest 28052'),
(15,1285,0,0,1,9,0,27984,0,0,0,'Zamael Lunthistle - tale - quest 27984 taken'),
(15,11613,0,0,0,47,0,26160,8,0,0,'Kasim Sharim - blood ritual - quest 26160'),
(15,11613,1,0,0,47,0,26170,8,0,0,'Kasim Sharim - amulet ritual - quest 26170'),
(15,820,0,0,0,47,0,25686,8,0,0,'Bloodmage Lynnore - blood ritual - quest 25686'),
(15,820,1,0,0,47,0,25700,8,0,0,'Bloodmage Lynnore - amulet ritual - quest 25700'),
(22,1,-472912,0,0,47,0,25707,8,0,0,'Forbidden Sea - quest 25707 in progress'),
(22,1,-472912,0,0,29,0,41403,60,0,0,'Forbidden Sea - the crate is with the player'),
(13,1,87293,0,0,31,0,3,46881,0,0,'Flag for the fallen - only on Fallen Marshtide Footman'),
(13,1,87296,0,0,31,0,3,46882,0,0,'Flag for the fallen - only on Fallen Stonard Warrior'),
(26,429,75,0,0,47,0,27857,8,0,0,'Phase 429: Marshtide Invaders in Stonard while quest 27857 is in progress'),
(26,429,246,0,0,47,0,28052,8,0,0,'Phase 429: Cauldron Defenders while quest 28052 is in progress'),
(26,429,1443,0,0,47,0,28052,8,0,0,'Phase 429: Cauldron Defenders while quest 28052 is in progress'),
(26,429,5615,0,0,47,0,28052,8,0,0,'Phase 429: Cauldron Defenders while quest 28052 is in progress'),
(15,12099,0,0,0,47,0,27600,8,0,0,'Lil'' Crazy Jerry - to the ship - quest 27600'),
(18,43562,46598,0,0,47,0,26647,8,0,0,'Ol'' Blasty - quest 26647 in progress'),
(13,3,81540,0,0,31,0,3,43560,0,0,'Cannonball of Ol'' Blasty - only Smilin'' Timmy Sticks'),
(15,11748,0,0,0,47,0,26649,8,0,0,'Bloodsail Oarsman - to the boat - quest 26649'),
(15,11748,1,0,0,47,0,26649,8,0,0,'Bloodsail Oarsman - to the boat - quest 26649'),
(13,1,81507,0,0,31,0,3,43596,0,0,'Cannonball from the attack boat - only Venture Co. Oil Workers'),
(15,11755,0,0,0,47,0,26664,8,0,0,'Bloodsail Corsair - accuse - quest 26664'),
(13,1,77250,0,0,31,0,4,0,0,0,'Credit of the Altar of Storms - players only'),
(22,1,17127,0,0,1,0,80695,0,0,0,'Remember the Light - not when the scene plays already'),
(22,2,17127,0,0,47,0,24913,8,0,0,'Remember the Light again - quest 24913 in progress'),
(22,2,17127,0,0,1,0,80695,0,0,0,'Remember the Light again - not while the scene plays'),
(22,11,5856,0,0,47,0,27959,1,0,0,'Lunk comes - quest 27959 not taken yet'),
(22,11,5856,0,0,27,0,46,3,0,0,'Lunk comes - player has the level for quest 27959'),
(22,11,5856,0,0,29,0,47280,60,0,1,'Lunk comes - he is not there already'),
(22,11,5856,0,0,47,0,27958,74,0,0,'Lunk comes - player hunts these spiders for quest 27958'),
(22,12,5856,0,0,47,0,27959,8,0,0,'Glassweb Spider weakened - quest 27959 in progress'),
(22,22,5856,0,0,47,0,27958,8,0,0,'Glassweb Venom from Lunk - quest 27958 in progress'),
(22,22,5840,0,0,47,0,27977,8,0,0,'Smithing Tuyere from Lunk - quest 27977 in progress'),
(22,22,5840,0,0,2,0,18959,1,0,1,'Smithing Tuyere from Lunk - player has none yet'),
(22,11,5840,0,0,47,0,27983,1,0,0,'Lunk comes - quest 27983 not taken yet'),
(22,11,5840,0,0,27,0,46,3,0,0,'Lunk comes - player has the level for quest 27983'),
(22,11,5840,0,0,29,0,47332,60,0,1,'Lunk comes - he is not there already'),
(22,12,5840,0,0,47,0,27983,8,0,0,'Dark Iron Steamsmith weakened - quest 27983 in progress');
