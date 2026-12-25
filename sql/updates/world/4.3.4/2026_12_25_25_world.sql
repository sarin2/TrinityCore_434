-- Uldum: quests of Adarrah and Harrison Jones from Easy Money (27003) to Tailgunner! (27905), their quest givers were never spawned
-- Positions come from the summon spells of the client and from the quest points of interest, texts from broadcast_text, gossip menus were already there
-- The cutscenes with cloned players are shortened to the lines, the travel and the credit
-- Estimates: orientations, Powder Keg, height of starlight and heads, Harrison's jump, flight path of the bomber, Neferset Jailer

-- 399800: Adarrah in Tanaris (27003, 28295, 28296, 28557, 28558), position of spell 86751
-- 399801: Lady Humps, position of spell 86753, clicking her starts Easy Money
-- 399802: Adarrah in the cage (27003), position of spell 87129
-- 399803: Harrison Jones in Khartut's Tomb (27993, 27141), position of spell 84278
-- 399804: Harrison Jones at the Obelisk of the Stars (27141, 27176, 27179, 27196)
-- 399805: Harrison Jones in the Chamber of the Stars (27196 to 27669)
-- 399806: Harrison Jones south of the Obelisk of the Stars (27669)
-- 399807: Harrison Jones at the Obelisk of the Sun (27899 to 27905)
-- 399808: Harrison Jones at the Vir'naal Dam (27905)
DELETE FROM `creature` WHERE `guid` BETWEEN 399800 AND 399808;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(399800, 44833, 1, 440, 980, 1, 169, -8920.7, -2261.42, 8.8776, 4.2, 120, 0, 0),
(399801, 46517, 1, 440, 980, 1, 169, -8929.95, -2265.47, 8.87726, 4.2, 120, 0, 0),
(399802, 46873, 1, 5034, 5599, 1, 169, -10995, -1258.1, 13.2426, 1.57, 120, 0, 0),
(399803, 44860, 1, 5034, 5455, 1, 169, -8951.19, -1545.78, 94.4544, 0.35, 120, 0, 0),
(399804, 45180, 1, 5034, 5423, 1, 169, -9210, -1557, 65.4525, 0.1, 120, 0, 0),
(399805, 45296, 1, 5034, 5431, 1, 169, -9186, -1554, -172.56, 3.1, 120, 0, 0),
(399806, 48034, 1, 5034, 5423, 1, 169, -9427, -1516, 67.603, 3.0, 120, 0, 0),
(399807, 46978, 1, 5034, 5460, 1, 169, -10386.4, -282.37, 336.594, 4.7, 120, 0, 0),
(399808, 48082, 1, 5034, 5451, 1, 169, -9749, -974, 48.0, 2.4, 120, 0, 0);

