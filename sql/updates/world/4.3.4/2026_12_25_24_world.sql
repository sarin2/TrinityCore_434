-- Vashj'ir, part 3: Abyssal Depths (zone 5145), Alliance and Horde.
-- Positions of the new spawns are the quest markers of the client (quest_poi), or web map pins where that is said.
-- The height is the ground height of the map. Everything else that is not taken from data is marked with "estimate".

-- ---------------------------------------------------------------------------
-- 1. Quest order
-- ---------------------------------------------------------------------------
-- Azrajar only after the hunt that leads to her
UPDATE `quest_template_addon` SET `PrevQuestID`=25950 WHERE `ID`=25977;
UPDATE `quest_template_addon` SET `PrevQuestID`=25974 WHERE `ID`=25980;
-- Clearing the Defiled: the Alliance quest had no condition, the one of the Horde needs Promontory Point (same order for both: estimate)
UPDATE `quest_template_addon` SET `PrevQuestID`=25983 WHERE `ID`=26070;
-- The brothers Digsong / Orako: the last quest needs the fish and the eel
UPDATE `quest_template_addon` SET `PrevQuestID`=26015,`NextQuestID`=26080,`ExclusiveGroup`=-26017 WHERE `ID`=26017;
UPDATE `quest_template_addon` SET `NextQuestID`=26080,`ExclusiveGroup`=-26017 WHERE `ID`=26021;
UPDATE `quest_template_addon` SET `PrevQuestID`=26015 WHERE `ID`=26018;
UPDATE `quest_template_addon` SET `PrevQuestID`=26087,`NextQuestID`=26092,`ExclusiveGroup`=-26088 WHERE `ID`=26088;
UPDATE `quest_template_addon` SET `NextQuestID`=26092,`ExclusiveGroup`=-26088 WHERE `ID`=26091;
UPDATE `quest_template_addon` SET `PrevQuestID`=26087 WHERE `ID`=26089;
-- The same task exists twice (from the captain and as a field offer): only one of both
UPDATE `quest_template_addon` SET `ExclusiveGroup`=26105 WHERE `ID` IN (26105,26121);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=26124 WHERE `ID` IN (26124,26125);
-- The fiends belong to the attack on the Underlight shell (Unplug L'ghorek); that they come after it is an estimate
UPDATE `quest_template_addon` SET `PrevQuestID`=26111 WHERE `ID` IN (26132,26133);
-- L'ghorek: both quests are needed for Twilight Extermination (a positive group allowed only one of them)
UPDATE `quest_template_addon` SET `PrevQuestID`=26140,`ExclusiveGroup`=-26141 WHERE `ID` IN (26141,26142);
-- Back to the caves and the battle for the rift
UPDATE `quest_template_addon` SET `PrevQuestID`=26143 WHERE `ID` IN (26181,26182);
UPDATE `quest_template_addon` SET `PrevQuestID`=26181 WHERE `ID`=26193;
UPDATE `quest_template_addon` SET `PrevQuestID`=26182 WHERE `ID`=26194;

-- ---------------------------------------------------------------------------
-- 2. Phases of the zone
-- ---------------------------------------------------------------------------
DELETE FROM `phase_area` WHERE `AreaId`=5145;
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(5145,169,'Abyssal Depths - Default phase'),
(5145,179,'Abyssal Depths - Captain Taylor at Promontory Point'),
(5145,180,'Abyssal Depths - Legionnaire Nazgrim at Promontory Point'),
(5145,181,'Abyssal Depths - Erunak Stonespeaker and Wavespeaker Tulra at Promontory Point'),
(5145,182,'Abyssal Depths - Erunak Stonespeaker in Darkbreak Cove'),
(5145,183,'Abyssal Depths - Erunak Stonespeaker in the Tenebrous Cavern'),
(5145,184,'Abyssal Depths - Captain Taylor at the Abyssal Breach'),
(5145,185,'Abyssal Depths - Legionnaire Nazgrim at the Abyssal Breach'),
(5145,186,'Abyssal Depths - Alliance prisoners in L''ghorek'),
(5145,187,'Abyssal Depths - Horde prisoners in L''ghorek'),
(5145,188,'Abyssal Depths - Wavespeaker Tulra in Darkbreak Cove'),
(5145,189,'Abyssal Depths - Wavespeaker Tulra in the Tenebrous Cavern');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=5145;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,179,5145,0,0,6,0,469,0,0,0,0,0,'','Phase 179 if player is Alliance'),
(26,179,5145,0,0,47,0,26193,66,0,1,0,0,'','AND quest Defending the Rift is not complete or rewarded'),
(26,179,5145,0,1,6,0,469,0,0,0,0,0,'','OR player is Alliance'),
(26,179,5145,0,1,47,0,25983,10,0,0,0,0,'','AND quest Promontory Point is in the log'),
(26,179,5145,0,2,6,0,469,0,0,0,0,0,'','OR player is Alliance'),
(26,179,5145,0,2,47,0,26070,10,0,0,0,0,'','AND quest Clearing the Defiled is in the log'),
(26,179,5145,0,3,6,0,469,0,0,0,0,0,'','OR player is Alliance'),
(26,179,5145,0,3,47,0,26132,10,0,0,0,0,'','AND quest Fiends from the Netherworld is in the log'),
(26,180,5145,0,0,6,0,67,0,0,0,0,0,'','Phase 180 if player is Horde'),
(26,180,5145,0,0,47,0,26194,66,0,1,0,0,'','AND quest Defending the Rift is not complete or rewarded'),
(26,180,5145,0,1,6,0,67,0,0,0,0,0,'','OR player is Horde'),
(26,180,5145,0,1,47,0,25984,10,0,0,0,0,'','AND quest Promontory Point is in the log'),
(26,180,5145,0,2,6,0,67,0,0,0,0,0,'','OR player is Horde'),
(26,180,5145,0,2,47,0,26071,10,0,0,0,0,'','AND quest Clearing the Defiled is in the log'),
(26,180,5145,0,3,6,0,67,0,0,0,0,0,'','OR player is Horde'),
(26,180,5145,0,3,47,0,26133,10,0,0,0,0,'','AND quest Fiends from the Netherworld is in the log'),
(26,181,5145,0,0,47,0,26143,64,0,1,0,0,'','Phase 181 if quest All that Rises is not rewarded'),
(26,182,5145,0,0,6,0,469,0,0,0,0,0,'','Phase 182 if player is Alliance'),
(26,182,5145,0,0,47,0,26143,64,0,0,0,0,'','AND quest All that Rises is rewarded'),
(26,182,5145,0,0,47,0,26193,66,0,1,0,0,'','AND quest Defending the Rift is not complete or rewarded'),
(26,183,5145,0,0,6,0,67,0,0,0,0,0,'','Phase 183 if player is Horde'),
(26,183,5145,0,0,47,0,26143,64,0,0,0,0,'','AND quest All that Rises is rewarded'),
(26,183,5145,0,0,47,0,26194,66,0,1,0,0,'','AND quest Defending the Rift is not complete or rewarded'),
(26,184,5145,0,0,6,0,469,0,0,0,0,0,'','Phase 184 if player is Alliance'),
(26,184,5145,0,0,47,0,26193,66,0,0,0,0,'','AND quest Defending the Rift is complete or rewarded'),
(26,185,5145,0,0,6,0,67,0,0,0,0,0,'','Phase 185 if player is Horde'),
(26,185,5145,0,0,47,0,26194,66,0,0,0,0,'','AND quest Defending the Rift is complete or rewarded'),
(26,186,5145,0,0,6,0,469,0,0,0,0,0,'','Phase 186 if player is Alliance'),
(26,187,5145,0,0,6,0,67,0,0,0,0,0,'','Phase 187 if player is Horde'),
(26,188,5145,0,0,6,0,469,0,0,0,0,0,'','Phase 188 if player is Alliance'),
(26,188,5145,0,0,47,0,26143,64,0,0,0,0,'','AND quest All that Rises is rewarded'),
(26,189,5145,0,0,6,0,67,0,0,0,0,0,'','Phase 189 if player is Horde'),
(26,189,5145,0,0,47,0,26143,64,0,0,0,0,'','AND quest All that Rises is rewarded');

