-- The Lost Isles, first island: phases
DELETE FROM `phase_area` WHERE `AreaId`=4720 AND `PhaseId` IN (170,171,172,179);
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(4720, 170, 'The Lost Isles - from the arrival until quest 14237 is taken'),
(4720, 171, 'The Lost Isles - from quest 14237 taken until quest 14241 is taken'),
(4720, 172, 'The Lost Isles - from quest 14241 taken until quest 14326 is taken'),
(4720, 179, 'The Lost Isles - from quest 14326 taken until quest 14245 is complete');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup` IN (170,171,172,179) AND `SourceEntry`=4720;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(26, 170, 4720, 0, 0, 47, 0, 14237, 1, 0, 0, 0, 0, '', 'Phase 170 if quest 14237 is not taken'),
(26, 171, 4720, 0, 0, 47, 0, 14237, 74, 0, 0, 0, 0, '', 'Phase 171 if quest 14237 is taken, complete or rewarded'),
(26, 171, 4720, 0, 0, 47, 0, 14241, 1, 0, 0, 0, 0, '', 'Phase 171 if quest 14241 is not taken'),
(26, 172, 4720, 0, 0, 47, 0, 14241, 74, 0, 0, 0, 0, '', 'Phase 172 if quest 14241 is taken, complete or rewarded'),
(26, 172, 4720, 0, 0, 47, 0, 14326, 1, 0, 0, 0, 0, '', 'Phase 172 if quest 14326 is not taken'),
(26, 179, 4720, 0, 0, 47, 0, 14326, 74, 0, 0, 0, 0, '', 'Phase 179 if quest 14326 is taken, complete or rewarded'),
(26, 179, 4720, 0, 0, 47, 0, 14245, 9, 0, 0, 0, 0, '', 'Phase 179 if quest 14245 is not complete');

-- Quest chain
-- 14001 and 14474 are the same quest from the same giver: only one is offered, the next quests accept both
DELETE FROM `creature_queststarter` WHERE (`id`=36600 AND `quest`=14474) OR (`id`=36608 AND `quest`=14239);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(36608, 14239);

UPDATE `quest_template_addon` SET `PrevQuestID`=14239 WHERE `ID` IN (14001, 14474);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (14014, 14019, 14473);
-- 14021, 14031 and 14233 are done side by side after 14248 and are all needed for 14234
UPDATE `quest_template_addon` SET `PrevQuestID`=14248, `NextQuestID`=14234, `ExclusiveGroup`=-14031 WHERE `ID` IN (14021, 14031, 14233);
-- Spells of the accepted quests: orc scout, Bastia, gyrochoppa, cyclone, Trade Prince Gallywix
UPDATE `quest_template_addon` SET `SourceSpellID`=68344 WHERE `ID`=14238;
UPDATE `quest_template_addon` SET `SourceSpellID`=68973 WHERE `ID`=14240;
UPDATE `quest_template_addon` SET `SourceSpellID`=68386 WHERE `ID`=14242;
UPDATE `quest_template_addon` SET `SourceSpellID`=68408 WHERE `ID`=14243;
UPDATE `quest_template_addon` SET `SourceSpellID`=68815 WHERE `ID`=14244;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (14014, 14019, 14473);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 14014, 0, 0, 8, 0, 14001, 0, 0, 0, 0, 0, '', 'Quest \'Get Our Stuff Back!\' is available if quest 14001 is rewarded'),
(19, 0, 14014, 0, 1, 8, 0, 14474, 0, 0, 0, 0, 0, '', 'Quest \'Get Our Stuff Back!\' is available if quest 14474 is rewarded'),
(19, 0, 14019, 0, 0, 8, 0, 14001, 0, 0, 0, 0, 0, '', 'Quest \'Monkey Business\' is available if quest 14001 is rewarded'),
(19, 0, 14019, 0, 1, 8, 0, 14474, 0, 0, 0, 0, 0, '', 'Quest \'Monkey Business\' is available if quest 14474 is rewarded'),
(19, 0, 14473, 0, 0, 8, 0, 14001, 0, 0, 0, 0, 0, '', 'Quest \'It\'s Our Problem Now\' is available if quest 14001 is rewarded'),
(19, 0, 14473, 0, 1, 8, 0, 14474, 0, 0, 0, 0, 0, '', 'Quest \'It\'s Our Problem Now\' is available if quest 14474 is rewarded');

-- Gossip options
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID` IN (10677, 10708, 10808);
-- Gobber is a banker (npcflag 131072)
UPDATE `gossip_menu_option` SET `OptionType`=9, `OptionNpcflag`=131072 WHERE `MenuID`=10722 AND `OptionID`=0;
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10724 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(10724, 0, 0, 'Warchief, I need another cyclone.', 36206, 1, 1, 0, 0, 0, 0, '', 0, 0);
DELETE FROM `creature_template_gossip` WHERE `CreatureID`=35769 AND `MenuID` IN (10677, 10823);
INSERT INTO `creature_template_gossip` (`CreatureID`, `MenuID`, `VerifiedBuild`) VALUES
(35769, 10677, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (10677, 10708, 10724, 10808);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10677, 0, 0, 0, 47, 0, 14021, 8, 0, 0, 0, 0, '', 'Another miner if quest 14021 is not complete'),
(15, 10708, 0, 0, 0, 47, 0, 14238, 10, 0, 0, 0, 0, '', 'Another scout if quest 14238 is in the log'),
(15, 10708, 1, 0, 0, 47, 0, 14240, 10, 0, 0, 0, 0, '', 'Bastia again if quest 14240 is in the log'),
(15, 10724, 0, 0, 0, 47, 0, 14243, 10, 0, 0, 0, 0, '', 'Another cyclone if quest 14243 is in the log'),
(15, 10808, 0, 0, 0, 47, 0, 14244, 10, 0, 0, 0, 0, '', 'Rocket sling if quest 14244 is in the log');