-- 399800: Powder Keg, 399801-399807: Suspended Starlight (27549), 399808-399810: Watcher Heads (27624), 399811: spell focus for the Orbs of the Stars (27669)
-- 399812: Neferset Frond (27922), 399813-399815: Bale of Hay (27923 needs five, there were two)
DELETE FROM `gameobject` WHERE `guid` BETWEEN 399800 AND 399815;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(399800, 205394, 1, 5034, 5455, 1, 169, -8943.5, -1543.2, 94.4522, 0, 0, 0, 0, 1, 120, 255, 1),
(399811, 206023, 1, 5034, 5431, 1, 169, -9261, -1552, -163, 0, 0, 0, 0, 1, 120, 255, 1),
(399812, 206579, 1, 5034, 5599, 1, 169, -10965, -1381, 10.808, 0, 0, 0, 0, 1, 120, 255, 1),
(399813, 206684, 1, 5034, 5599, 1, 169, -11145, -1450, 10.808, 0, 0, 0, 0, 1, 120, 255, 1),
(399814, 206684, 1, 5034, 5599, 1, 169, -11025, -1397, 10.808, 0, 0, 0, 0, 1, 120, 255, 1),
(399815, 206684, 1, 5034, 5599, 1, 169, -11135, -1382, 10.808, 0, 0, 0, 0, 1, 120, 255, 1);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(399801, 205582, 1, 5034, 5431, 1, 169, -9212, -1739, -168.3, 0, 0, 0, 0, 1, 30, 255, 1),
(399802, 205582, 1, 5034, 5431, 1, 169, -9122, -1624, -169.9, 0, 0, 0, 0, 1, 30, 255, 1),
(399803, 205582, 1, 5034, 5431, 1, 169, -9079, -1400, -168.1, 0, 0, 0, 0, 1, 30, 255, 1),
(399804, 205582, 1, 5034, 5431, 1, 169, -9215, -1378, -168.2, 0, 0, 0, 0, 1, 30, 255, 1),
(399805, 205582, 1, 5034, 5431, 1, 169, -9385, -1366, -168.2, 0, 0, 0, 0, 1, 30, 255, 1),
(399806, 205582, 1, 5034, 5431, 1, 169, -9393, -1407, -169.9, 0, 0, 0, 0, 1, 30, 255, 1),
(399807, 205582, 1, 5034, 5431, 1, 169, -9446, -1694, -168.2, 0, 0, 0, 0, 1, 30, 255, 1),
(399808, 205887, 1, 5034, 5431, 1, 169, -9120, -1523, -167.02, 0, 0, 0, 0, 1, 30, 255, 1),
(399809, 205886, 1, 5034, 5431, 1, 169, -9187, -1694, -167.02, 0, 0, 0, 0, 1, 30, 255, 1),
(399810, 205884, 1, 5034, 5431, 1, 169, -9378, -1600, -167.02, 0, 0, 0, 0, 1, 30, 255, 1);

-- Both have to be done before On to Something (27196), as exclusive group with a positive number only one of them could be taken
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-27176 WHERE `ID` IN (27176, 27179);

-- The quests that only send the player to Adarrah are not required for Easy Money
UPDATE `quest_template_addon` SET `NextQuestID`=0, `BreadcrumbForQuestId`=27003 WHERE `ID` IN (28295, 28296, 28557, 28558);

-- Gossip options without type are never shown
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID` IN (11967, 12037) AND `OptionID`=0;

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (44833, 46517, 46873, 48028, 48029, 44860, 45180, 45238, 45296, 48034, 45291, 47285, 46978, 47032, 47092);
UPDATE `creature_template` SET `npcflag` = `npcflag` | 16777216 WHERE `entry` IN (46517, 47092);
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~33554432 WHERE `entry`=47092;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (205394, 206579);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (46517, 47092);
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(46517, 84292, 1, 0),
(47092, 63313, 1, 0);
DELETE FROM `vehicle_template_accessory` WHERE `entry`=47092;
INSERT INTO `vehicle_template_accessory` (`entry`, `accessory_entry`, `seat_id`, `minion`, `description`, `summontype`, `summontimer`) VALUES
(47092, 45275, 0, 1, 'Schnottz Bomber - Harrison Jones', 8, 0);

-- Adarrah: in the cage while Easy Money is active, in front of it otherwise
DELETE FROM `creature_template_addon` WHERE `entry` IN (46873, 48028);
INSERT INTO `creature_template_addon` (`entry`, `auras`) VALUES
(46873, '82358'),
(48028, '85096');
DELETE FROM `spell_area` WHERE `spell` IN (94567, 94568) AND `area`=5599;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(94567, 5599, 27003, 0, 0, 0, 2, 3, 10, 0),
(94568, 5599, 27003, 0, 0, 0, 2, 3, 65, 0);

-- The Orbs of the Stars let the mechanism absorb the light
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=89314;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(89314, 89317, 0, 'Orbs of the Stars - Uldum - Absorb Stars');

DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6284, 6288, 6289);
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(6284, 'SmartTrigger'),
(6288, 'SmartTrigger'),
(6289, 'SmartTrigger');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (84475, 87623, 88646, 89317);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (11967, 12037) AND `SourceEntry`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup` IN (46517, 47092);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (44860, 46978) AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (205394, 206579) AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(13, 1, 84475, 0, 0, 31, 0, 3, 45180, 0, 0, 'Summon Harrison 00 - at Harrison Jones'),
(13, 1, 87623, 0, 0, 31, 0, 3, 47032, 0, 0, 'Activate Guardian targets Titanic Guardian'),
(13, 1, 89317, 0, 0, 31, 0, 3, 45291, 0, 0, 'Uldum - Absorb Stars targets Staff Bunny'),
(13, 3, 88646, 0, 0, 31, 0, 5, 206684, 0, 0, 'Burn Hay targets Bale of Hay'),
(15, 11967, 0, 0, 0, 47, 0, 27196, 8, 0, 0, 'Harrison Jones - gossip option needs On to Something'),
(15, 12037, 0, 0, 0, 47, 0, 27431, 8, 0, 0, 'Harrison Jones - gossip option needs Tipping the Balance'),
(18, 46517, 84292, 0, 0, 47, 0, 27003, 8, 0, 0, 'Lady Humps - quest Easy Money taken'),
(18, 47092, 63313, 0, 0, 47, 0, 27905, 8, 0, 0, 'Schnottz Bomber - quest Tailgunner! taken'),
(22, 1, 44860, 0, 0, 47, 0, 27993, 8, 0, 0, 'Harrison Jones - quest Take it to \'Em! taken'),
(22, 3, 46978, 0, 0, 47, 0, 27905, 8, 0, 0, 'Harrison Jones - quest Tailgunner! taken'),
(22, 3, 46978, 0, 0, 29, 1, 47092, 50, 0, 1, 'Harrison Jones - no Schnottz Bomber near'),
(22, 1, 205394, 1, 0, 47, 0, 27141, 8, 0, 0, 'Powder Keg - quest Premature Explosionation taken'),
(22, 1, 206579, 1, 0, 47, 0, 27922, 8, 0, 0, 'Neferset Frond - quest Traitors! taken');