-- ---------------------------------------------------------------------------
-- 3. Spawns
-- ---------------------------------------------------------------------------
-- The orientation of all of them is an estimate. 42411 and 42410 on the ships belong to the Shimmering Expanse.
-- Wavespeaker Tulra: web map pins, moved up to 5 yards because the pin is the place of Erunak and the leaders (estimate)
DELETE FROM `creature` WHERE `guid` BETWEEN 400702 AND 400712;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`) VALUES
(400702,41598,0,5145,5100,1,179,1,-5937,6491,-835.88,0.9,120), -- Captain Taylor, Promontory Point
(400703,41636,0,5145,5100,1,180,0,-5934,6495,-835.56,5.5,120), -- Legionnaire Nazgrim, Promontory Point
(400704,41600,0,5145,5100,1,181,1,-5936,6494,-835.67,5.2,120), -- Erunak Stonespeaker, Promontory Point
(400705,41639,0,5145,5100,1,181,0,-5930,6493,-835.35,3.4,120), -- Wavespeaker Tulra, Promontory Point
(400706,41640,0,5145,5102,1,169,0,-5662,6090,-1033.2,4.87,120), -- Wavespeaker Valoren, Nightmare Depths
(400707,41600,0,5145,4976,1,182,1,-6884,5963,-765.54,1.6,120), -- Erunak Stonespeaker, Darkbreak Cove
(400708,41600,0,5145,4975,1,183,1,-6553,6134,-670.23,2.8,120), -- Erunak Stonespeaker, Tenebrous Cavern
(400709,44490,0,5145,5047,1,184,1,-5859,5415,-1225.38,0,120), -- Captain Taylor, Abyssal Breach
(400710,44540,0,5145,5047,1,185,1,-5852,5402,-1221.07,0,120), -- Legionnaire Nazgrim, Abyssal Breach
(400711,41639,0,5145,4976,1,188,0,-6881,5966,-764.92,2.2,120), -- Wavespeaker Tulra, Darkbreak Cove
(400712,41639,0,5145,4975,1,189,0,-6559,6129,-670.67,1.4,120); -- Wavespeaker Tulra, Tenebrous Cavern

-- Double spawns of quest creatures at the same place: each one existed two or three times
DELETE FROM `creature` WHERE `guid` IN (348346,348515,348534,348598) AND `id`=41641; -- Tentacle Horror
DELETE FROM `creature` WHERE `guid`=348588 AND `id`=41642; -- Wil'hai
DELETE FROM `creature` WHERE `guid`=348347 AND `id`=42395; -- shrunken horror, the totem makes them
DELETE FROM `creature` WHERE `guid` IN (347763,348444) AND `id`=41659; -- Hallazeal the Ascended (web map pins show one place)
DELETE FROM `creature` WHERE `guid`=348222 AND `id`=42197; -- L'ghorek
DELETE FROM `creature` WHERE `guid` IN (347708,348048) AND `id`=47969; -- Bound Torrent
DELETE FROM `spawn_group` WHERE `spawnType`=0 AND `spawnId` IN (347763,348444,348588);
DELETE FROM `gameobject` WHERE `guid`=221804 AND `id`=203456; -- Stonespeaker's Luring Totem

-- Prisoners in L'ghorek: every faction sees its own ones. The Horde prisoners and cages use the places of the
-- Alliance ones, their web map pins are the same cages
UPDATE `creature` SET `PhaseId`=186 WHERE `id`=42225 AND `areaId`=4971;
UPDATE `gameobject` SET `PhaseId`=186 WHERE `id`=203705 AND `areaId`=4971;
DELETE FROM `creature` WHERE `guid` BETWEEN 400720 AND 400735;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`) VALUES
(400720,42234,0,5145,4971,1,187,-6688.92,6949.64,-798.068,4.6426,300),
(400721,42234,0,5145,4971,1,187,-6656.89,6927.67,-803.154,4.3982,300),
(400722,42234,0,5145,4971,1,187,-6655.02,6864.16,-805.34,6.0563,300),
(400723,42234,0,5145,4971,1,187,-6603.99,7113.15,-792.013,5.4978,300),
(400724,42234,0,5145,4971,1,187,-6624.1,7069.93,-789.382,1.4312,300),
(400725,42234,0,5145,4971,1,187,-6619.34,6799.76,-806.903,2.3213,300),
(400726,42234,0,5145,4971,1,187,-6533.58,6835.88,-813.413,2.1467,300),
(400727,42234,0,5145,4971,1,187,-6563.49,6959.38,-805.035,5.5152,300),
(400728,42234,0,5145,4971,1,187,-6518.98,6961.99,-804.007,5.7421,300),
(400729,42234,0,5145,4971,1,187,-6538.67,7006.66,-804.356,0.3665,300),
(400730,42234,0,5145,4971,1,187,-6561.3,7124.5,-797.689,3.9968,300),
(400731,42234,0,5145,4971,1,187,-6426.58,7162.5,-798.29,4.3982,300),
(400732,42234,0,5145,4971,1,187,-6428.98,7081.31,-810.711,0.9599,300),
(400733,42234,0,5145,4971,1,187,-6474.14,7042.6,-812.91,3.543,300),
(400734,42234,0,5145,4971,1,187,-6400.56,7006.15,-813.367,2.7576,300),
(400735,42234,0,5145,4971,1,187,-6391.14,7129.9,-803.692,3.5256,300);
DELETE FROM `gameobject` WHERE `guid` BETWEEN 242000 AND 242015;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(242000,203709,0,5145,4971,1,187,-6533.55,6835.84,-813.611,2.1642,0,0,0.882948,0.469471,120,255,1),
(242001,203709,0,5145,4971,1,187,-6655.2,6864.22,-805.622,6.1261,0,0,0.078457,-0.996918,120,255,1),
(242002,203709,0,5145,4971,1,187,-6619.28,6799.65,-807.127,2.3213,0,0,0.91706,0.398748,120,255,1),
(242003,203709,0,5145,4971,1,187,-6656.81,6927.83,-803.412,4.311,0,0,0.833884,-0.55194,120,255,1),
(242004,203709,0,5145,4971,1,187,-6474.07,7042.58,-813.167,3.4732,0,0,0.986285,-0.16505,120,255,1),
(242005,203709,0,5145,4971,1,187,-6561.25,7124.53,-797.9,3.9794,0,0,0.913544,-0.406741,120,255,1),
(242006,203709,0,5145,4971,1,187,-6538.69,7006.64,-804.498,0.4189,0,0,0.207912,0.978148,120,255,1),
(242007,203709,0,5145,4971,1,187,-6688.91,6949.73,-798.315,4.6077,0,0,0.743145,-0.669131,120,255,1),
(242008,203709,0,5145,4971,1,187,-6429.03,7081.31,-810.884,0.925,0,0,0.446198,0.894934,120,255,1),
(242009,203709,0,5145,4971,1,187,-6603.98,7113.31,-792.496,5.428,0,0,0.414691,-0.909963,120,255,1),
(242010,203709,0,5145,4971,1,187,-6400.51,7006.12,-813.543,2.7751,0,0,0.983255,0.182237,120,255,1),
(242011,203709,0,5145,4971,1,187,-6563.54,6959.44,-805.169,5.4978,0,0,0.382682,-0.92388,120,255,1),
(242012,203709,0,5145,4971,1,187,-6518.97,6961.99,-804.196,5.7421,0,0,0.267235,-0.963631,120,255,1),
(242013,203709,0,5145,4971,1,187,-6624.09,7070.01,-789.603,1.4312,0,0,0.656059,0.75471,120,255,1),
(242014,203709,0,5145,4971,1,187,-6426.58,7162.49,-798.647,4.311,0,0,0.833884,-0.55194,120,255,1),
(242015,203709,0,5145,4971,1,187,-6391.03,7129.91,-803.952,3.5256,0,0,0.981627,-0.190811,120,255,1);