-- Texts of the scenes
DELETE FROM `creature_text` WHERE (`CreatureID`=36608 AND `GroupID` BETWEEN 0 AND 6) OR (`CreatureID`=36600 AND `GroupID`=1) OR (`CreatureID`=35813 AND `GroupID` BETWEEN 5 AND 7) OR (`CreatureID`=36145 AND `GroupID` BETWEEN 0 AND 1) OR (`CreatureID`=36161 AND `GroupID` BETWEEN 2 AND 5);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(35813, 5, 0, 'I thought you were going to keep these things off of me?', 12, 0, 100, 0, 0, 0, 0, 36002, 0, 'Frightened Miner to Player'),
(35813, 5, 1, 'How can I get my mining done if I\'m being attacked?', 12, 0, 100, 0, 0, 0, 0, 36003, 0, 'Frightened Miner to Player'),
(35813, 5, 2, 'We\'re going to die in here like all the others, aren\'t we?', 12, 0, 100, 0, 0, 0, 0, 36004, 0, 'Frightened Miner to Player'),
(35813, 5, 3, 'I want to go home now.', 12, 0, 100, 0, 0, 0, 0, 36005, 0, 'Frightened Miner to Player'),
(35813, 5, 4, 'They\'re not paying me enough for this. Wait! They\'re not paying me at all!', 12, 0, 100, 0, 0, 0, 0, 36006, 0, 'Frightened Miner to Player'),
(35813, 5, 5, 'I\'m here to mine, you\'re here to fight. Get it straight!', 12, 0, 100, 0, 0, 0, 0, 36007, 0, 'Frightened Miner to Player'),
(35813, 5, 6, 'These cave paintings are creeping me out. NOT TO MENTION THE MONKEYS TRYING TO KILL ME!', 12, 0, 100, 0, 0, 0, 0, 36008, 0, 'Frightened Miner to Player'),
(35813, 6, 0, 'I\'m certain that the kaja\'mite is having the same intelligence-increasing effect on the monkeys that it had on our ancient ancestors.', 12, 0, 100, 0, 0, 0, 0, 36009, 0, 'Frightened Miner to Player'),
(35813, 6, 1, 'We\'ve hit the jackpot in this place!', 12, 0, 100, 0, 0, 0, 0, 36013, 0, 'Frightened Miner to Player'),
(35813, 6, 2, 'The monkeys already extracted most of the kaja\'mite out of this deposit.', 12, 0, 100, 0, 0, 0, 0, 36015, 0, 'Frightened Miner to Player'),
(35813, 6, 3, 'What I wouldn\'t give for some explosives right about now.', 12, 0, 100, 0, 0, 0, 0, 36016, 0, 'Frightened Miner to Player'),
(35813, 7, 0, 'Let\'s move on.', 12, 0, 100, 0, 0, 0, 0, 36010, 0, 'Frightened Miner to Player'),
(35813, 7, 1, 'This chunk\'s been picked clean.', 12, 0, 100, 0, 0, 0, 0, 36011, 0, 'Frightened Miner to Player'),
(35813, 7, 2, 'I can\'t get anything else out of this one.', 12, 0, 100, 0, 0, 0, 0, 36012, 0, 'Frightened Miner to Player'),
(36145, 0, 0, 'A goblin? I must be seeing things. Throm-Ka and thank you, little one.', 12, 0, 100, 0, 0, 0, 0, 36182, 0, 'Thrall to Player'),
(36145, 1, 0, 'I will see you up top, $n. Thank you again for my freedom!', 12, 0, 100, 0, 0, 0, 0, 36558, 0, 'Thrall to Player'),
(36161, 2, 0, 'Power of the ocean, heed my call!', 14, 0, 100, 0, 0, 0, 0, 36199, 0, 'Thrall'),
(36161, 3, 0, 'Speed of the storm, heed my call!', 14, 0, 100, 0, 0, 0, 0, 36201, 0, 'Thrall'),
(36161, 4, 0, 'Winds of boundless fury, unleash your tempest upon the Alliance!', 14, 0, 100, 0, 0, 0, 0, 36202, 0, 'Thrall'),
(36161, 5, 0, 'Sons of Stormwall, descend and destroy those who would prevent me from protecting this world!', 14, 0, 100, 0, 0, 0, 0, 36203, 0, 'Thrall'),
(36600, 1, 0, 'That\'s $n?! Sorry, Doc, I thought $g he : she; was dead!', 12, 0, 100, 1, 0, 0, 0, 36577, 0, 'Geargrinder Gizmo to Player'),
(36608, 0, 0, 'Gizmo, what are you doing just sitting there? Don\'t you recognize who that is laying next to you?!', 12, 0, 100, 5, 0, 0, 0, 36543, 0, 'Doc Zapnozzle to Player'),
(36608, 1, 0, 'That\'s $n! $G He\'s : She\'s; the whole reason we\'re still breathing and not crispy fried critters back on Kezan.', 12, 0, 100, 25, 0, 0, 0, 36544, 0, 'Doc Zapnozzle to Player'),
(36608, 2, 0, 'Stay back, I\'m going to resuscitate $g him : her;! I hope these wet jumper cables don\'t kill us all!', 12, 0, 100, 1, 0, 0, 0, 36545, 0, 'Doc Zapnozzle to Player'),
(36608, 3, 0, 'Come on! Clear!', 12, 0, 100, 5, 0, 0, 0, 36546, 0, 'Doc Zapnozzle to Player'),
(36608, 4, 0, 'That\'s all I\'ve got. It\'s up to $g him : her; now. You hear me, $n? Come on, snap out of it! Don\'t go into the Light!', 12, 0, 100, 18, 0, 0, 0, 36547, 0, 'Doc Zapnozzle to Player'),
(36608, 5, 0, 'You made the right choice. We all owe you a great deal, $n. Try not to get yourself killed out here.', 12, 0, 100, 1, 0, 0, 0, 36548, 0, 'Doc Zapnozzle to Player'),
(36608, 6, 0, 'There are more survivors to tend to. I\'ll see you on the shore.', 12, 0, 100, 3, 0, 0, 0, 36549, 0, 'Doc Zapnozzle to Player');

