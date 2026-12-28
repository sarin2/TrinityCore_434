-- Zul'Farrak: Gahz'rilla stays until he is killed, the gong calls him again only when he is gone without a kill (was gone after 5 minutes without a fight)
UPDATE `event_scripts` SET `datalong2`=86400000 WHERE `id`=2488 AND `command`=10 AND `datalong`=7273;

-- Zul'Farrak: Weegli leaves when Sergeant Bly turns on the players
DELETE FROM `creature_text` WHERE `CreatureID`=7607 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(7607, 2, 0, 'I''m out of here!', 12, 0, 100, 0, 0, 0, 0, 3811, 0, 'weegli blastfuse SAY_WEEGLI_OUT_OF_HERE');

-- Zul'Farrak: second option of Sergeant Bly, only shown with the quest Divino-matic Rod (npc_sergeant_bly)
DELETE FROM `gossip_menu_option` WHERE `MenuID`=941 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(941, 0, 0, 'Hey Bly!  Bilgewizzle wants his divino-matic rod back!', 3809, 1, 1, 0, 0, 0, 0, NULL, 0, 0);

-- Maraudon: the three quests are offered when the players walk in (purple entrance, orange entrance, behind the pools of the inner part), nobody gave them before
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6316, 6325, 6326);
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(6316, 'SmartTrigger'),
(6325, 'SmartTrigger'),
(6326, 'SmartTrigger');