-- ---------------------------------------------------------------------------
-- 4. Full Circle: the submarines
-- ---------------------------------------------------------------------------
-- Both paths (2208 and 2209) are in the client: the ship stops at the boat and in front of the cave
DELETE FROM `transports` WHERE `entry` IN (203620,203621);
INSERT INTO `transports` (`guid`,`entry`,`name`,`phaseUseFlags`,`phaseid`,`phasegroup`,`ScriptName`) VALUES
(30,203620,'Voldrin''s Hold and Darkbreak Cove, Vashj''ir ("Pincer X2")',0,0,0,''),
(31,203621,'Stygian Bounty and Tenebrous Cavern, Vashj''ir ("The Verne")',0,0,0,'');
UPDATE `gameobject_template` SET `ScriptName`='go_vashjir_cave_submarine' WHERE `entry` IN (203620,203621);

-- ---------------------------------------------------------------------------
-- 5. Texts (all from broadcast_text)
-- ---------------------------------------------------------------------------
DELETE FROM `creature_text` WHERE `CreatureID` IN (41666,41669,41814,42410,42411,44518,44524,50259,50261);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT x.c,x.g,x.i,IF(b.`Text`<>'',b.`Text`,b.`Text1`),x.t,0,100,0,0,0,0,b.`ID`,0,x.n FROM (
SELECT 42411 c,0 g,0 i,42415 b,14 t,'Captain Taylor - Pincer X2 arriving' n
UNION ALL SELECT 42411,1,0,42417,14,'Captain Taylor - Pincer X2 docked'
UNION ALL SELECT 42410,0,0,44124,14,'Legionnaire Nazgrim - Verne arriving'
UNION ALL SELECT 42410,1,0,44125,14,'Legionnaire Nazgrim - Verne docked'
UNION ALL SELECT 41666,0,0,41642,12,'Engineer Hexascrub - Put It On'
UNION ALL SELECT 41666,0,1,41645,12,'Engineer Hexascrub - Put It On'
UNION ALL SELECT 41666,0,2,41646,12,'Engineer Hexascrub - Put It On'
UNION ALL SELECT 41666,1,0,42018,12,'Engineer Hexascrub - Billowing Fuel Sample'
UNION ALL SELECT 41666,2,0,42019,12,'Engineer Hexascrub - Atomic Fuel Sample'
UNION ALL SELECT 41666,3,0,42020,12,'Engineer Hexascrub - Anemic Fuel Sample'
UNION ALL SELECT 41666,4,0,42023,12,'Engineer Hexascrub - Smoky Fuel Sample'
UNION ALL SELECT 41666,5,0,42024,12,'Engineer Hexascrub - Quick-Burning Fuel Sample'
UNION ALL SELECT 41666,6,0,42025,12,'Engineer Hexascrub - Promising Fuel Sample'
UNION ALL SELECT 41669,0,0,41642,12,'Fiasco Sizzlegrin - Put It On'
UNION ALL SELECT 41669,0,1,41645,12,'Fiasco Sizzlegrin - Put It On'
UNION ALL SELECT 41669,0,2,41646,12,'Fiasco Sizzlegrin - Put It On'
UNION ALL SELECT 41669,1,0,42032,12,'Fiasco Sizzlegrin - Billowing Fuel Sample'
UNION ALL SELECT 41669,2,0,42033,12,'Fiasco Sizzlegrin - Atomic Fuel Sample'
UNION ALL SELECT 41669,3,0,42034,12,'Fiasco Sizzlegrin - Anemic Fuel Sample'
UNION ALL SELECT 41669,4,0,42036,12,'Fiasco Sizzlegrin - Smoky Fuel Sample'
UNION ALL SELECT 41669,5,0,42037,12,'Fiasco Sizzlegrin - Quick-Burning Fuel Sample'
UNION ALL SELECT 41669,6,0,42038,12,'Fiasco Sizzlegrin - Promising Fuel Sample'
UNION ALL SELECT 41814,0,0,41649,42,'Merciless One - Put It On 1'
UNION ALL SELECT 41814,1,0,41652,42,'Merciless One - Put It On 2'
UNION ALL SELECT 41814,2,0,41653,42,'Merciless One - Put It On 3'
UNION ALL SELECT 41814,3,0,41651,42,'Merciless One - Put It On 4'
UNION ALL SELECT 50259,0,0,42273,14,'Captain Taylor - Defending the Rift 1'
UNION ALL SELECT 50259,1,0,42284,14,'Captain Taylor - Defending the Rift 2'
UNION ALL SELECT 50259,2,0,44198,14,'Captain Taylor - Defending the Rift 3'
UNION ALL SELECT 50259,3,0,44226,14,'Captain Taylor - Defending the Rift 4'
UNION ALL SELECT 50259,4,0,44219,14,'Captain Taylor - Defending the Rift 5'
UNION ALL SELECT 50261,0,0,42273,14,'Legionnaire Nazgrim - Defending the Rift 1'
UNION ALL SELECT 50261,1,0,42284,14,'Legionnaire Nazgrim - Defending the Rift 2'
UNION ALL SELECT 50261,2,0,44164,14,'Legionnaire Nazgrim - Defending the Rift 3'
UNION ALL SELECT 50261,3,0,44226,14,'Legionnaire Nazgrim - Defending the Rift 4'
UNION ALL SELECT 50261,4,0,44219,14,'Legionnaire Nazgrim - Defending the Rift 5'
UNION ALL SELECT 44518,0,0,44165,12,'Erunak Stonespeaker - Defending the Rift 1'
UNION ALL SELECT 44518,1,0,44166,12,'Erunak Stonespeaker - Defending the Rift 2'
UNION ALL SELECT 44518,2,0,44212,14,'Erunak Stonespeaker - Defending the Rift 3'
UNION ALL SELECT 44524,0,0,44206,14,'Lady Naz''jar - Defending the Rift 1'
UNION ALL SELECT 44524,1,0,44208,14,'Lady Naz''jar - Defending the Rift 2'
UNION ALL SELECT 44524,2,0,44211,14,'Lady Naz''jar - Defending the Rift 3'
UNION ALL SELECT 44524,3,0,44213,14,'Lady Naz''jar - Defending the Rift 4'
) x JOIN `broadcast_text` b ON b.`ID`=x.b;