-- Vehicles: Bastia, gyrochoppa and sling rockets fly by themselves, the cyclone gives its spells to the passenger
UPDATE `creature_template` SET `VehicleId`=503 WHERE `entry`=36585;
UPDATE `creature_template` SET `VehicleId`=551 WHERE `entry`=36143;
UPDATE `creature_template` SET `VehicleId`=508 WHERE `entry`=36178;
UPDATE `creature_template` SET `VehicleId`=524 WHERE `entry` IN (36505, 36514);

-- Scripts
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_doc_zapnozzle' WHERE `entry` IN (36608);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_goblin_survivor' WHERE `entry` IN (34748, 35649);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_bomb_throwing_monkey' WHERE `entry` IN (34699);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_frightened_miner' WHERE `entry` IN (35813);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_foreman_dampwick' WHERE `entry` IN (35769);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_orc_scout_farewell' WHERE `entry` IN (35918);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_si7_assassin' WHERE `entry` IN (36092);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_orc_scout' WHERE `entry` IN (36100);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_kilag_gorefang' WHERE `entry` IN (35917);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_bastia_cliffs' WHERE `entry` IN (36585);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_gyrochoppa' WHERE `entry` IN (36143);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_gyrochoppa_beach' WHERE `entry` IN (36127);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_thrall_captive' WHERE `entry` IN (36145);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_cyclone_of_the_elements' WHERE `entry` IN (36178);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_thrall_deck' WHERE `entry` IN (36161);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_gallywix_sling' WHERE `entry` IN (36513);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_sling_rocket_gallywix' WHERE `entry` IN (36514);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_sling_rocket' WHERE `entry` IN (36505);
UPDATE `creature` SET `ScriptName`='npc_lost_isles_geargrinder_gizmo' WHERE `guid`=389369 AND `id`=36600;
UPDATE `gameobject_template` SET `ScriptName`='go_lost_isles_escape_pod' WHERE `entry`=195188;
UPDATE `gameobject_template` SET `ScriptName`='go_lost_isles_rocket_sling' WHERE `entry`=196439;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (68211, 68212, 68280, 68345, 68445, 68838, 68840, 71091) AND `ScriptName` LIKE 'spell\_lost\_isles\_%';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(68211, 'spell_lost_isles_weed_whacker'),
(68212, 'spell_lost_isles_weed_whacker_aura'),
(68280, 'spell_lost_isles_ktc_snapflash'),
(68345, 'spell_lost_isles_infrared_infradead_complete'),
(68445, 'spell_lost_isles_lightning_strike'),
(68838, 'spell_lost_isles_rope_ladder'),
(68840, 'spell_lost_isles_rope_ladder'),
(71091, 'spell_lost_isles_town_in_a_box_plunger');

