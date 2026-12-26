-- Quest objectives that no player could finish in Outland, Northrend, Mount Hyjal, Deepholm and Uldum (zone quest achievements)
-- creature guids 471950-472099, gameobject guids 472120-472179, waypoint_data ids 235600-235699. Can be applied again. Runs after 2026_12_26_15_world.sql and 2026_12_26_19 to 2026_12_26_22.

-- ---------------------------------------------------------------------------------------------------------------------
-- Game event 56 "Arena Season 4" (never active) held 142 ordinary creatures: the rows are left over from old guids, none of them is an arena vendor.
-- So these people and helpers were never in the world: Dizzy Dina 21824 (quests 10620, 10671, Blade's Edge 1193), Vindicator Aluumen 21822 (10619, 10816, Shadowmoon 1195), Sanoru 21826 and Zandras 21827
-- (10622, 10628, 10575, 10586 and all behind them, 1195), the Clerics of Karabor, Ironspine Chompers (Terokkar), Silkwings and gun targets at Toshley's Station, the bunnies of Vim'gol's Circle and the
-- nether drake eggs (Blade's Edge), six Horde Siege Tanks (11652, Borean Tundra 1358) and the revenants of the Halls of Lightning.
DELETE FROM `game_event_creature` WHERE `eventEntry`=56 AND `guid` BETWEEN 76278 AND 76424;

-- Spell focus objects. Several quest items only work beside an object of type 8 that stood nowhere, so the use was refused. Display 1287 is not in the client data any more
-- (the server does not load such an object), so those templates get no display.
UPDATE `gameobject_template` SET `displayId`=0 WHERE `entry` IN (183122, 183123, 184143, 185122, 185139) AND `displayId`=1287;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 472120 AND 472128;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
-- Blade's Edge Mountains (1193), 10742 (Horde) and 10806 (Alliance) Showdown: the horn of Rexxar and the signet of Sablemane need the focus 1453 at the Altar of Goc (object 185309 at the same place)
(472120,185323,530,3522,3831,1,1,169,0,-1,3740.79,5367.05,-8.12109,0,0,0,0,1,180,255,1),
-- Hellfire Peninsula (1271 Horde), 10087 Burn It Up... For the Horde!: focus 1398 at both Alliance cannons, where the credit creatures 18849 and 19008 already wait for the torch
(472121,183122,530,3483,3483,1,1,169,0,-1,-299.5,2407.9,61.3,0,0,0,0,1,180,255,1),
(472122,185122,530,3483,3483,1,1,169,0,-1,-352.5,2713.5,45.3,0,0,0,0,1,180,255,1),
-- Hellfire Peninsula (1189 Alliance), 10078 Laying Waste to the Unwanted: focus 1399 at the four Horde blade throwers (credit creatures 18818, 21237, 19009, 21236)
(472123,183123,530,3483,3483,1,1,169,0,-1,-160.5,2518.8,59.9,0,0,0,0,1,180,255,1),
(472124,183123,530,3483,3483,1,1,169,0,-1,-160.3,2663.6,62.3,0,0,0,0,1,180,255,1),
(472125,183123,530,3483,3483,1,1,169,0,-1,-183.948,2773.39,49.1984,0,0,0,0,1,180,255,1),
(472126,183123,530,3483,3483,1,1,169,0,-1,-168.9,2820.4,43.1,0,0,0,0,1,180,255,1),
-- Netherstorm (1194), 10173 The Archmage's Staff: focus 1413 at the brazier in the middle of the Ruins of Farahlon's southern neighbour Arklon (quest marker 2768 3213), event 13008 then brings Ekkorash
(472127,184143,530,3523,3726,1,1,169,0,-1,2768,3213,150.7,0,0,0,0,1,180,255,1),
-- Terokkar Forest (1272), 10791 Welcoming the Wolf Spirit: focus 1442 at the candles left of Malukaz (18384), event 12650 then shows the wolf spirit and gives the credit after 43 s
(472128,185139,530,3519,3679,1,1,169,0,-1,-2673.7,4376.2,35.98,0,0,0,0,1,180,255,1);

-- Netherstorm (1194), 10409 Deathblow to the Legion (Aldor): the quest waits for an event, but the death of Socrethar gave it only to the quest of the Scryers (10507, a plain kill).
DELETE FROM `smart_scripts` WHERE `entryorguid`=20132 AND `source_type`=0 AND `id`=5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20132,0,5,0,6,0,100,512,0,0,0,0,26,10409,0,0,0,0,0,7,0,0,0,0,0,0,0,'Socrethar - On Just Died - Group Event Happens ''Deathblow to the Legion''');

-- Zangarmarsh (1190), 9718 As the Crow Flies (needed for 9720): the flight has only one event (11225) at its last node, and the server never fires the event of a last node.
-- The original credit spell 31777 (server side) is cast now when the crow shape 31746 ends: Ysiel takes it away on landing (existing row, but not while the player still flies past her at the start), otherwise it runs out 10 s after landing.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=-31746;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(-31746,31777,0,'Stormcrow Shape removed - quest credit ''As the Crow Flies''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=17841 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,17841,0,0,1,0,31746,0,0,0,0,0,'','Ysiel Windsinger - only for players with Stormcrow Shape'),
(22,1,17841,0,0,21,0,256,0,0,1,0,0,'','Ysiel Windsinger - and only when the player is not in flight');

-- Blade's Edge Mountains (1193), 10911 Fire At Will!: the fel cannons (22443) could be possessed with the ammunition, but their shot 39221 needs a Warp-Gate Shield (23116) as target and none was in the world.
-- One shield in front of each warp-gate now; the seventh shot (text of the spell) destroys it, gives the credit to the players at the cannon and lets the gate burn for a minute.
-- The control of that cannon ends then: the player can have only one, and the first one would stay his as long as he is far away at the other gate. No imps come out of the gates (simplification). The shields are placed 5 yards in front of the gates (range 50 of the shot).
DELETE FROM `creature` WHERE `guid` BETWEEN 471950 AND 471951;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`curhealth`,`MovementType`,`unit_flags`) VALUES
(471950,23116,530,3522,3831,1,1,169,0,-1,2193,5478.7,157,0,60,1,0,33554432),
(471951,23116,530,3522,3831,1,1,169,0,-1,1975,5317,160,3.14159,60,1,0,33554432);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (22357,23093,23096,23097,23098,23099,23100,23116) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (-471950,-471951) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-471950,0,0,0,8,0,100,0,39221,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Warp-Gate Shield (North) - On Spellhit ''Artillery on the Warp-Gate'' - Count the shot'),
(-471950,0,1,2,77,0,100,0,1,7,0,0,33,22503,0,0,0,0,0,18,100,0,0,0,0,0,0,'Warp-Gate Shield (North) - On the seventh shot - Quest Credit ''Fire At Will!'''),
(-471950,0,2,3,61,0,100,0,0,0,0,0,50,185319,60,0,0,0,0,8,0,0,0,2188.7,5477.1,155.2,0,'Warp-Gate Shield (North) - On the seventh shot - Summon Warp-Gate Big Fire'),
(-471950,0,3,4,61,0,100,0,0,0,0,0,50,185318,60,0,0,0,0,8,0,0,0,2188.7,5477.1,155.2,0,'Warp-Gate Shield (North) - On the seventh shot - Summon Warp-Gate Smoke'),
(-471950,0,4,0,61,0,100,0,0,0,0,0,67,1,1000,1000,0,0,0,1,0,0,0,0,0,0,0,'Warp-Gate Shield (North) - On the seventh shot - Create Timed Event 1'),
(-471950,0,5,6,59,0,100,0,1,0,0,0,28,39219,0,0,0,0,0,19,22443,60,0,0,0,0,0,'Warp-Gate Shield (North) - On Timed Event 1 - The cannon is free again'),
(-471950,0,6,0,61,0,100,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warp-Gate Shield (North) - On Timed Event 1 - Die'),
(-471951,0,0,0,8,0,100,0,39221,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Warp-Gate Shield (South) - On Spellhit ''Artillery on the Warp-Gate'' - Count the shot'),
(-471951,0,1,2,77,0,100,0,1,7,0,0,33,22504,0,0,0,0,0,18,100,0,0,0,0,0,0,'Warp-Gate Shield (South) - On the seventh shot - Quest Credit ''Fire At Will!'''),
(-471951,0,2,3,61,0,100,0,0,0,0,0,50,185319,60,0,0,0,0,8,0,0,0,1981,5316.5,157,0,'Warp-Gate Shield (South) - On the seventh shot - Summon Warp-Gate Big Fire'),
(-471951,0,3,4,61,0,100,0,0,0,0,0,50,185318,60,0,0,0,0,8,0,0,0,1981,5316.5,157,0,'Warp-Gate Shield (South) - On the seventh shot - Summon Warp-Gate Smoke'),
(-471951,0,4,0,61,0,100,0,0,0,0,0,67,1,1000,1000,0,0,0,1,0,0,0,0,0,0,0,'Warp-Gate Shield (South) - On the seventh shot - Create Timed Event 1'),
(-471951,0,5,6,59,0,100,0,1,0,0,0,28,39219,0,0,0,0,0,19,22443,60,0,0,0,0,0,'Warp-Gate Shield (South) - On Timed Event 1 - The cannon is free again'),
(-471951,0,6,0,61,0,100,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warp-Gate Shield (South) - On Timed Event 1 - Die');

-- Shadowmoon Valley (1195), 11089 The Soul Cannon of Reth'hedron: the Flawless Arcane Essence (32822) is only on the Flawless Arcane Elemental 23100, which nothing summoned. Sar'this (23093, Lake Jorune) has the gossip option already.
-- His ritual after the original: he walks from place to place at the lake and calls the acolytes of air, water, earth and fire one after the other, each when the last one is dead, then the arcane elemental, to which he gives his life.
-- The five places are estimated (existing triggers and the shrine near him). Whole ritual again after 10 minutes without an end.
DELETE FROM `creature_text` WHERE `CreatureID` IN (23093,23100);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(23093,0,0,'So my blood was not a sufficient payment, eh? Fine, let us recover your arcane essence. After this, I owe Balthas nothing.',12,0,100,0,0,0,20913,0,'Sar''this'),
(23093,1,0,'%s places a fetish at the ritual pile.',16,0,100,0,0,0,20914,0,'Sar''this'),
(23093,2,0,'The process is arduous. We must first summon forth acolytes of the elements. You must then destroy these acolytes so that my minions can make preparations.',12,0,100,0,0,0,20915,0,'Sar''this'),
(23093,3,0,'Well done!  Let''s continue.',12,0,100,0,0,0,20916,0,'Sar''this'),
(23093,4,0,'Prepare yourself! The acolyte of water is soon to come...',12,0,100,0,0,0,20917,0,'Sar''this'),
(23093,5,0,'Come forth, acolyte of earth!',12,0,100,0,0,0,20918,0,'Sar''this'),
(23093,6,0,'Fire, show yourself!',12,0,100,0,0,0,20919,0,'Sar''this'),
(23093,7,0,'Now we call forth the arcane acolyte.',12,0,100,0,0,0,20920,0,'Sar''this'),
(23093,8,0,'It is yours my Lord!',12,0,100,0,0,0,20971,0,'Sar''this'),
(23100,0,0,'I require your life essence to maintain my existence in this realm.',12,0,100,0,0,0,20970,0,'Flawless Arcane Elemental');
DELETE FROM `smart_scripts` WHERE (`entryorguid`=23093 AND `source_type`=0) OR (`entryorguid` BETWEEN 2309300 AND 2309309 AND `source_type`=9) OR (`entryorguid` BETWEEN 23096 AND 23100 AND `source_type`=0);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23093,0,0,1,62,0,100,0,8725,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Sar''this - On Gossip Option 0 Selected - Close Gossip'),
(23093,0,1,2,61,0,100,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(23093,0,2,3,61,0,100,0,0,0,0,0,67,2,600000,600000,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - On Gossip Option 0 Selected - Ritual ends without success after 10 minutes'),
(23093,0,3,0,61,0,100,0,0,0,0,0,80,2309300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - On Gossip Option 0 Selected - Run Script'),
(23093,0,4,0,59,0,100,0,2,0,0,0,41,0,5,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - On Timed Event 2 - Despawn, back after 5 s'),
(23093,0,5,0,11,0,100,0,0,0,0,0,81,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - On Respawn - Add Npc Flag Gossip'),
(23093,0,6,0,34,0,100,0,8,1,0,0,80,2309301,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - At ritual place 1 - Run Script (Air)'),
(23093,0,7,0,34,0,100,0,8,2,0,0,80,2309302,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - At ritual place 2 - Run Script (Water)'),
(23093,0,8,0,34,0,100,0,8,3,0,0,80,2309303,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - At ritual place 3 - Run Script (Earth)'),
(23093,0,9,0,34,0,100,0,8,4,0,0,80,2309304,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - At ritual place 4 - Run Script (Fire)'),
(23093,0,10,0,34,0,100,0,8,5,0,0,80,2309305,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - At ritual place 5 - Run Script (Arcane)'),
(23093,0,11,0,38,0,100,0,1,1,0,0,80,2309306,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - On acolyte 1 dead - Run Script (go on)'),
(23093,0,12,0,38,0,100,0,1,2,0,0,80,2309307,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - On acolyte 2 dead - Run Script (go on)'),
(23093,0,13,0,38,0,100,0,1,3,0,0,80,2309308,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - On acolyte 3 dead - Run Script (go on)'),
(23093,0,14,0,38,0,100,0,1,4,0,0,80,2309309,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - On acolyte 4 dead - Run Script (go on)'),
(2309300,9,0,0,0,0,100,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 0'),
(2309300,9,1,0,0,0,100,0,6000,6000,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 1'),
(2309300,9,2,0,0,0,100,0,3000,3000,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 2'),
(2309300,9,3,0,0,0,100,0,7000,7000,0,0,69,1,0,0,0,0,0,8,0,0,0,-2482.2,4661.7,161.5,0,'Sar''this - Script - Move to ritual place 1'),
(2309301,9,0,0,0,0,100,0,3000,3000,0,0,12,23096,4,300000,0,0,0,8,0,0,0,-2479.2,4661.7,162.0,3.1,'Sar''this - Script - Summon Acolyte of Air'),
(2309302,9,0,0,0,0,100,0,500,500,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 4'),
(2309302,9,1,0,0,0,100,0,3000,3000,0,0,12,23097,4,300000,0,0,0,8,0,0,0,-2440.7,4634.1,158.8,3.1,'Sar''this - Script - Summon Acolyte of Water'),
(2309303,9,0,0,0,0,100,0,500,500,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 5'),
(2309303,9,1,0,0,0,100,0,3000,3000,0,0,12,23098,4,300000,0,0,0,8,0,0,0,-2425,4655,161.1,3.1,'Sar''this - Script - Summon Acolyte of Earth'),
(2309304,9,0,0,0,0,100,0,500,500,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 6'),
(2309304,9,1,0,0,0,100,0,3000,3000,0,0,12,23099,4,300000,0,0,0,8,0,0,0,-2463.9,4700,156.3,3.1,'Sar''this - Script - Summon Acolyte of Fire'),
(2309305,9,0,0,0,0,100,0,500,500,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 7'),
(2309305,9,1,0,0,0,100,0,3000,3000,0,0,12,23100,4,300000,0,0,0,8,0,0,0,-2479.2,4661.7,162.0,3.1,'Sar''this - Script - Summon Flawless Arcane Elemental'),
(2309305,9,2,0,0,0,100,0,6000,6000,0,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 8'),
(2309305,9,3,0,0,0,100,0,4000,4000,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Die for the elemental'),
(2309306,9,0,0,0,0,100,0,2000,2000,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 3'),
(2309306,9,1,0,0,0,100,0,3000,3000,0,0,69,2,0,0,0,0,0,8,0,0,0,-2443.7,4634.1,158.3,0,'Sar''this - Script - Move to ritual place 2'),
(2309307,9,0,0,0,0,100,0,2000,2000,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 3'),
(2309307,9,1,0,0,0,100,0,3000,3000,0,0,69,3,0,0,0,0,0,8,0,0,0,-2428,4655,160.6,0,'Sar''this - Script - Move to ritual place 3'),
(2309308,9,0,0,0,0,100,0,2000,2000,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 3'),
(2309308,9,1,0,0,0,100,0,3000,3000,0,0,69,4,0,0,0,0,0,8,0,0,0,-2466.9,4700,155.8,0,'Sar''this - Script - Move to ritual place 4'),
(2309309,9,0,0,0,0,100,0,2000,2000,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sar''this - Script - Say Line 3'),
(2309309,9,1,0,0,0,100,0,3000,3000,0,0,69,5,0,0,0,0,0,8,0,0,0,-2482.2,4661.7,161.5,0,'Sar''this - Script - Move to ritual place 5'),
(23096,0,0,0,6,0,100,0,0,0,0,0,45,1,1,0,0,0,0,19,23093,100,0,0,0,0,0,'Acolyte of Air - On Just Died - Set Data 1 1 on Sar''this'),
(23097,0,0,0,6,0,100,0,0,0,0,0,45,1,2,0,0,0,0,19,23093,100,0,0,0,0,0,'Acolyte of Water - On Just Died - Set Data 1 2 on Sar''this'),
(23098,0,0,0,6,0,100,0,0,0,0,0,45,1,3,0,0,0,0,19,23093,100,0,0,0,0,0,'Acolyte of Earth - On Just Died - Set Data 1 3 on Sar''this'),
(23099,0,0,0,6,0,100,0,0,0,0,0,45,1,4,0,0,0,0,19,23093,100,0,0,0,0,0,'Acolyte of Fire - On Just Died - Set Data 1 4 on Sar''this'),
(23100,0,0,0,54,0,100,0,0,0,0,0,1,0,1000,0,0,0,0,1,0,0,0,0,0,0,0,'Flawless Arcane Elemental - On Just Summoned - Say Line 0');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=8725;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,8725,0,0,0,9,0,11089,0,0,0,0,0,'','Sar''this - show the option only while quest 11089 is active'),
(15,8725,0,0,0,2,0,32822,1,0,1,0,0,'','Sar''this - and the player has no Flawless Arcane Essence');

-- Shadowmoon Valley (1195), 11090 Subdue the Subduer: Reth'hedron (22357, Twilight Ridge in Nagrand) never fled, so the quest event 41340 was never cast. Drained by the soul cannon (or hurt) to 10% he stops fighting,
-- walks to the Twilight Portal (place of the quest marker), gives the event to all enemies within 200 yards and is gone. He cannot be killed: he has only 150000 health, so a single hit of a level 85 player
-- could jump over the last 10% and nobody would get the event. He is back after 5 minutes instead of 70 (estimate, one player at a time can do the quest).
UPDATE `creature` SET `spawntimesecs`=300 WHERE `guid`=86754 AND `id`=22357;
UPDATE `smart_scripts` SET `event_phase_mask`=1 WHERE `entryorguid`=22357 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=22357 AND `source_type`=0 AND `id` BETWEEN 3 AND 12;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22357,0,3,0,4,0,100,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - On Aggro - Set Event Phase 1'),
(22357,0,4,5,2,1,100,1,0,10,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - Between 0-10% Health - Set Event Phase 2 (No Repeat)'),
(22357,0,5,6,61,0,100,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - Between 0-10% Health - Set Reactstate Passive (No Repeat)'),
(22357,0,6,7,61,0,100,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - Between 0-10% Health - Disable Combat Movement (No Repeat)'),
(22357,0,7,8,61,0,100,0,0,0,0,0,92,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - Between 0-10% Health - Interrupt his spell (No Repeat)'),
(22357,0,8,0,61,0,100,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-1477,9711,200.7,0,'Reth''hedron the Subduer - Between 0-10% Health - Move to the Twilight Portal (No Repeat)'),
(22357,0,9,10,34,0,100,0,8,1,0,0,11,41340,2,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - On Reached Point 1 - Cast ''Rethhedron Quest Complete'''),
(22357,0,10,0,61,0,100,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - On Reached Point 1 - Despawn In 1000 ms'),
(22357,0,11,12,25,0,100,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - On Reset - Set Reactstate Aggressive'),
(22357,0,12,0,61,0,100,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - On Reset - Set Invincibility Hp 1');

-- Shadowmoon Valley (1195), 10540 The Cipher of Damnation - Ar'tor's Charge: the spawn nodes 21334 noticed the Spirit Hunter only out of combat, but he comes in combat with the demons around and drew the nodes into it, and the server-side spell 36616
-- that should bring Veneratus has a summon effect number of an old client version (41, now a jump). So Veneratus never came. The node notices the hunter always now and summons Veneratus (20427) itself.
UPDATE `smart_scripts` SET `event_type`=60, `comment`='Veneratus Spawn Node - Every 2 s - Set Data to Spirit Hunter' WHERE `entryorguid`=21334 AND `source_type`=0 AND `id`=0;
UPDATE `smart_scripts` SET `action_type`=12, `action_param1`=20427, `action_param2`=4, `action_param3`=180000, `comment`='Veneratus Spawn Node - On Data Set 1 1 - Summon Veneratus the Many' WHERE `entryorguid`=21334 AND `source_type`=0 AND `id`=1;

-- Blade's Edge Mountains (1193), 11022 Speak with Mog'dorg: the Bladespire Supplicants (23053) that kneel for a minute after quest 11000 had no quest giver flag. 11009 Ogre Heaven follows quest 11000 directly in the original (11022 is optional), here it waited for 11022.
UPDATE `smart_scripts` SET `action_param1`=2, `comment`='Bladespire Supplicant - On Just Summoned - Set NPC Flag Questgiver' WHERE `entryorguid`=23053 AND `source_type`=0 AND `id`=2 AND `action_type`=81;
UPDATE `quest_template_addon` SET `PrevQuestID`=11000 WHERE `ID` IN (11009,11022);

-- Blade's Edge Mountains (1193), 11000 Into the Soulgrinder: Skulloc Soulgrinder (22910) came out of the ritual and attacked, but he kept the flag immune to players (0x100), so nobody could hit him and the soul 32383 was never won.
UPDATE `smart_scripts` SET `action_param1`=33554688, `comment`='Skulloc Soulgrinder - On Script - Remove Flags Not Selectable & Immune To Players' WHERE `entryorguid`=2291000 AND `source_type`=9 AND `id`=0 AND `action_type`=19;

-- ---------------------------------------------------------------------------------------------------------------------
-- Dragonblight (1359 Horde, 35 Alliance), 12017 Meat on the Hook: the bait (item 35838, spell 47159) at the fishing hook 188370 calls Tu'u'gwar (26510, existing event script 17567), but he was immune to players and did nothing.
-- He can be attacked now and attacks the person who baited him.
UPDATE `creature_template` SET `unit_flags`=`unit_flags` & ~768, `AIName`='SmartAI' WHERE `entry`=26510 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=26510 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(26510,0,0,0,54,0,100,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Tu''u''gwar - On Just Summoned - Start Attacking Invoker');

-- ---------------------------------------------------------------------------------------------------------------------
-- Mount Hyjal (4870), 25499 Agility Training: Run Like Hell!: nothing started the training. The aura 75397 (summons the Blazing Trainer 40434 and gives the credit 40440 after 60 seconds) is cast when the quest is accepted.
UPDATE `quest_template_addon` SET `SourceSpellID`=75397 WHERE `ID`=25499;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39601,40434) AND `ScriptName`='';
DELETE FROM `creature_text` WHERE `CreatureID` IN (39601,40434);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(40434,0,0,'Run away from the Blazing Trainer!',42,0,100,0,0,0,40417,0,'Blazing Trainer'),
(39601,0,0,'Do dogs bark?',42,0,100,0,0,0,39565,0,'Orb of Ascension - the answer is yes'),
(39601,0,1,'Is vinegar sour?',42,0,100,0,0,0,39566,0,'Orb of Ascension - the answer is yes'),
(39601,0,2,'Is fire hot?',42,0,100,0,0,0,39567,0,'Orb of Ascension - the answer is yes'),
(39601,0,3,'Are the oceans filled with water?',42,0,100,0,0,0,39568,0,'Orb of Ascension - the answer is yes'),
(39601,0,4,'Does Cho''Gall lead the Twilight''s Hammer?',42,0,100,0,0,0,39577,0,'Orb of Ascension - the answer is yes'),
(39601,0,5,'Does our cult serve the Old Gods?',42,0,100,0,0,0,39578,0,'Orb of Ascension - the answer is yes'),
(39601,0,6,'Is blood red?',42,0,100,0,0,0,50503,0,'Orb of Ascension - the answer is yes'),
(39601,0,7,'Do wolves howl?',42,0,100,0,0,0,50504,0,'Orb of Ascension - the answer is yes'),
(39601,0,8,'Do murderers kill?',42,0,100,0,0,0,50507,0,'Orb of Ascension - the answer is yes'),
(39601,0,9,'Do maggots feast on corpses?',42,0,100,0,0,0,50511,0,'Orb of Ascension - the answer is yes'),
(39601,1,0,'Are slaves free?',42,0,100,0,0,0,39569,0,'Orb of Ascension - the answer is no'),
(39601,1,1,'Are deserts lush?',42,0,100,0,0,0,39570,0,'Orb of Ascension - the answer is no'),
(39601,1,2,'Do liars speak the truth?',42,0,100,0,0,0,39571,0,'Orb of Ascension - the answer is no'),
(39601,1,3,'Do rivers flow upstream?',42,0,100,0,0,0,39575,0,'Orb of Ascension - the answer is no'),
(39601,1,4,'Do giants tread lightly?',42,0,100,0,0,0,50532,0,'Orb of Ascension - the answer is no'),
(39601,1,5,'Does fire consume stone?',42,0,100,0,0,0,50539,0,'Orb of Ascension - the answer is no'),
(39601,1,6,'Do rocks float on water?',42,0,100,0,0,0,50544,0,'Orb of Ascension - the answer is no'),
(39601,1,7,'Is ice hot?',42,0,100,0,0,0,50547,0,'Orb of Ascension - the answer is no');
-- 25299 Mental Training: Speaking the Truth to Power: the orb 39601 of the item 52828 stood there and asked nothing. It asks every 8 seconds now (all 18 texts of its question list) and puts the matching aura on the player:
-- 74008 = the answer is yes, 74009 = no; the two buttons of the item then give the credit 39824 or hurt. The answer takes the aura away, so that every question counts once.
-- The training ends (orb gone) with the third button 76643, when the quest is complete or when the player leaves Hyjal.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (74010,74011,74012,74013,76643,-73984);
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(74010,-74008,0,'Mental Training - right answer yes ends the question'),
(74011,-74009,0,'Mental Training - wrong answer yes ends the question'),
(74012,-74009,0,'Mental Training - right answer no ends the question'),
(74013,-74008,0,'Mental Training - wrong answer no ends the question'),
(76643,-73984,0,'Dismiss Orb of Ascension - end of Mental Training'),
(-73984,76643,0,'Mental Training removed - dismiss the orb');
DELETE FROM `spell_area` WHERE `spell`=73984;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(73984,616,25299,0,0,0,2,2,8,0);
-- The core lets triggered spells ignore the aura that the answer spells need on the caster, so every answer was right. As conditions they are checked.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry` IN (74010,74011,74012,74013);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,74010,0,0,1,0,74008,0,0,0,0,0,'','Mental Training - answer spell only with the aura of the question'),
(17,0,74011,0,0,1,0,74009,0,0,0,0,0,'','Mental Training - answer spell only with the aura of the question'),
(17,0,74012,0,0,1,0,74009,0,0,0,0,0,'','Mental Training - answer spell only with the aura of the question'),
(17,0,74013,0,0,1,0,74008,0,0,0,0,0,'','Mental Training - answer spell only with the aura of the question');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=76643;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,76643,0,0,31,0,3,39601,0,0,0,0,'','Dismiss Orb of Ascension - target the orb'),
(13,1,76643,0,0,33,0,1,5,0,0,0,0,'','Dismiss Orb of Ascension - only the own orb');
DELETE FROM `smart_scripts` WHERE (`entryorguid` IN (39601,40434) AND `source_type`=0) OR (`entryorguid` IN (3960100,3960101) AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(40434,0,0,1,54,0,100,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Blazing Trainer - On Just Summoned - Say Line 0'),
(40434,0,1,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Blazing Trainer - On Just Summoned - Start Attacking'),
(39601,0,0,0,60,0,100,0,3000,3000,8000,8000,87,3960100,3960101,0,0,0,0,1,0,0,0,0,0,0,0,'Orb of Ascension - Every 8 s - Run Random Script (question)'),
(39601,0,1,0,8,0,100,0,76643,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orb of Ascension - On Spellhit ''Dismiss Orb of Ascension'' - Despawn'),
(3960100,9,0,0,0,0,100,0,0,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,'Orb of Ascension - Script - Ask a question with the answer yes'),
(3960100,9,1,0,0,0,100,0,0,0,0,0,11,74008,2,0,0,0,0,23,0,0,0,0,0,0,0,'Orb of Ascension - Script - Cast ''Answer the question!'''),
(3960101,9,0,0,0,0,100,0,0,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,'Orb of Ascension - Script - Ask a question with the answer no'),
(3960101,9,1,0,0,0,100,0,0,0,0,0,11,74009,2,0,0,0,0,23,0,0,0,0,0,0,0,'Orb of Ascension - Script - Cast ''Answer the question''');

-- ---------------------------------------------------------------------------------------------------------------------
-- Uldum (4872), 27778 Hacking the Wibson: the Wibson Mainframe (46715, a vehicle) could not be used. With the Maintenance Axe from the tools beside it the player climbs on it, hacks for 8 seconds, gets the credit 47028 and is set down again.
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216, `AIName`='SmartAI' WHERE `entry`=46715 AND `ScriptName`='';
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=46715;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (46715,46598,1,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=46715;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,46715,46598,0,0,9,0,27778,0,0,0,0,0,'','Wibson Mainframe - only during Hacking the Wibson'),
(18,46715,46598,0,0,2,0,62621,1,0,0,0,0,'','Wibson Mainframe - only with the Maintenance Axe');
DELETE FROM `smart_scripts` WHERE `entryorguid`=46715 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46715,0,0,1,27,0,100,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Wibson Mainframe - On Passenger Boarded - Store Target'),
(46715,0,1,0,61,0,100,0,0,0,0,0,67,1,8000,8000,0,0,0,1,0,0,0,0,0,0,0,'Wibson Mainframe - On Passenger Boarded - Create Timed Event 1'),
(46715,0,2,3,59,0,100,0,1,0,0,0,33,47028,0,0,0,0,0,12,1,0,0,0,0,0,0,'Wibson Mainframe - On Timed Event 1 - Quest Credit ''Hacking the Wibson'''),
(46715,0,3,0,61,0,100,0,0,0,0,0,28,46598,0,0,0,0,0,12,1,0,0,0,0,0,0,'Wibson Mainframe - On Timed Event 1 - Set the player down');

-- Uldum (4872), 28277 Salhet the Tactician (28291 behind it): the gossip option of Salhet (48237) had no type and was never shown, and nothing gave the credit 48211. In the original the player looks through Salhet's eyes and commands the lions
-- with three abilities. Simple stand-in without the command bar: after the answer hyenas (48199) attack Salhet's three lions in five groups, first from the left, then from the right, at last from both sides (texts of the event);
-- the player fights beside the lions, every dead hyena counts for the players within 100 yards. 40 hyenas come for the 30 of the quest. Places of the groups are estimated.
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuId`=12408 AND `OptionID`=0;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (48168,48199,48237,48462,45586,48490,48761,49228) AND `ScriptName`='';
-- The lions do most of the killing in the original, so they hit eight times as hard, use their claws (89593) and do not die (estimates).
UPDATE `creature_template` SET `DamageModifier`=8 WHERE `entry`=48168;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12408;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12408,0,0,0,9,0,28277,0,0,0,0,0,'','Salhet - show the option only while quest 28277 is active');
DELETE FROM `creature_summon_groups` WHERE `summonerId`=48237 AND `summonerType`=0;
INSERT INTO `creature_summon_groups` (`summonerId`,`summonerType`,`groupId`,`entry`,`position_x`,`position_y`,`position_z`,`orientation`,`summonType`,`summonTime`) VALUES
(48237,0,1,48199,-10664,-1030,128,5.8,6,15000),
(48237,0,1,48199,-10668,-1024,128,5.8,6,15000),
(48237,0,1,48199,-10660,-1020,129,5.8,6,15000),
(48237,0,1,48199,-10666,-1014,128,5.8,6,15000),
(48237,0,1,48199,-10658,-1010,128.5,5.8,6,15000),
(48237,0,1,48199,-10672,-1018,129,5.8,6,15000),
(48237,0,2,48199,-10580,-1020,128,3.6,6,15000),
(48237,0,2,48199,-10574,-1014,128,3.6,6,15000),
(48237,0,2,48199,-10584,-1010,128,3.6,6,15000),
(48237,0,2,48199,-10576,-1004,127,3.6,6,15000),
(48237,0,2,48199,-10570,-1022,129,3.6,6,15000),
(48237,0,2,48199,-10586,-1000,127.5,3.6,6,15000),
(48237,0,3,48199,-10664,-1030,128,5.8,6,15000),
(48237,0,3,48199,-10668,-1024,128,5.8,6,15000),
(48237,0,3,48199,-10660,-1020,129,5.8,6,15000),
(48237,0,3,48199,-10666,-1014,128,5.8,6,15000),
(48237,0,3,48199,-10658,-1010,128.5,5.8,6,15000),
(48237,0,3,48199,-10672,-1018,129,5.8,6,15000),
(48237,0,3,48199,-10664,-1006,128,5.8,6,15000),
(48237,0,3,48199,-10656,-1002,128,5.8,6,15000),
(48237,0,3,48199,-10580,-1020,128,3.6,6,15000),
(48237,0,3,48199,-10574,-1014,128,3.6,6,15000),
(48237,0,3,48199,-10584,-1010,128,3.6,6,15000),
(48237,0,3,48199,-10576,-1004,127,3.6,6,15000),
(48237,0,3,48199,-10570,-1022,129,3.6,6,15000),
(48237,0,3,48199,-10586,-1000,127.5,3.6,6,15000),
(48237,0,3,48199,-10566,-1010,128,3.6,6,15000),
(48237,0,3,48199,-10572,-998,126,3.6,6,15000);
DELETE FROM `creature_text` WHERE `CreatureID`=48237;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(48237,0,0,'Hyenas approach from your left flank.  Engage them!',41,0,100,0,0,0,48401,0,'Salhet'),
(48237,1,0,'They approach from both sides in great numbers now!',41,0,100,0,0,0,48409,0,'Salhet');
DELETE FROM `smart_scripts` WHERE (`entryorguid` IN (48168,48199,48237) AND `source_type`=0) OR (`entryorguid`=4823700 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48237,0,0,1,62,0,100,0,12408,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Salhet - On Gossip Option 0 Selected - Close Gossip'),
(48237,0,1,2,61,0,100,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(48237,0,2,0,61,0,100,0,0,0,0,0,80,4823700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - On Gossip Option 0 Selected - Run Script'),
(4823700,9,0,0,0,0,100,0,3000,3000,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Salhet - Script - Say Line 0'),
(4823700,9,1,0,0,0,100,0,0,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 1'),
(4823700,9,2,0,0,0,100,0,20000,20000,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 2'),
(4823700,9,3,0,0,0,100,0,20000,20000,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 1'),
(4823700,9,4,0,0,0,100,0,20000,20000,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 2'),
(4823700,9,5,0,0,0,100,0,20000,20000,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Salhet - Script - Say Line 1'),
(4823700,9,6,0,0,0,100,0,0,0,0,0,107,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 3'),
(4823700,9,7,0,0,0,100,0,60000,60000,0,0,41,0,0,0,0,0,0,11,48199,150,0,0,0,0,0,'Salhet - Script - Despawn the last hyenas'),
(4823700,9,8,0,0,0,100,0,0,0,0,0,81,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Add Npc Flags Gossip and Questgiver'),
(48199,0,0,0,54,0,100,0,0,0,0,0,49,0,0,0,0,0,0,19,48168,150,0,0,0,0,0,'Bloodsnarl Scavenger - On Just Summoned - Attack Salhet''s Lion'),
(48199,0,1,0,6,0,100,0,0,0,0,0,33,48211,0,0,0,0,0,18,100,0,0,0,0,0,0,'Bloodsnarl Scavenger - On Just Died - Quest Credit ''Salhet the Tactician'''),
(48168,0,0,0,25,0,100,0,0,0,0,0,42,0,10,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet''s Lion - On Reset - Set Invincibility Hp 10%'),
(48168,0,1,0,63,0,100,0,0,0,0,0,42,0,10,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet''s Lion - On Just Created - Set Invincibility Hp 10%'),
(48168,0,2,0,0,0,100,0,2000,4000,10000,11000,11,89593,2,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet''s Lion - In Combat - Cast ''Claw Flurry'''),
(48199,0,2,0,1,0,100,0,5000,5000,8000,8000,49,0,0,0,0,0,0,19,48168,150,0,0,0,0,0,'Bloodsnarl Scavenger - Out of Combat - Attack the next lion');

-- Uldum (4872), 28501 The Defense of Nahom (28623 behind it): the three sergeants (49228) could not be spoken to and the event 91824 had no source. In the original the player commands the troops with three abilities.
-- Simple stand-in: speaking to a sergeant starts the attack over the ramp south of the troops (quest marker): three groups of Neferset Infantry (48462), two with Ensorceled Colossi (45586), then the Greater Colossus (48490).
-- The troops and the player fight; the death of the Greater Colossus completes the quest for the players within 100 yards and ends the attack. Numbers and times are estimated. No texts, those of the original speak of the abilities.
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry`=49228;
-- The troops have to hold the ramp themselves, as in the original: the champions (49224) and archers (48697) look for the enemy, the archers shoot (95826), they hit harder and do not die (estimates).
UPDATE `creature_template` SET `DamageModifier`=6, `AIName`='SmartAI' WHERE `entry` IN (48697,49224) AND `ScriptName`='';
DELETE FROM `creature_summon_groups` WHERE `summonerId`=48761 AND `summonerType`=0;
INSERT INTO `creature_summon_groups` (`summonerId`,`summonerType`,`groupId`,`entry`,`position_x`,`position_y`,`position_z`,`orientation`,`summonType`,`summonTime`) VALUES
(48761,0,1,48462,-9778,-1600,18.5,4.65,6,15000),
(48761,0,1,48462,-9770,-1596,19.5,4.65,6,15000),
(48761,0,1,48462,-9762,-1600,19.5,4.65,6,15000),
(48761,0,1,48462,-9754,-1596,19.8,4.65,6,15000),
(48761,0,1,48462,-9746,-1600,19.5,4.65,6,15000),
(48761,0,2,45586,-9770,-1596,19.5,4.65,6,15000),
(48761,0,2,45586,-9754,-1596,19.8,4.65,6,15000),
(48761,0,2,48462,-9778,-1600,18.5,4.65,6,15000),
(48761,0,2,48462,-9762,-1600,19.5,4.65,6,15000),
(48761,0,2,48462,-9746,-1600,19.5,4.65,6,15000),
(48761,0,3,48490,-9766,-1588,21.5,4.65,6,15000),
(48761,0,3,48462,-9778,-1600,18.5,4.65,6,15000),
(48761,0,3,48462,-9770,-1596,19.5,4.65,6,15000),
(48761,0,3,48462,-9754,-1596,19.8,4.65,6,15000),
(48761,0,3,48462,-9746,-1600,19.5,4.65,6,15000);
DELETE FROM `smart_scripts` WHERE (`entryorguid` IN (45586,48462,48490,48697,48761,49224,49228) AND `source_type`=0) OR (`entryorguid`=4876100 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49228,0,0,1,64,0,100,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ramkahen Sergeant - On Gossip Hello - Close Gossip'),
(49228,0,1,0,61,0,100,0,0,0,0,0,45,1,1,0,0,0,0,19,48761,100,0,0,0,0,0,'Ramkahen Sergeant - On Gossip Hello - Set Data 1 1 on Salhet'),
(48761,0,0,1,38,1,100,0,1,1,0,0,80,4876100,2,1,0,0,0,1,0,0,0,0,0,0,0,'Salhet - On Data Set 1 1 - Run Script (attack on Nahom)'),
(48761,0,1,0,61,0,100,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - On Data Set 1 1 - Set Event Phase 2 (battle)'),
(48761,0,2,5,38,0,100,0,1,2,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - On Data Set 1 2 - Set Event Phase 1 (battle over)'),
(48761,0,5,6,61,0,100,0,0,0,0,0,41,4000,0,0,0,0,0,11,48462,200,0,0,0,0,0,'Salhet - On Data Set 1 2 - Despawn the last infantry'),
(48761,0,6,0,61,0,100,0,0,0,0,0,41,4000,0,0,0,0,0,11,45586,200,0,0,0,0,0,'Salhet - On Data Set 1 2 - Despawn the last colossi'),
(49224,0,0,0,63,0,100,0,0,0,0,0,42,0,10,0,0,0,0,1,0,0,0,0,0,0,0,'Ramkahen Champion - On Just Created - Set Invincibility Hp 10%'),
(49224,0,1,0,25,0,100,0,0,0,0,0,42,0,10,0,0,0,0,1,0,0,0,0,0,0,0,'Ramkahen Champion - On Reset - Set Invincibility Hp 10%'),
(49224,0,3,0,1,0,100,0,1000,1000,3000,3000,49,0,0,0,0,0,0,19,48462,40,0,0,0,0,0,'Ramkahen Champion - Out of Combat - Attack Neferset Infantry'),
(49224,0,4,0,1,0,100,0,1500,1500,3000,3000,49,0,0,0,0,0,0,19,45586,40,0,0,0,0,0,'Ramkahen Champion - Out of Combat - Attack Ensorceled Colossus'),
(49224,0,5,0,1,0,100,0,2000,2000,3000,3000,49,0,0,0,0,0,0,19,48490,40,0,0,0,0,0,'Ramkahen Champion - Out of Combat - Attack Greater Colossus'),
(48697,0,0,0,63,0,100,0,0,0,0,0,42,0,10,0,0,0,0,1,0,0,0,0,0,0,0,'Ramkahen Archer - On Just Created - Set Invincibility Hp 10%'),
(48697,0,1,2,25,0,100,0,0,0,0,0,42,0,10,0,0,0,0,1,0,0,0,0,0,0,0,'Ramkahen Archer - On Reset - Set Invincibility Hp 10%'),
(48697,0,2,0,61,0,100,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ramkahen Archer - On Reset - Disable Combat Movement'),
(48697,0,3,0,1,0,100,0,1000,1000,3000,3000,49,0,0,0,0,0,0,19,48462,35,0,0,0,0,0,'Ramkahen Archer - Out of Combat - Attack Neferset Infantry'),
(48697,0,4,0,1,0,100,0,1500,1500,3000,3000,49,0,0,0,0,0,0,19,45586,35,0,0,0,0,0,'Ramkahen Archer - Out of Combat - Attack Ensorceled Colossus'),
(48697,0,5,0,1,0,100,0,2000,2000,3000,3000,49,0,0,0,0,0,0,19,48490,35,0,0,0,0,0,'Ramkahen Archer - Out of Combat - Attack Greater Colossus'),
(48697,0,6,0,0,0,100,0,500,1500,2400,2800,11,95826,0,0,0,0,0,2,0,0,0,0,0,0,0,'Ramkahen Archer - In Combat - Cast ''Shoot'''),
(48490,0,0,0,54,0,100,0,0,0,0,0,49,0,0,0,0,0,0,19,49224,150,0,0,0,0,0,'Greater Colossus - On Just Summoned - Attack a Ramkahen Champion'),
(48490,0,1,2,6,0,100,0,0,0,0,0,15,28501,0,0,0,0,0,18,100,0,0,0,0,0,0,'Greater Colossus - On Just Died - Quest Event ''The Defense of Nahom'''),
(48490,0,2,0,61,0,100,0,0,0,0,0,45,1,2,0,0,0,0,19,48761,200,0,0,0,0,0,'Greater Colossus - On Just Died - Set Data 1 2 on Salhet'),
(48462,0,0,0,54,0,100,0,0,0,0,0,49,0,0,0,0,0,0,19,49224,150,0,0,0,0,0,'Neferset Infantry - On Just Summoned - Attack a Ramkahen Champion'),
(45586,0,0,0,54,0,100,0,0,0,0,0,49,0,0,0,0,0,0,19,49224,150,0,0,0,0,0,'Ensorceled Colossus - On Just Summoned - Attack a Ramkahen Champion'),
(48462,0,3,0,1,0,100,0,5000,5000,8000,8000,49,0,0,0,0,0,0,19,49224,150,0,0,0,0,0,'Neferset Infantry - Out of Combat - Attack the next champion'),
(45586,0,3,0,1,0,100,0,5000,5000,8000,8000,49,0,0,0,0,0,0,19,49224,150,0,0,0,0,0,'Ensorceled Colossus - Out of Combat - Attack the next champion'),
(48490,0,3,0,1,0,100,0,5000,5000,8000,8000,49,0,0,0,0,0,0,19,49224,150,0,0,0,0,0,'Greater Colossus - Out of Combat - Attack the next champion'),
(48761,0,3,0,63,0,100,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - On Just Created - Set Event Phase 1'),
(48761,0,4,0,25,0,100,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - On Reset - Set Event Phase 1'),
(4876100,9,0,0,0,0,100,0,3000,3000,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 1'),
(4876100,9,1,0,0,0,100,0,20000,20000,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 1'),
(4876100,9,2,0,0,0,100,0,20000,20000,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 1'),
(4876100,9,3,0,0,0,100,0,20000,20000,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 2'),
(4876100,9,4,0,0,0,100,0,25000,25000,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 2'),
(4876100,9,5,0,0,0,100,0,25000,25000,0,0,107,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Summon Group 3'),
(4876100,9,6,0,0,0,100,0,240000,240000,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Salhet - Script - Set Event Phase 1 (battle over)'),
(4876100,9,7,0,0,0,100,0,0,0,0,0,41,0,0,0,0,0,0,11,48462,200,0,0,0,0,0,'Salhet - Script - Despawn the last infantry'),
(4876100,9,8,0,0,0,100,0,0,0,0,0,41,0,0,0,0,0,0,11,45586,200,0,0,0,0,0,'Salhet - Script - Despawn the last colossi'),
(4876100,9,9,0,0,0,100,0,0,0,0,0,41,0,0,0,0,0,0,11,48490,200,0,0,0,0,0,'Salhet - Script - Despawn the Greater Colossus');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (1,2) AND `SourceEntry`=49228 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,49228,0,0,9,0,28501,0,0,0,0,0,'','Ramkahen Sergeant - start the battle only while quest 28501 is active');

-- ---------------------------------------------------------------------------------------------------------------------
-- Mount Hyjal (4870), 25551 The Firelord: the hall inside Sulfuron Spire (area 5067, behind the flamegate, area triggers 5893 and 5895 lead in and out) with Cenarius 41631 and Ragnaros 41634 was in phase 404, which no player ever got,
-- and neither had a script. Phase 404 while the quest is active or complete. The battle follows the original: after the gossip option Malfurion and Hamuul come, all three walk down to Ragnaros, Cenarius fights him in the middle,
-- Malfurion makes him weak to magic (76232) and Hamuul to weapons (76233), each 2000% more damage; Ragnaros calls the Sons of Flame against the two druids (they stop their spells then), and near the end he is pushed back.
-- Simple in this version: no lava waves and no wall of fire on the ramp; places of the druids, times and the 3% where he gives up are estimated. After a defeat (Cenarius dead) or 15 minutes everything starts anew.
DELETE FROM `phase_area` WHERE `AreaId`=5067 AND `PhaseId` IN (169,404);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(5067,169,'Mount Hyjal - Sulfuron Spire inside - Default phase'),
(5067,404,'Mount Hyjal - Sulfuron Spire inside - Phase 404: battle against Ragnaros, quest 25551');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=404 AND `SourceEntry`=5067;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,404,5067,0,0,47,0,25551,10,0,0,0,0,'','Sulfuron Spire inside - Phase 404 while The Firelord is in the quest log');
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuId`=11434 AND `OptionID`=0;
DELETE FROM `gossip_menu_option` WHERE `MenuId`=11434 AND `OptionID`=1; -- a second copy of the same line, without broadcast text and without any effect
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11434;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11434,0,0,0,9,0,25551,0,0,0,0,0,'','Cenarius - start the battle only while The Firelord is active');
-- Ragnaros has several hundred times the health of a normal enemy, only the two druids make him beatable. Their channeled auras (76232, 76233) have one proc charge in the client data, and the first blow of Cenarius used it up: the auras were gone
-- after one second. They hold now as long as the druids channel (they can only proc on the death of the target).
DELETE FROM `spell_proc` WHERE `SpellId` IN (76232,76233);
INSERT INTO `spell_proc` (`SpellId`,`SchoolMask`,`SpellFamilyName`,`SpellFamilyMask0`,`SpellFamilyMask1`,`SpellFamilyMask2`,`ProcFlags`,`SpellTypeMask`,`SpellPhaseMask`,`HitMask`,`AttributesMask`,`DisableEffectsMask`,`ProcsPerMinute`,`Chance`,`Cooldown`,`Charges`) VALUES
(76232,0,0,0,0,0,16777216,0,0,0,0,0,0,100,0,0), -- Storm's Fury
(76233,0,0,0,0,0,16777216,0,0,0,0,0,0,100,0,0); -- Earth's Rage
-- The druids stop their spells for 8 seconds when they are hurt. That is meant for the Sons of Flame, so Searing Flame (76246), which Ragnaros casts every 3 seconds, leaves the druids out.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=76246;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,76246,0,0,31,0,3,41632,0,1,0,0,'','Searing Flame - does not hit Malfurion Stormrage (quest 25551)'),
(13,1,76246,0,0,31,0,3,41630,0,1,0,0,'','Searing Flame - does not hit Arch Druid Hamuul Runetotem (quest 25551)');
-- Icecrown's Chill (77812), the frost damage of Cenarius every second, had no target rows and hit the nearest creature instead of Ragnaros.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=77812;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,5,77812,0,0,31,0,3,41634,0,0,0,0,'','Icecrown''s Chill - hits Ragnaros (quest 25551)');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (40794,41630,41631,41632,41634) AND `ScriptName`='';
UPDATE `creature` SET `spawntimesecs`=60, `unit_flags`=33555200 WHERE `guid`=389338 AND `id`=41634;
UPDATE `creature` SET `spawntimesecs`=60 WHERE `guid`=389337 AND `id`=41631;
UPDATE `creature_addon` SET `StandState`=9 WHERE `guid`=389338;
DELETE FROM `creature_text` WHERE `CreatureID` IN (41630,41631,41632,41634);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(41631,0,0,'Once Hamuul and Malfurion arrive, we shall begin...',12,0,100,0,0,0,40736,0,'Cenarius'),
(41631,1,0,'We shall face the Firelord and drive every ember of his being out of our realm!',12,0,100,0,0,0,40738,0,'Cenarius'),
(41631,2,0,'I shall call upon the chilling mountain winds to protect us from Ragnaros'' flame. Malfurion and Hamuul will shatter the Firelord''s defenses, allowing us to force him back.',12,0,100,0,0,0,40740,0,'Cenarius'),
(41631,3,0,'Let us begin.  It is only a matter of time before the Firelord becomes aware of our presence and comes to the spire''s defense.',12,0,100,0,0,0,40741,0,'Cenarius'),
(41631,4,0,'Quickly, everyone move into position! Force him back into the Firelands!',14,0,100,0,0,0,40743,0,'Cenarius'),
(41631,5,0,'Help Cenarius defeat Ragnaros!',41,0,100,0,0,0,46471,0,'Cenarius'),
(41631,6,0,'It took all of our combined strength, but we have pushed Ragnaros back into the Firelands.',12,0,100,0,0,0,40908,0,'Cenarius'),
(41631,7,0,'Let us leave this place for now.  We must return to the surface and restore the damage our enemies have caused.',12,0,100,0,0,0,40912,0,'Cenarius'),
(41632,0,0,'We are ready, Cenarius.',12,0,100,0,0,0,40737,0,'Malfurion Stormrage'),
(41632,1,0,'Defeat these sons of Ragnaros so that I can aid Cenarius!',14,0,100,0,0,0,40887,0,'Malfurion Stormrage'),
(41632,2,0,'We must not let down our guard.  It''s only a matter of time before he regains his strength and returns to turn Nordrassil into ash.  ',12,0,100,0,0,0,40910,0,'Malfurion Stormrage'),
(41630,0,0,'I am under assault! Assist me!',14,0,100,0,0,0,40888,0,'Arch Druid Hamuul Runetotem'),
(41630,1,0,'We must confer with the leaders of the Horde and the Alliance.  Ragnaros must be defeated in his home realm.  Only then will he forever be vanquished.',12,0,100,0,0,0,40911,0,'Arch Druid Hamuul Runetotem'),
(41634,0,0,'WHO DARES TO DEFILE THE HALLS OF LIVING FLAME? I SHALL SEAR YOUR ESSENCE FROM YOUR FLESH!',14,0,100,0,0,0,40742,0,'Ragnaros'),
(41634,1,0,'FACE ME, INSECTS. I SHALL CRUSH YOU FIRSTHAND!',14,0,100,0,0,0,40836,0,'Ragnaros'),
(41634,2,0,'ASSIST ME, MY CHILDREN!',14,0,100,0,0,0,40852,0,'Ragnaros'),
(41634,3,0,'BURN THEIR FLESH AND SEAR THEIR BONES!',14,0,100,0,0,0,40853,0,'Ragnaros'),
(41634,4,0,'YOU HAVE ONLY DELAYED THE INEVITABLE, CENARIUS. FROM THE FIRELANDS SHALL MY ARMIES BE REBORN...',14,0,100,0,0,0,40854,0,'Ragnaros'),
(41634,5,0,'YOUR FAILURE TODAY MORTALS HERALDS THE END OF YOUR WORLD. MY CHILDREN USHER IN A NEW ERA, RULED  BY THE FLAME!',14,0,100,0,0,0,40837,0,'Ragnaros');
DELETE FROM `creature_summon_groups` WHERE `summonerId`=41631 AND `summonerType`=0;
INSERT INTO `creature_summon_groups` (`summonerId`,`summonerType`,`groupId`,`entry`,`position_x`,`position_y`,`position_z`,`orientation`,`summonType`,`summonTime`) VALUES
(41631,0,1,41632,3950.5,-2815.5,619,5.2,8,0),
(41631,0,1,41630,3946,-2819,619,5.4,8,0);
-- The Sons of Flame come every minute, two at a time and in turn to Malfurion (group 1) and Hamuul (group 2), so that one player can get through the battle (estimate).
DELETE FROM `creature_summon_groups` WHERE `summonerId`=41634 AND `summonerType`=0;
INSERT INTO `creature_summon_groups` (`summonerId`,`summonerType`,`groupId`,`entry`,`position_x`,`position_y`,`position_z`,`orientation`,`summonType`,`summonTime`) VALUES
(41634,0,1,40794,3990,-3036,576,5.9,6,10000),
(41634,0,1,40794,3994,-3030,576,5.4,6,10000),
(41634,0,2,40794,4056,-3022,576.2,4.2,6,10000),
(41634,0,2,40794,4061,-3027,577,3.6,6,10000);
DELETE FROM `smart_scripts` WHERE (`entryorguid` IN (40794,41630,41631,41632,41634) AND `source_type`=0) OR (`entryorguid` IN (4163100,4163101,4163102,4163400,4163401,4163402,4163403) AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41631,0,0,1,62,0,100,0,11434,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cenarius - On Gossip Option 0 Selected - Close Gossip'),
(41631,0,1,2,61,0,100,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(41631,0,2,3,61,0,100,0,0,0,0,0,67,1,900000,900000,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - On Gossip Option 0 Selected - Create Timed Event 1 (15 minutes)'),
(41631,0,3,12,61,0,100,0,0,0,0,0,80,4163100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - On Gossip Option 0 Selected - Run Script (start)'),
(41631,0,12,0,61,0,100,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - On Gossip Option 0 Selected - Set Active (he walks on when the player runs ahead)'),
(41631,0,4,0,34,0,100,0,8,1,0,0,80,4163101,2,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - On Reached Point 1 - Run Script (Ragnaros comes)'),
(41631,0,5,0,38,0,100,0,1,2,0,0,80,4163102,2,1,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - On Data Set 1 2 - Run Script (victory)'),
(41631,0,6,7,6,0,100,0,0,0,0,0,45,1,3,0,0,0,0,19,41634,200,0,0,0,0,0,'Cenarius - On Just Died - Set Data 1 3 on Ragnaros (defeat)'),
(41631,0,7,8,61,0,100,0,0,0,0,0,41,1000,0,0,0,0,0,11,41632,200,0,0,0,0,0,'Cenarius - On Just Died - Despawn Malfurion'),
(41631,0,8,0,61,0,100,0,0,0,0,0,41,1000,0,0,0,0,0,11,41630,200,0,0,0,0,0,'Cenarius - On Just Died - Despawn Hamuul'),
(41631,0,9,0,59,0,100,0,1,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - On Timed Event 1 - Die (the battle ends without success)'),
(41631,0,11,0,0,0,100,0,1000,1000,30000,30000,11,77813,0,0,0,0,0,19,41634,60,0,0,0,0,0,'Cenarius - In Combat - Cast ''Icecrown''s Chill'' on Ragnaros'),
(41631,0,10,13,11,0,100,0,0,0,0,0,81,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - On Respawn - Add Npc Flag Gossip'),
(41631,0,13,0,61,0,100,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - On Respawn - Set Inactive'),
(4163100,9,0,0,0,0,100,0,500,500,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cenarius - Script - Say Line 0'),
(4163100,9,1,0,0,0,100,0,2500,2500,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Summon Malfurion and Hamuul'),
(4163100,9,2,0,0,0,100,0,3000,3000,0,0,1,0,0,0,0,0,0,19,41632,50,0,0,0,0,0,'Cenarius - Script - Malfurion - Say Line 0'),
(4163100,9,3,0,0,0,100,0,3500,3500,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Say Line 1'),
(4163100,9,4,0,0,0,100,0,6000,6000,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Say Line 2'),
(4163100,9,5,0,0,0,100,0,10000,10000,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Say Line 3'),
(4163100,9,6,0,0,0,100,0,6000,6000,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Set Run On'),
(4163100,9,7,0,0,0,100,0,0,0,0,0,59,1,0,0,0,0,0,19,41632,50,0,0,0,0,0,'Cenarius - Script - Malfurion - Set Run On'),
(4163100,9,8,0,0,0,100,0,0,0,0,0,59,1,0,0,0,0,0,19,41630,50,0,0,0,0,0,'Cenarius - Script - Hamuul - Set Run On'),
(4163100,9,9,0,0,0,100,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,4016,-3034,575.3,0,'Cenarius - Script - Move to the middle'),
(4163100,9,10,0,0,0,100,0,0,0,0,0,45,1,1,0,0,0,0,19,41632,50,0,0,0,0,0,'Cenarius - Script - Set Data 1 1 on Malfurion (move)'),
(4163100,9,11,0,0,0,100,0,0,0,0,0,45,1,1,0,0,0,0,19,41630,50,0,0,0,0,0,'Cenarius - Script - Set Data 1 1 on Hamuul (move)'),
(4163101,9,0,0,0,0,100,0,0,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Set Home Position'),
(4163101,9,1,0,0,0,100,0,1000,1000,0,0,45,1,1,0,0,0,0,19,41634,100,0,0,0,0,0,'Cenarius - Script - Set Data 1 1 on Ragnaros (emerge)'),
(4163101,9,2,0,0,0,100,0,5000,5000,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Say Line 4'),
(4163101,9,3,0,0,0,100,0,4000,4000,0,0,1,1,0,0,0,0,0,19,41634,100,0,0,0,0,0,'Cenarius - Script - Ragnaros - Say Line 1'),
(4163101,9,4,0,0,0,100,0,2000,2000,0,0,1,5,0,0,0,0,0,21,100,0,0,0,0,0,0,'Cenarius - Script - Say Line 5'),
(4163101,9,5,0,0,0,100,0,0,0,0,0,45,1,2,0,0,0,0,19,41632,100,0,0,0,0,0,'Cenarius - Script - Set Data 1 2 on Malfurion (spell)'),
(4163101,9,6,0,0,0,100,0,0,0,0,0,45,1,2,0,0,0,0,19,41630,100,0,0,0,0,0,'Cenarius - Script - Set Data 1 2 on Hamuul (spell)'),
(4163101,9,7,0,0,0,100,0,0,0,0,0,45,1,4,0,0,0,0,19,41634,100,0,0,0,0,0,'Cenarius - Script - Set Data 1 4 on Ragnaros (fight)'),
(4163101,9,8,0,0,0,100,0,0,0,0,0,49,0,0,0,0,0,0,19,41634,100,0,0,0,0,0,'Cenarius - Script - Attack Ragnaros'),
(4163102,9,0,0,0,0,100,0,0,0,0,0,45,1,3,0,0,0,0,19,41632,200,0,0,0,0,0,'Cenarius - Script - Set Data 1 3 on Malfurion (peace)'),
(4163102,9,1,0,0,0,100,0,0,0,0,0,45,1,3,0,0,0,0,19,41630,200,0,0,0,0,0,'Cenarius - Script - Set Data 1 3 on Hamuul (peace)'),
(4163102,9,2,0,0,0,100,0,4000,4000,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Say Line 6'),
(4163102,9,3,0,0,0,100,0,6000,6000,0,0,1,2,0,0,0,0,0,19,41632,200,0,0,0,0,0,'Cenarius - Script - Malfurion - Say Line 2'),
(4163102,9,4,0,0,0,100,0,8000,8000,0,0,1,1,0,0,0,0,0,19,41630,200,0,0,0,0,0,'Cenarius - Script - Hamuul - Say Line 1'),
(4163102,9,5,0,0,0,100,0,9000,9000,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Say Line 7'),
(4163102,9,6,0,0,0,100,0,8000,8000,0,0,41,0,0,0,0,0,0,11,41632,200,0,0,0,0,0,'Cenarius - Script - Despawn Malfurion'),
(4163102,9,7,0,0,0,100,0,0,0,0,0,41,0,0,0,0,0,0,11,41630,200,0,0,0,0,0,'Cenarius - Script - Despawn Hamuul'),
(4163102,9,8,0,0,0,100,0,0,0,0,0,41,0,20,0,0,0,0,1,0,0,0,0,0,0,0,'Cenarius - Script - Despawn, back after 20 s'),
(41634,0,0,1,25,0,100,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Reset - Set Reactstate Passive'),
(41634,0,1,2,61,0,100,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Reset - Disable Combat Movement'),
(41634,0,2,0,61,0,100,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Reset - Set Invincibility Hp 1'),
(41634,0,3,4,38,0,100,0,1,1,0,0,91,9,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Data Set 1 1 - Remove Standstate Submerged'),
(41634,0,4,5,61,0,100,0,0,0,0,0,5,449,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Data Set 1 1 - Play Emote 449 (emerge)'),
(41634,0,5,15,61,0,100,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Data Set 1 1 - Say Line 0'),
(41634,0,6,7,38,0,100,0,1,4,0,0,19,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Data Set 1 4 - Remove Flags'),
(41634,0,7,8,61,0,100,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Data Set 1 4 - Set Reactstate Aggressive'),
(41634,0,8,9,61,0,100,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Data Set 1 4 - Set Event Phase 1'),
(41634,0,9,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,19,41631,100,0,0,0,0,0,'Ragnaros - On Data Set 1 4 - Attack Cenarius'),
(41634,0,10,0,60,1,100,0,4000,4000,3000,3000,11,76246,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Every 3 s (Phase 1) - Cast ''Searing Flame'''),
(41634,0,11,0,60,1,100,0,30000,30000,120000,120000,80,4163400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Every 120 s (Phase 1) - Run Script (Sons of Flame against Malfurion)'),
(41634,0,14,0,60,1,100,0,90000,90000,120000,120000,80,4163403,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Every 120 s (Phase 1) - Run Script (Sons of Flame against Hamuul)'),
(41634,0,15,0,61,0,100,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Data Set 1 1 - Set Active (the battle ends also when the players are gone)'),
(41634,0,16,0,11,0,100,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Respawn - Set Inactive'),
(41634,0,12,0,2,1,100,1,0,3,0,0,80,4163401,2,1,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Between 0-3% Health (Phase 1) - Run Script (pushed back)'),
(41634,0,13,0,38,0,100,0,1,3,0,0,80,4163402,2,1,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - On Data Set 1 3 - Run Script (his victory)'),
(4163403,9,0,0,0,0,100,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Say Line 2'),
(4163403,9,1,0,0,0,100,0,2000,2000,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Summon Sons of Flame at Hamuul'),
(4163403,9,2,0,0,0,100,0,1000,1000,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Say Line 3'),
(4163400,9,0,0,0,0,100,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Say Line 2'),
(4163400,9,1,0,0,0,100,0,2000,2000,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Summon Sons of Flame at Malfurion'),
(4163400,9,2,0,0,0,100,0,1000,1000,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Say Line 3'),
(4163401,9,0,0,0,0,100,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Set Event Phase 2'),
(4163401,9,1,0,0,0,100,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Set Reactstate Passive'),
(4163401,9,2,0,0,0,100,0,0,0,0,0,18,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Set Flags not selectable and immune'),
(4163401,9,3,0,0,0,100,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Combat Stop'),
(4163401,9,4,0,0,0,100,0,0,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Say Line 4'),
(4163401,9,5,0,0,0,100,0,0,0,0,0,33,40793,0,0,0,0,0,18,100,0,0,0,0,0,0,'Ragnaros - Script - Quest Credit ''The Firelord'''),
(4163401,9,6,0,0,0,100,0,0,0,0,0,45,1,2,0,0,0,0,19,41631,200,0,0,0,0,0,'Ragnaros - Script - Set Data 1 2 on Cenarius (victory)'),
(4163401,9,7,0,0,0,100,0,0,0,0,0,41,0,0,0,0,0,0,11,40794,200,0,0,0,0,0,'Ragnaros - Script - Despawn Sons of Flame'),
(4163401,9,8,0,0,0,100,0,3000,3000,0,0,90,9,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Set Standstate Submerged'),
(4163401,9,9,0,0,0,100,0,4000,4000,0,0,41,0,30,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Despawn, back after 30 s'),
(4163402,9,0,0,0,0,100,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Set Event Phase 2'),
(4163402,9,1,0,0,0,100,0,0,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Say Line 5'),
(4163402,9,2,0,0,0,100,0,0,0,0,0,41,0,0,0,0,0,0,11,40794,200,0,0,0,0,0,'Ragnaros - Script - Despawn Sons of Flame'),
(4163402,9,3,0,0,0,100,0,5000,5000,0,0,41,0,30,0,0,0,0,1,0,0,0,0,0,0,0,'Ragnaros - Script - Despawn, back after 30 s'),
(41632,0,0,12,54,0,100,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Just Summoned - Set Reactstate Passive'),
(41632,0,12,0,61,0,100,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Just Summoned - Set Active'),
(41632,0,1,0,38,0,100,0,1,1,0,0,69,1,0,0,0,0,0,8,0,0,0,4001,-3041,575.8,0,'Malfurion Stormrage - On Data Set 1 1 - Move to his place'),
(41632,0,2,0,38,0,100,0,1,2,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Data Set 1 2 - Set Event Phase 1'),
(41632,0,3,4,38,0,100,0,1,3,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Data Set 1 3 - Set Event Phase 2'),
(41632,0,4,0,61,0,100,0,0,0,0,0,92,0,0,1,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Data Set 1 3 - Interrupt Spell'),
(41632,0,5,0,60,1,100,0,500,500,4000,4000,11,76232,32,0,0,0,0,19,41634,100,0,0,0,0,0,'Malfurion Stormrage - Every 4 s (Phase 1) - Cast on Ragnaros if his aura is not there'),
(41632,0,6,7,32,1,100,0,1,100000000,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Damaged (Phase 1) - Set Event Phase 3'),
(41632,0,7,8,61,0,100,0,0,0,0,0,92,0,0,1,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Damaged (Phase 1) - Interrupt Spell'),
(41632,0,8,0,61,0,100,0,0,0,0,0,67,1,8000,8000,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Damaged (Phase 1) - Create Timed Event 1'),
(41632,0,9,0,59,4,100,0,1,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Timed Event 1 (Phase 3) - Set Event Phase 1 (cast again)'),
(41632,0,10,0,32,0,100,0,1,100000000,25000,25000,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Damaged - Call for help'),
(41632,0,11,0,34,0,100,0,8,1,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Malfurion Stormrage - On Reached Point 1 - Set Home Position'),
(41630,0,0,12,54,0,100,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Just Summoned - Set Reactstate Passive'),
(41630,0,12,0,61,0,100,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Just Summoned - Set Active'),
(41630,0,1,0,38,0,100,0,1,1,0,0,69,1,0,0,0,0,0,8,0,0,0,4050,-3031,575.5,0,'Arch Druid Hamuul Runetotem - On Data Set 1 1 - Move to his place'),
(41630,0,2,0,38,0,100,0,1,2,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Data Set 1 2 - Set Event Phase 1'),
(41630,0,3,4,38,0,100,0,1,3,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Data Set 1 3 - Set Event Phase 2'),
(41630,0,4,0,61,0,100,0,0,0,0,0,92,0,0,1,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Data Set 1 3 - Interrupt Spell'),
(41630,0,5,0,60,1,100,0,500,500,4000,4000,11,76233,32,0,0,0,0,19,41634,100,0,0,0,0,0,'Arch Druid Hamuul Runetotem - Every 4 s (Phase 1) - Cast on Ragnaros if his aura is not there'),
(41630,0,6,7,32,1,100,0,1,100000000,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Damaged (Phase 1) - Set Event Phase 3'),
(41630,0,7,8,61,0,100,0,0,0,0,0,92,0,0,1,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Damaged (Phase 1) - Interrupt Spell'),
(41630,0,8,0,61,0,100,0,0,0,0,0,67,1,8000,8000,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Damaged (Phase 1) - Create Timed Event 1'),
(41630,0,9,0,59,4,100,0,1,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Timed Event 1 (Phase 3) - Set Event Phase 1 (cast again)'),
(41630,0,10,0,32,0,100,0,1,100000000,25000,25000,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Damaged - Call for help'),
(41630,0,11,0,34,0,100,0,8,1,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - On Reached Point 1 - Set Home Position'),
(40794,0,0,0,54,0,100,0,0,0,0,0,49,0,0,0,0,0,0,19,41632,20,0,0,0,0,0,'Son of Flame - On Just Summoned - Attack Malfurion'),
(40794,0,1,0,54,0,100,0,0,0,0,0,49,0,0,0,0,0,0,19,41630,20,0,0,0,0,0,'Son of Flame - On Just Summoned - Attack Hamuul');

-- Uldum (4872), 27627 Just a Fancy Cockroach: the scarabs in the Chamber of the Stars (area 5431) are hidden (83305) until Harrison Jones has pulled the statues down in 27431 Tipping the Balance, but no player ever got the detection 85967 that belongs
-- to exactly this place (its area group holds only 5431). The first scarab that dies offers the quest (85968). It wants five of each kind; there were only 2 sapphire, 3 emerald and 1 amethyst ones, so 9 were added around the fallen statues
-- and all of them come back after one minute (places and time are estimates).
DELETE FROM `spell_area` WHERE `spell`=85967;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(85967,5431,27431,0,0,0,2,3,66,11);
DELETE FROM `creature` WHERE `guid` BETWEEN 471952 AND 471960;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(471952,46127,1,5034,5431,1,169,-9190,-1640,-170.8,0.8,60,0,0), -- Sapphire Scarab
(471953,46127,1,5034,5431,1,169,-9186,-1615,-172.5,5.2,60,0,0), -- Sapphire Scarab
(471954,46127,1,5034,5431,1,169,-9166,-1626,-171.3,3.1,60,0,0), -- Sapphire Scarab
(471955,46128,1,5034,5431,1,169,-9348,-1610,-172.6,0.3,60,0,0), -- Emerald Scarab
(471956,46128,1,5034,5431,1,169,-9322,-1620,-172.5,2.6,60,0,0), -- Emerald Scarab
(471957,46129,1,5034,5431,1,169,-9188,-1490,-172.5,5.6,60,0,0), -- Amethyst Scarab
(471958,46129,1,5034,5431,1,169,-9165,-1488,-171.4,4.2,60,0,0), -- Amethyst Scarab
(471959,46129,1,5034,5431,1,169,-9186,-1512,-172.5,0.9,60,0,0), -- Amethyst Scarab
(471960,46129,1,5034,5431,1,169,-9166,-1510,-171.8,2.4,60,0,0); -- Amethyst Scarab
UPDATE `creature` SET `spawntimesecs`=60 WHERE `id` IN (46126,46127,46128,46129) AND `guid` BETWEEN 263306 AND 263322;