-- ---------------------------------------------------------------------------
-- 6. Gossip
-- ---------------------------------------------------------------------------
-- Engineers: fuel samples (options 1 to 7, option 4 has no item in the client) and another try with the merciless one (0)
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (11535,11536) AND `OptionID` BETWEEN 0 AND 7;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`VerifiedBuild`)
SELECT x.m,x.o,0,IF(b.`Text`<>'',b.`Text`,b.`Text1`),b.`ID`,1,1,x.v FROM (
SELECT 11535 m,0 o,41660 b,13623 v
UNION ALL SELECT 11535,1,42009,0
UNION ALL SELECT 11535,2,42010,0
UNION ALL SELECT 11535,3,42011,0
UNION ALL SELECT 11535,5,42014,0
UNION ALL SELECT 11535,6,42015,0
UNION ALL SELECT 11535,7,42016,13623
UNION ALL SELECT 11536,0,41662,15595
UNION ALL SELECT 11536,1,42009,0
UNION ALL SELECT 11536,2,42010,0
UNION ALL SELECT 11536,3,42011,0
UNION ALL SELECT 11536,5,42014,0
UNION ALL SELECT 11536,6,42015,0
UNION ALL SELECT 11536,7,42016,15595
) x JOIN `broadcast_text` b ON b.`ID`=x.b;
-- Erunak: enter the battle for the Abyssal Breach
DELETE FROM `gossip_menu_option` WHERE `MenuID`=11625 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`VerifiedBuild`)
SELECT 11625,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,0 FROM `broadcast_text` WHERE `ID`=42597;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (11535,11536,11625);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11535,0,0,0,47,0,25987,8,0,0,0,0,'','Show gossip option if quest Put It On is in progress'),
(15,11535,1,0,0,47,0,26106,8,0,0,0,0,'','Show gossip option if quest Fuel-ology 101 is in progress'),
(15,11535,1,0,0,2,0,56827,1,0,0,0,0,'','AND player has the Billowing Fuel Sample'),
(15,11535,2,0,0,47,0,26106,8,0,0,0,0,'','Show gossip option if quest Fuel-ology 101 is in progress'),
(15,11535,2,0,0,2,0,56828,1,0,0,0,0,'','AND player has the Atomic Fuel Sample'),
(15,11535,3,0,0,47,0,26106,8,0,0,0,0,'','Show gossip option if quest Fuel-ology 101 is in progress'),
(15,11535,3,0,0,2,0,56829,1,0,0,0,0,'','AND player has the Anemic Fuel Sample'),
(15,11535,5,0,0,47,0,26106,8,0,0,0,0,'','Show gossip option if quest Fuel-ology 101 is in progress'),
(15,11535,5,0,0,2,0,56831,1,0,0,0,0,'','AND player has the Smoky Fuel Sample'),
(15,11535,6,0,0,47,0,26106,8,0,0,0,0,'','Show gossip option if quest Fuel-ology 101 is in progress'),
(15,11535,6,0,0,2,0,56832,1,0,0,0,0,'','AND player has the Quick-Burning Fuel Sample'),
(15,11535,7,0,0,47,0,26106,8,0,0,0,0,'','Show gossip option if quest Fuel-ology 101 is in progress'),
(15,11535,7,0,0,2,0,56833,1,0,0,0,0,'','AND player has the Promising Fuel Sample'),
(15,11536,0,0,0,47,0,25988,8,0,0,0,0,'','Show gossip option if quest Put It On is in progress'),
(15,11536,1,0,0,47,0,26126,8,0,0,0,0,'','Show gossip option if quest The Perfect Fuel is in progress'),
(15,11536,1,0,0,2,0,56827,1,0,0,0,0,'','AND player has the Billowing Fuel Sample'),
(15,11536,2,0,0,47,0,26126,8,0,0,0,0,'','Show gossip option if quest The Perfect Fuel is in progress'),
(15,11536,2,0,0,2,0,56828,1,0,0,0,0,'','AND player has the Atomic Fuel Sample'),
(15,11536,3,0,0,47,0,26126,8,0,0,0,0,'','Show gossip option if quest The Perfect Fuel is in progress'),
(15,11536,3,0,0,2,0,56829,1,0,0,0,0,'','AND player has the Anemic Fuel Sample'),
(15,11536,5,0,0,47,0,26126,8,0,0,0,0,'','Show gossip option if quest The Perfect Fuel is in progress'),
(15,11536,5,0,0,2,0,56831,1,0,0,0,0,'','AND player has the Smoky Fuel Sample'),
(15,11536,6,0,0,47,0,26126,8,0,0,0,0,'','Show gossip option if quest The Perfect Fuel is in progress'),
(15,11536,6,0,0,2,0,56832,1,0,0,0,0,'','AND player has the Quick-Burning Fuel Sample'),
(15,11536,7,0,0,47,0,26126,8,0,0,0,0,'','Show gossip option if quest The Perfect Fuel is in progress'),
(15,11536,7,0,0,2,0,56833,1,0,0,0,0,'','AND player has the Promising Fuel Sample'),
(15,11625,0,0,0,47,0,26193,8,0,0,0,0,'','Show gossip option if quest Defending the Rift is in progress (Alliance)'),
(15,11625,0,0,1,47,0,26194,8,0,0,0,0,'','OR quest Defending the Rift is in progress (Horde)');