-- The Nitro-Potassium Bananas work on living Bomb-Throwing Monkeys only
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=67917;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 67917, 0, 0, 31, 1, 3, 34699, 0, 0, 12, 0, '', 'Nitro-Potassium Bananas - target is a Bomb-Throwing Monkey'),
(17, 0, 67917, 0, 0, 36, 1, 0, 0, 0, 0, 12, 0, '', 'Nitro-Potassium Bananas - target is alive');

-- Flippers while the escape pods are opened, the sight of the cave paintings while they are photographed
DELETE FROM `spell_area` WHERE `spell` IN (68258, 70661, 70678, 70680, 70681);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(68258, 4720, 14001, 0, 0, 0, 2, 3, 10, 0),
(68258, 4720, 14474, 0, 0, 0, 2, 3, 10, 0),
(70661, 4778, 14031, 0, 0, 0, 2, 3, 8, 0),
(70678, 4778, 14031, 0, 0, 0, 2, 3, 8, 0),
(70680, 4778, 14031, 0, 0, 0, 2, 3, 8, 0),
(70681, 4778, 14031, 0, 0, 0, 2, 3, 8, 0);

-- The rope ladders lead to the deck of the Vengeance Wake
DELETE FROM `spell_target_position` WHERE `ID` IN (68488, 68489) AND `EffectIndex`=0;
INSERT INTO `spell_target_position` (`ID`, `EffectIndex`, `MapID`, `PositionX`, `PositionY`, `PositionZ`, `Orientation`, `VerifiedBuild`) VALUES
(68488, 0, 648, 973.5, 3824, 9.2, 0.3, 0),
(68489, 0, 648, 985, 3818, 9.2, 1.5, 0);