DELETE FROM `smart_scripts` WHERE `source_type`=2 AND `entryorguid` IN (6316, 6325, 6326);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(6316, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 27692, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Princess Theradras'''),
(6325, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 27697, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Corruption in Maraudon'''),
(6326, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 27698, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Servants of Theradras''');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (6316, 6325, 6326) AND `SourceId`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 6316, 2, 0, 14, 0, 27692, 0, 0, 0, 0, 0, '', 'Area trigger 6316 - only without the quest Princess Theradras'),
(22, 1, 6316, 2, 0, 27, 0, 36, 3, 0, 0, 0, 0, '', 'Area trigger 6316 - from level 36'),
(22, 1, 6325, 2, 0, 14, 0, 27697, 0, 0, 0, 0, 0, '', 'Area trigger 6325 - only without the quest Corruption in Maraudon'),
(22, 1, 6325, 2, 0, 27, 0, 32, 3, 0, 0, 0, 0, '', 'Area trigger 6325 - from level 32'),
(22, 1, 6326, 2, 0, 14, 0, 27698, 0, 0, 0, 0, 0, '', 'Area trigger 6326 - only without the quest Servants of Theradras'),
(22, 1, 6326, 2, 0, 27, 0, 34, 3, 0, 0, 0, 0, '', 'Area trigger 6326 - from level 34');

-- Sunken Temple: Dreamscythe and Weaver are summoned by the instance script (they stay until they are killed)
DELETE FROM `smart_scripts` WHERE `entryorguid`=5710 AND `source_type`=0 AND `id` IN (10, 11);

-- Sunken Temple: Dreamscythe first yells 'You know not what you do!', then 'Turn back!' when players come near
DELETE FROM `smart_scripts` WHERE `entryorguid`=5721 AND `source_type`=0 AND `id` IN (0, 1, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5721, 0, 0, 1, 1, 0, 100, 1, 42000, 42000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dreamscythe - Out of Combat 42 s - Say Line 1 (No Repeat)'),
(5721, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dreamscythe - Out of Combat 42 s - Set Event Phase 1 (No Repeat)'),
(5721, 0, 4, 0, 10, 1, 100, 1, 0, 80, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dreamscythe - Within 0-80 Range Out of Combat LoS - Say Line 0 (Phase 1) (No Repeat)');

-- Sunken Temple: Avatar of Hakkar, two yells and the gates of his room (instance data 2: 1 = fight, 0 = lost)
DELETE FROM `creature_text` WHERE `CreatureID`=8443;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(8443, 0, 0, 'I AM HERE!', 14, 0, 100, 0, 0, 0, 4545, 0, 'Avatar of Hakkar'),
(8443, 1, 0, 'DIE, MORTALS!', 14, 0, 100, 0, 0, 0, 4546, 0, 'Avatar of Hakkar');

DELETE FROM `smart_scripts` WHERE `entryorguid`=8443 AND `source_type`=0 AND `id` BETWEEN 4 AND 7;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8443, 0, 4, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Avatar of Hakkar - On Just Summoned - Say Line 0'),
(8443, 0, 5, 6, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Avatar of Hakkar - On Aggro - Say Line 1'),
(8443, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 34, 2, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Avatar of Hakkar - On Aggro - Set Instance Data 2 to 1'),
(8443, 0, 7, 0, 7, 0, 100, 0, 0, 0, 0, 0, 0, 34, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Avatar of Hakkar - On Evade - Set Instance Data 2 to 0');

UPDATE `gameobject_template` SET `ScriptName`='go_shrine_of_the_soulflayer' WHERE `entry`=208321;

-- Sunken Temple: the egg, the scroll and the shrine call only one Avatar in an instance (spell Awaken the Soulflayer)
DELETE FROM `spell_script_names` WHERE `spell_id`=12346;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(12346, 'spell_awaken_the_soulflayer');

-- Sunken Temple: Lord Itharius gives the Egg of Hakkar again
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12092 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12092, 0, 0, 'I intend to fight the Soulflayer, but I have no way of summoning him.  Can you assist me?', 50893, 1, 1, 0, 0, 0, 0, '', 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12092;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12092, 0, 0, 0, 2, 0, 10465, 1, 1, 1, 0, 0, '', 'Lord Itharius - option only without the Egg of Hakkar');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=46077;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46077 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46077, 0, 0, 1, 62, 0, 100, 0, 12092, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lord Itharius - On Gossip Option 0 Selected - Close Gossip'),
(46077, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 96358, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lord Itharius - On Gossip Option 0 Selected - Invoker Casts Create Egg of Hakkar');

-- Gnomeregan: Mekgineer Thermaplugg has a C++ script (spells of the state after the hotfix of 2010-12-21, bomb assemblies with their buttons)
UPDATE `creature_template` SET `AIName`='', `ScriptName`='boss_mekgineer_thermaplugg' WHERE `entry`=7800;
DELETE FROM `smart_scripts` WHERE `entryorguid`=7800 AND `source_type`=0;
UPDATE `gameobject_template` SET `ScriptName`='go_gnome_face_button' WHERE `entry` BETWEEN 142214 AND 142219;
-- a Walking Bomb explodes when it has reached somebody, not at the first sight
UPDATE `smart_scripts` SET `event_type`=9, `event_param1`=0, `event_param2`=5, `event_param3`=1000, `event_param4`=1000, `event_flags`=2, `comment`='Walking Bomb - Within 0-5 Range - Cast ''Walking Bomb Effect'' (Normal Dungeon)' WHERE `entryorguid`=7915 AND `source_type`=0 AND `id`=0;
-- they come without end and give no experience (StaticFlags 6 of the client data: no experience, no loot)
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|64 WHERE `entry`=7915;

-- Gnomeregan: the Workshop Door needs no key any more
UPDATE `gameobject_template_addon` SET `flags`=32 WHERE `entry`=90858;

-- Gnomeregan: chests with parachutes at the edge above the Hall of Gears
DELETE FROM `gameobject` WHERE `guid` IN (416600, 416601);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(416600, 208325, 90, 721, 721, 1, 0, 1, 169, 0, -1, -404.5, 50.5, -154.767, 4.71239, 0, 0, 0.707107, -0.707107, 300, 255, 1),
(416601, 208325, 90, 721, 721, 1, 0, 1, 169, 0, -1, -440, 50, -154.024, 4.71239, 0, 0, 0.707107, -0.707107, 300, 255, 1);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=208325;
DELETE FROM `smart_scripts` WHERE `entryorguid`=208325 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(208325, 1, 0, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 56, 60680, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Extra Parachutes - On Gossip Hello - Add Item S.A.F.E. "Parachute"');

-- Razorfen Kraul: Willix the Importer is back at his start point one minute after his death or his farewell
UPDATE `creature` SET `spawntimesecs`=60 WHERE `guid`=87445 AND `id`=4508;

-- Uldaman: Archaedas, emote when he wakes
DELETE FROM `creature_text` WHERE `CreatureID`=2748 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(2748, 4, 0, '%s breaks free from his stone slumber!', 16, 0, 100, 0, 0, 0, 3399, 0, 'Archaedas On Awaken');

-- Scarlet Monastery: Azshir the Sleepless walks in the Graveyard, the instance script decides whether he is there (group 680)
DELETE FROM `creature` WHERE `guid`=416600;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(416600, 6490, 189, 796, 796, 1, 0, 1, 169, 0, -1, 0, 0, 1795, 1300, 18.6, 1.57, 43200, 20, 0, 0, 0, 1);
DELETE FROM `spawn_group_template` WHERE `groupId`=680;
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(680, 'Scarlet Monastery - Azshir the Sleepless', 4);
DELETE FROM `spawn_group` WHERE `groupId`=680;
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(680, 0, 416600);