-- ---------------------------------------------------------------------------
-- 7. Scripts and spells
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_submarine_engineer' WHERE `entry` IN (41666,41669);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_merciless_one_put_on' WHERE `entry` IN (41814);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_egg_splosive_bunny' WHERE `entry` IN (42007,42099);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_shrinkage_totem' WHERE `entry` IN (42394);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_tentacle_horror' WHERE `entry` IN (41641);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_erunak_rift' WHERE `entry` IN (41600);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_rift_controller' WHERE `entry` IN (42565);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_rift_defender' WHERE `entry` IN (50259,50261,44518,42822);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_rift_attacker' WHERE `entry` IN (42818,42819,42820,42821);
UPDATE `gameobject_template` SET `AIName`='',`ScriptName`='go_vashjir_fuel_sampling_station' WHERE `entry`=203461;
UPDATE `gameobject_template` SET `AIName`='',`ScriptName`='go_vashjir_luring_totem' WHERE `entry`=203456;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (41641,42819);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (78547,78952,78955,79222,79223);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(78547,'spell_vashjir_oil_extrusion'),
(78952,'spell_vashjir_summon_possessed_torrent'),
(78955,'spell_vashjir_torrent'),
(79222,'spell_vashjir_torrent_area_attack'),
(79223,'spell_vashjir_torrent_area_attack');
-- Possessed Torrent: the spells whose tooltips name the enemies of the two quests. Vehicle 250 is the one of the
-- possessed Water Terror (30645), the original one is not known (estimate)
UPDATE `creature_template` SET `VehicleId`=250,`spell1`=78968,`spell2`=78972,`spell3`=79213,`spell4`=79222,`spell5`=79223,`spell6`=79224 WHERE `entry`=42325;
-- The devotees cast Fear, which takes the control away from the player for most of the fight (estimate)
UPDATE `creature_template` SET `mechanic_immune_mask`=`mechanic_immune_mask`|16 WHERE `entry`=42325;
-- Merciless Disguise inside L'ghorek while the brain is on its way
DELETE FROM `spell_area` WHERE `spell`=78729;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(78729,4971,26140,0,0,0,2,3,10,0),
(78729,5507,26140,0,0,0,2,3,10,0);
-- Spell targets
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (79238,77935,77951,78278,78511,79213,79222,79223,79224);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,77935,0,0,31,0,3,41590,0,0,0,0,'','Alliance Standard - Target Fathom-Caller Azrajar'),
(13,1,77935,0,0,36,0,0,0,0,1,0,0,'','AND target is dead'),
(13,1,77951,0,0,31,0,3,41590,0,0,0,0,'','Horde Standard - Target Fathom-Caller Azrajar'),
(13,1,77951,0,0,36,0,0,0,0,1,0,0,'','AND target is dead'),
(13,1,78278,0,0,31,0,3,41927,0,0,0,0,'','Eel Lure - Target Devious Great-Eel'),
(13,1,78278,0,0,36,0,0,0,0,0,0,0,'','AND target is alive'),
(13,1,78511,0,0,31,0,3,41927,0,0,0,0,'','Eel Lure - Target Devious Great-Eel'),
(13,1,78511,0,0,36,0,0,0,0,0,0,0,'','AND target is alive'),
(13,3,79213,0,0,31,0,3,42285,0,0,0,0,'','Essence Drain - Target Faceless Overseer'),
(13,3,79213,0,0,36,0,0,0,0,0,0,0,'','AND target is alive'),
(13,3,79222,0,0,31,0,3,41659,0,0,0,0,'','Water Blast - Target Hallazeal the Ascended'),
(13,3,79222,0,0,36,0,0,0,0,0,0,0,'','AND target is alive'),
(13,3,79222,0,1,31,0,3,42361,0,0,0,0,'','Water Blast - Target Ascended Zealot'),
(13,3,79222,0,1,36,0,0,0,0,0,0,0,'','AND target is alive'),
(13,1,79223,0,0,31,0,3,41659,0,0,0,0,'','Mass Concussion - Target Hallazeal the Ascended'),
(13,1,79223,0,0,36,0,0,0,0,0,0,0,'','AND target is alive'),
(13,3,79224,0,0,31,0,3,42361,0,0,0,0,'','Essence Drain - Target Ascended Zealot'),
(13,3,79224,0,0,36,0,0,0,0,0,0,0,'','AND target is alive'),
(13,1,79238,0,0,32,0,16,0,0,0,0,0,'','Kill Credit Full Circle - Target players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=79045;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,79045,0,0,31,1,3,47969,0,0,0,0,'','Attuned Runestone of Binding - Target Bound Torrent'),
(17,0,79045,0,0,36,1,0,0,0,0,0,0,'','AND target is alive');
-- Cage keys: every faction finds only its own one
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=1 AND `SourceGroup` IN (41652,41657) AND `SourceEntry` IN (57102,57118);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(1,41652,57102,0,0,6,0,469,0,0,0,0,0,'','Twilight Cage Key (Prisoners) only for the Alliance'),
(1,41652,57118,0,0,6,0,67,0,0,0,0,0,'','Twilight Cage Key (Prisoners) only for the Horde'),
(1,41657,57102,0,0,6,0,469,0,0,0,0,0,'','Twilight Cage Key (Prisoners) only for the Alliance'),
(1,41657,57118,0,0,6,0,67,0,0,0,0,0,'','Twilight Cage Key (Prisoners) only for the Horde');

-- ---------------------------------------------------------------------------
-- 8. SmartAI
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry` IN (42411,42410,41662,41663,41916);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI',`ScriptName`='' WHERE `entry` IN (203705,203709);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (42411,42410,41662,41663,41916);
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND `entryorguid` IN (203705,203709);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=41927 AND `id` BETWEEN 10 AND 13;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (41644,42051) AND `id`=10;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42411,0,0,0,19,0,100,0,26219,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Taylor - On Quest ''Full Circle'' Taken - Say Line 0'),
(42410,0,0,0,19,0,100,0,26221,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Legionnaire Nazgrim - On Quest ''Full Circle'' Taken - Say Line 0'),
(41662,0,0,0,10,0,100,0,1,30,2000,2000,1,85,79238,2,0,0,0,0,7,0,0,0,0,0,0,0,'Captain Glovaal - Within 0-30 Range Out of Combat LoS - Self Cast On Invoker ''Kill Credit Full Circle'''),
(41663,0,0,0,10,0,100,0,1,30,2000,2000,1,85,79238,2,0,0,0,0,7,0,0,0,0,0,0,0,'Captain "Jewels" Verne - Within 0-30 Range Out of Combat LoS - Self Cast On Invoker ''Kill Credit Full Circle'''),
(41916,0,0,1,10,0,100,0,1,5,2000,2000,1,85,78191,2,0,0,0,0,7,0,0,0,0,0,0,0,'Underlight Nibbler - Within 0-5 Range Out of Combat LoS - Self Cast On Invoker ''Create Underlight Nibbler'''),
(41916,0,1,0,61,0,100,0,0,0,0,0,0,41,500,60,0,0,0,0,1,0,0,0,0,0,0,0,'Underlight Nibbler - Within 0-5 Range Out of Combat LoS - Despawn In 500 ms'),
(41927,0,10,0,10,0,100,0,1,40,10000,10000,1,7,26019,1,0,0,0,0,7,0,0,0,0,0,0,0,'Devious Great-Eel - Within 0-40 Range Out of Combat LoS - Add Quest ''Enormous Eel Egg'''),
(41927,0,11,0,10,0,100,0,1,40,10000,10000,1,7,26090,1,0,0,0,0,7,0,0,0,0,0,0,0,'Devious Great-Eel - Within 0-40 Range Out of Combat LoS - Add Quest ''I Brought You This Egg'''),
(41927,0,12,0,6,0,100,0,0,0,0,0,0,12,42004,1,15000,0,0,0,1,0,0,0,0,0,0,0,'Devious Great-Eel - On Just Died - Summon Creature ''Oskar Digsong'''),
(41927,0,13,0,6,0,100,0,0,0,0,0,0,85,78519,2,0,0,0,0,7,0,0,0,0,0,0,0,'Devious Great-Eel - On Just Died - Self Cast On Invoker ''Summon Wolf'''),
(41644,0,10,0,6,0,100,0,0,0,0,0,0,33,42027,0,0,0,0,0,27,0,0,0,0,0,0,0,'Faceless Defiler - On Just Died - Quest Credit ''Into the Totem'''),
(42051,0,10,0,6,0,100,0,0,0,0,0,0,33,42027,0,0,0,0,0,27,0,0,0,0,0,0,0,'Faceless Defiler - On Just Died - Quest Credit ''Into the Totem'''),
(203705,1,0,1,70,0,100,0,2,0,0,0,0,33,42225,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cage - On Gameobject Activated - Quest Credit ''Prisoners'''),
(203705,1,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,9,42225,0,5,0,0,0,0,'Cage - On Gameobject Activated - Despawn Alliance Prisoner In 2000 ms'),
(203709,1,0,1,70,0,100,0,2,0,0,0,0,33,42234,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cage - On Gameobject Activated - Quest Credit ''Prisoners'''),
(203709,1,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,9,42234,0,5,0,0,0,0,'Cage - On Gameobject Activated - Despawn Horde Prisoner In 2000 ms');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceId`=0 AND `SourceEntry` IN (41662,41663,41916,41927,41644,42051);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,41662,0,0,47,0,26219,8,0,0,0,0,'','Quest credit if quest Full Circle is in progress'),
(22,1,41663,0,0,47,0,26221,8,0,0,0,0,'','Quest credit if quest Full Circle is in progress'),
(22,1,41916,0,0,47,0,26017,8,0,0,0,0,'','Nibbler follows if quest A Lure is in progress'),
(22,1,41916,0,1,47,0,26088,8,0,0,0,0,'','OR quest Here Fishie Fishie is in progress'),
(22,11,41927,0,0,47,0,26015,64,0,0,0,0,'','Egg if quest Phosphora Hunting is rewarded'),
(22,11,41927,0,0,47,0,26019,1,0,0,0,0,'','AND quest Enormous Eel Egg is not taken'),
(22,12,41927,0,0,47,0,26087,64,0,0,0,0,'','Egg if quest "Glow-Juice" is rewarded'),
(22,12,41927,0,0,47,0,26090,1,0,0,0,0,'','AND quest I Brought You This Egg is not taken'),
(22,13,41927,0,0,47,0,26021,10,0,0,0,0,'','Oskar if quest The Brothers Digsong 2 is in the log'),
(22,14,41927,0,0,47,0,26091,10,0,0,0,0,'','Wolf if quest Here Fishie Fishie 2 is in the log'),
(22,11,41644,0,0,29,1,42054,40,0,0,0,0,'','Quest credit if the Confinement Totem is within 40 yards (estimate)'),
(22,11,42051,0,0,29,1,42054,40,0,0,0,0,'','Quest credit if the Confinement Totem is within 40 yards (estimate)');