-- Creatures and objects which were spawned twice at the same place
DELETE FROM `creature` WHERE `map`=648 AND `guid` IN (
253762, 253763, 253770, 389439, 389441, 389444, 389624, 389633, 389636, 389768, 390205, 390208, 390220,
390294, 390300, 390301, 390302, 390342, 390918, 390954, 390955);
DELETE FROM `creature_addon` WHERE `guid` IN (
253762, 253763, 253770, 389439, 389441, 389444, 389624, 389633, 389636, 389768, 390205, 390208, 390220,
390294, 390300, 390301, 390302, 390342, 390918, 390954, 390955);
DELETE FROM `gameobject` WHERE `map`=648 AND `guid` IN (
223153, 223154, 223155, 223156, 223157, 223158, 223159, 223160, 223161, 223162, 223163, 223164, 223165,
223166, 223167, 223168, 223170, 223172, 223173, 223174, 223175, 223176, 223177, 223179, 223181, 223183,
223184, 223185, 223187, 223188, 223189, 223190, 223191, 223192, 223194, 238609, 238610, 238614, 238625,
238626, 238627, 238628, 238629, 238630, 238633, 238634, 238635, 238636, 238637, 238638);

-- Every player needs 6 escape pods and 50 sailors
UPDATE `gameobject` SET `spawntimesecs`=60 WHERE `map`=648 AND `id`=195188;
UPDATE `creature` SET `spawntimesecs`=90 WHERE `map`=648 AND `id`=36176 AND `PhaseId`=179;

-- The rope ladders are also needed after Thrall was freed
DELETE FROM `gameobject` WHERE `guid` IN (241100, 241101);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(241100, 196396, 648, 4720, 4783, 1, 0, 1, 179, 0, -1, 965.863, 3821.98, -3.89254, 5.86431, 0, 0, -0.207912, 0.978148, 300, 255, 1, '', 0),
(241101, 196397, 648, 4720, 4783, 1, 0, 1, 179, 0, -1, 989.276, 3810.35, -3.9846, 2.68781, 0, 0, 0.97437, 0.224951, 300, 255, 1, '', 0);

-- Quest givers speak when a quest is accepted
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (35650, 35875, 35893, 36112, 36425, 36470);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (35650, 35875, 35893, 36112, 36425, 36470);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35650, 0, 0, 0, 19, 0, 100, 0, 14014, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sassy Hardwrench - On Quest 14014 Accepted - Say Line 0'),
(35650, 0, 1, 0, 19, 0, 100, 0, 14248, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sassy Hardwrench - On Quest 14248 Accepted - Say Line 1'),
(35650, 0, 2, 0, 19, 0, 100, 0, 14234, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sassy Hardwrench - On Quest 14234 Accepted - Say Line 2'),
(35875, 0, 0, 0, 19, 0, 100, 0, 14235, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Aggra - On Quest 14235 Accepted - Say Line 0'),
(35875, 0, 1, 0, 19, 0, 100, 0, 14237, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Aggra - On Quest 14237 Accepted - Say Line 1'),
(35893, 0, 0, 0, 19, 0, 100, 0, 14236, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kilag Gorefang - On Quest 14236 Accepted - Say Line 0'),
(35893, 0, 1, 0, 19, 0, 100, 0, 14303, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kilag Gorefang - On Quest 14303 Accepted - Say Line 1'),
(36112, 0, 0, 0, 19, 0, 100, 0, 14241, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Scout Brax - On Quest 14241 Accepted - Say Line 0'),
(36425, 0, 0, 0, 19, 0, 100, 0, 14244, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sassy Hardwrench - On Quest 14244 Accepted - Say Line 0'),
(36470, 0, 0, 0, 19, 0, 100, 0, 14245, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Foreman Dampwick - On Quest 14245 Accepted - Say Line 0');

-- Aggra, Kilag Gorefang and the orcs and infiltrators beside Aggra are immune to creatures (512) like Scout Brax:
-- the enemies stand side by side, their fight killed Aggra and nobody could go on for 5 minutes
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|512 WHERE `entry` IN (35875, 35882, 35891, 35893, 35917);

-- The plants of the vale are rooted and use the spells which the client has for them
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_lost_isles_deadly_plant' WHERE `entry` IN (35896, 35897, 35995);