DELETE FROM `smart_scripts` WHERE `entryorguid`=46517 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4483300 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46873 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48029 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=206579 AND `source_type`=1;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4728500 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44860 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=205394 AND `source_type`=1;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4486000 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45180 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45238 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=6284 AND `source_type`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=6288 AND `source_type`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=6289 AND `source_type`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45296 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4529600 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45291 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4529100 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48034 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4803400 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47032 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46978 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47092 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46517, 0, 0, 0, 73, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4483300, 0, 2, 0, 0, 0, 19, 44833, 40, 0, 0, 0, 0, 0, 'Lady Humps - On Spellclick - Run Script on Adarrah'),
(4483300, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Adarrah - On Script - Say Line 0'),
(4483300, 9, 1, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Adarrah - On Script - Say Line 1'),
(4483300, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Adarrah - On Script - Say Line 2'),
(4483300, 9, 3, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 134, 89315, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Adarrah - On Script - Invoker Casts \'Fade to Black\''),
(4483300, 9, 4, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 134, 96180, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Adarrah - On Script - Invoker Casts \'Captured Trigger\''),
(46873, 0, 0, 0, 10, 0, 100, 0, 1, 15, 30000, 30000, 1, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Adarrah - On Player in Line of Sight - Say Line 0'),
(46873, 0, 1, 2, 20, 0, 100, 0, 27003, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Adarrah - On Quest \'Easy Money\' Finished - Say Line 1'),
(46873, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 48029, 4, 60000, 1, 0, 0, 8, 0, 0, 0, -11004, -1262, 13.243, 0, 'Adarrah - On Quest \'Easy Money\' Finished - Summon \'Neferset Jailer\''),
(48029, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 48028, 60, 0, 0, 0, 0, 0, 'Neferset Jailer - On Just Died - Adarrah Says Line 0'),
(206579, 1, 0, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4728500, 0, 2, 0, 0, 0, 10, 264521, 47285, 0, 0, 0, 0, 0, 'Neferset Frond - On Gossip Hello - Run Script on Siamat'),
(4728500, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 47478, 3, 26000, 0, 0, 0, 8, 0, 0, 0, -10955, -1392, 10.808, 5.4, 'Siamat - On Script - Summon \'Ramkahen Traitor\''),
(4728500, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 47478, 3, 26000, 0, 0, 0, 8, 0, 0, 0, -10950, -1389, 10.808, 5.1, 'Siamat - On Script - Summon \'Ramkahen Traitor\''),
(4728500, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 47478, 3, 26000, 0, 0, 0, 8, 0, 0, 0, -10960, -1396, 10.808, 5.7, 'Siamat - On Script - Summon \'Ramkahen Traitor\''),
(4728500, 9, 3, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Siamat - On Script - Say Line 0'),
(4728500, 9, 4, 0, 0, 0, 100, 0, 8000, 8000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Siamat - On Script - Say Line 1'),
(4728500, 9, 5, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 3, 47306, 0, 0, 0, 0, 0, 9, 47478, 0, 50, 0, 0, 0, 0, 'Siamat - On Script - Morph Ramkahen Traitors'),
(4728500, 9, 6, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 33, 47466, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Siamat - On Script - Kill Credit \'Betrayal Credit\''),
(44860, 0, 0, 0, 10, 0, 100, 0, 1, 25, 2000, 2000, 1, 134, 88270, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Player in Line of Sight - Invoker Casts \'Kill Credit\''),
(205394, 1, 0, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4486000, 0, 2, 0, 0, 0, 19, 44860, 40, 0, 0, 0, 0, 0, 'Powder Keg - On Gossip Hello - Run Script on Harrison Jones'),
(4486000, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Say Line 0'),
(4486000, 9, 1, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Say Line 1'),
(4486000, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 134, 84279, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Summon Chest 00\''),
(4486000, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 134, 84280, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Summon Chest 01\''),
(4486000, 9, 4, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Say Line 2'),
(4486000, 9, 5, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 134, 89315, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Fade to Black\''),
(4486000, 9, 6, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 134, 84338, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Teleport Player\''),
(4486000, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 134, 84345, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Kill Credit\''),
(45180, 0, 0, 1, 62, 0, 100, 0, 11967, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Gossip Option 0 Selected - Close Gossip'),
(45180, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 84475, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Gossip Option 0 Selected - Invoker Casts \'Summon Harrison 00\''),
(45238, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Just Summoned - Set Reactstate Passive'),
(45238, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Just Summoned - Set Active On'),
(45238, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Just Summoned - Say Line 0'),
(45238, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4523800, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Just Summoned - Start Waypoint'),
(45238, 0, 4, 0, 40, 0, 100, 0, 2, 4523800, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Waypoint 2 Reached - Say Line 1'),
(45238, 0, 5, 6, 58, 0, 100, 0, 4, 4523800, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Path Finished - Say Line 2'),
(45238, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 84565, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Path Finished - Cast \'Kill Credit\''),
(45238, 0, 7, 8, 61, 0, 100, 0, 0, 0, 0, 0, 0, 97, 8, 12, 0, 0, 0, 0, 8, 0, 0, 0, -9390, -1556, 1.479, 0, 'Harrison Jones - On Path Finished - Jump into the Chamber'),
(45238, 0, 8, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Path Finished - Despawn'),
(6284, 2, 0, 0, 46, 0, 100, 0, 6284, 0, 0, 0, 0, 33, 45757, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Kill Credit \'Floor Kill Credit\''),
(6288, 2, 0, 0, 46, 0, 100, 0, 6288, 0, 0, 0, 0, 33, 45760, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Kill Credit \'Northern Kill Credit\''),
(6289, 2, 0, 0, 46, 0, 100, 0, 6289, 0, 0, 0, 0, 33, 45759, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Kill Credit \'Southern Kill Credit\''),
(45296, 0, 0, 1, 62, 0, 100, 0, 12037, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Gossip Option 0 Selected - Close Gossip'),
(45296, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4529600, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Gossip Option 0 Selected - Run Script'),
(4529600, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Say Line 0'),
(4529600, 9, 1, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 134, 85930, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Summon Falling Rock 00\''),
(4529600, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 134, 85239, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Summon Dust 00\''),
(4529600, 9, 3, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 134, 85935, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Summon Falling Rock 01\''),
(4529600, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 134, 85937, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Summon Dust 03\''),
(4529600, 9, 5, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 134, 85936, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Summon Falling Rock 02\''),
(4529600, 9, 6, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 134, 85942, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Invoker Casts \'Summon Dust 08\''),
(4529600, 9, 7, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 33, 45742, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Kill Credit \'Chest Target\''),
(45291, 0, 0, 1, 8, 0, 100, 0, 89317, 0, 0, 0, 0, 33, 46283, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Staff Bunny - On Spellhit \'Uldum - Absorb Stars\' - Kill Credit \'Chamber of Stars Kill Credit\''),
(45291, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4529100, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Staff Bunny - On Spellhit \'Uldum - Absorb Stars\' - Run Script'),
(4529100, 9, 0, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 134, 89315, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Staff Bunny - On Script - Invoker Casts \'Fade to Black\''),
(4529100, 9, 1, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 134, 89349, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Staff Bunny - On Script - Invoker Casts \'Teleport Player\''),
(48034, 0, 0, 0, 20, 0, 100, 0, 27669, 0, 0, 0, 0, 80, 4803400, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Quest \'Do the Honors\' Finished - Run Script'),
(4803400, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Say Line 0'),
(4803400, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Say Line 1'),
(47032, 0, 0, 0, 0, 0, 100, 512, 8000, 8000, 16000, 19000, 0, 11, 87753, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - In Combat - Cast \'Blazing Eruption\''),
(47032, 0, 1, 0, 0, 0, 100, 512, 3000, 3000, 13000, 13000, 0, 11, 87656, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - In Combat - Cast \'Decrepit Ruin\''),
(47032, 0, 2, 0, 0, 0, 100, 512, 12000, 12000, 29000, 35000, 0, 11, 87698, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - In Combat - Cast \'Summon Meteor\''),
(47032, 0, 3, 4, 8, 0, 100, 0, 87623, 0, 0, 0, 0, 19, 33554688, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - On Spellhit \'Activate Guardian\' - Remove Flags Immune To Players & Not Selectable'),
(47032, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 87617, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - On Spellhit \'Activate Guardian\' - Remove Aura \'Uldum State Anim Kit\''),
(47032, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - On Spellhit \'Activate Guardian\' - Start Attacking'),
(47032, 0, 6, 0, 21, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33554688, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - On Reached Home - Set Flags Immune To Players & Not Selectable'),
(46978, 0, 0, 1, 19, 0, 100, 0, 27905, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Quest \'Tailgunner!\' Taken - Say Line 0'),
(46978, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 47092, 3, 120000, 0, 0, 0, 8, 0, 0, 0, -10384, -302.073, 335.127, 5.6, 'Harrison Jones - On Quest \'Tailgunner!\' Taken - Summon \'Schnottz Bomber\''),
(46978, 0, 2, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 12, 47092, 3, 120000, 0, 0, 0, 8, 0, 0, 0, -10384, -302.073, 335.127, 5.6, 'Harrison Jones - On Gossip Hello - Summon \'Schnottz Bomber\''),
(47092, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Just Summoned - Set Reactstate Passive'),
(47092, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 119, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Just Summoned - Set Fly On'),
(47092, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Just Summoned - Disable Gravity'),
(47092, 0, 3, 4, 27, 0, 100, 0, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Passenger Boarded - Remove Npc Flag Spellclick'),
(47092, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 136, 1, 24, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Passenger Boarded - Set Run Speed'),
(47092, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 136, 6, 24, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Passenger Boarded - Set Flight Speed'),
(47092, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Passenger Boarded - Set Active On'),
(47092, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4709200, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Passenger Boarded - Start Waypoint'),
(47092, 0, 8, 9, 58, 0, 100, 0, 6, 4709200, 0, 0, 0, 33, 47054, 0, 0, 0, 0, 0, 29, 2, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Path Finished - Kill Credit \'Schnottz Bomber\''),
(47092, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 63313, 0, 0, 0, 0, 0, 29, 2, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Path Finished - Remove Aura \'Ride Vehicle\''),
(47092, 0, 10, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 3000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Bomber - On Path Finished - Despawn');

DELETE FROM `creature_text` WHERE `CreatureID` IN (44833, 44860, 45238, 45296, 46873, 46978, 47285, 48028, 48034);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(44833, 0, 0, 'No, no, silly $r...', 12, 0, 100, 0, 0, 0, 46688, 0, 'Adarrah - Easy Money'),
(44833, 1, 0, 'No one rides the Lady!', 12, 0, 100, 0, 0, 0, 46689, 0, 'Adarrah - Easy Money'),
(44833, 2, 0, 'Okay, I\'ll lead the caravan to our destination. You stay in the back and make sure our tail is clean. Let me know when you\'re ready.', 12, 0, 100, 0, 0, 0, 46850, 0, 'Adarrah - Easy Money'),
(46873, 0, 0, 'Please don\'t break... please don\'t break....', 12, 0, 100, 0, 0, 0, 48271, 0, 'Adarrah - In the cage'),
(46873, 1, 0, 'Here comes the guard, $n!  Take him out!', 12, 0, 100, 0, 0, 0, 48273, 0, 'Adarrah - Easy Money finished'),
(48028, 0, 0, 'That cat-creature chained back there looks like he wants to talk.  Maybe he can help us... but be careful.', 12, 0, 100, 0, 0, 0, 48275, 0, 'Adarrah - Jailer dead'),
(47285, 0, 0, 'You\'re the last of your tribe with any sense left.  As a reward for giving us Prince Nadun, I grant you the gift that is your birthright and more!', 14, 0, 100, 0, 0, 0, 47610, 0, 'Siamat - Traitors!'),
(47285, 1, 0, 'Your makers failed you... your flawed race succumbed to the curse of flesh!  Lord Deathwing\'s gift makes you perfect again!', 14, 0, 100, 0, 0, 0, 47611, 0, 'Siamat - Traitors!'),
(44860, 0, 0, 'Whoa... easy, now.', 12, 0, 100, 0, 0, 0, 45284, 0, 'Harrison Jones - Premature Explosionation'),
(44860, 1, 0, 'BOMB! IT\'S A TRAP! RUN!', 14, 0, 100, 0, 0, 0, 45391, 0, 'Harrison Jones - Premature Explosionation'),
(44860, 2, 0, 'Quick, $n! Into the chests!', 12, 0, 100, 0, 0, 0, 45286, 0, 'Harrison Jones - Premature Explosionation'),
(45238, 0, 0, 'Let\'s go, $n. Stay close.', 12, 0, 100, 0, 0, 0, 45475, 0, 'Harrison Jones - On to Something'),
(45238, 1, 0, 'Stay alert, now. There\'s no telling what we might run into down here...', 12, 0, 100, 0, 0, 0, 45476, 0, 'Harrison Jones - On to Something'),
(45238, 2, 0, 'Watch your step!', 12, 0, 100, 0, 0, 0, 45474, 0, 'Harrison Jones - On to Something'),
(45296, 0, 0, 'Just stand back, $n. We wouldn\'t want $gyou:a pretty little thing like you; getting hurt.', 12, 0, 100, 0, 0, 0, 45686, 0, 'Harrison Jones - Tipping the Balance'),
(48034, 0, 0, 'I\'m going to need to research what we\'ve learned here, $n.', 12, 0, 100, 0, 0, 0, 48278, 0, 'Harrison Jones - Do the Honors'),
(48034, 1, 0, 'Meet me in Ramkahen and I\'ll tell you what our next step should be.', 12, 0, 100, 0, 0, 0, 48280, 0, 'Harrison Jones - Do the Honors'),
(46978, 0, 0, 'Quick! Into the plane!', 12, 0, 100, 0, 0, 0, 47096, 0, 'Harrison Jones - Tailgunner!');

DELETE FROM `waypoints` WHERE `entry` IN (4523800, 4709200);
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(4523800, 1, -9240, -1556, 67, 'Harrison Jones'),
(4523800, 2, -9290, -1556, 68, 'Harrison Jones'),
(4523800, 3, -9350, -1556, 65.5, 'Harrison Jones'),
(4523800, 4, -9372, -1556, 66, 'Harrison Jones'),
(4709200, 1, -10372, -318, 352, 'Schnottz Bomber'),
(4709200, 2, -10300, -420, 365, 'Schnottz Bomber'),
(4709200, 3, -10150, -600, 330, 'Schnottz Bomber'),
(4709200, 4, -9950, -800, 200, 'Schnottz Bomber'),
(4709200, 5, -9800, -920, 85, 'Schnottz Bomber'),
(4709200, 6, -9757, -968, 50, 'Schnottz Bomber');
