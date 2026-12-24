-- Legendary quest line of the rogues: Fangs of the Father
-- Timers, spawn positions and proc chances are not part of the client files, these values are estimates.

SET @CGUID := 398000;
SET @NPCTEXT := 921100;

-- Scripts and flags of the creatures
UPDATE `creature_template` SET `ScriptName`='npc_fangs_mostrasz_redoubt' WHERE `entry`=56314;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_mostrasz_mount' WHERE `entry`=56333;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_mostrasz_cave' WHERE `entry`=56375;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_infiltration_guard' WHERE `entry` IN (56455, 56456, 57755, 58072, 57805, 57806, 57810, 57861, 57883, 57892, 57893);
UPDATE `creature_template` SET `ScriptName`='npc_fangs_reinforcement' WHERE `entry` IN (56515, 57812, 57894);
UPDATE `creature_template` SET `ScriptName`='npc_fangs_cutscene_controller' WHERE `entry`=57759;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_finale_controller' WHERE `entry`=58121;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_wrathion' WHERE `entry`=57777;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_wrathion_betrayed' WHERE `entry`=58038;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_lord_hiram_creed' WHERE `entry`=57802;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_arcane_containment_device' WHERE `entry`=58150;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_arcane_pillar' WHERE `entry`=58039;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_blazing_shadows' WHERE `entry`=58148;
UPDATE `creature_template` SET `ScriptName`='npc_fangs_nalice' WHERE `entry`=57910;
UPDATE `creature_template` SET `VehicleId`=1907 WHERE `entry`=56333;
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry` IN (56657, 58150);
UPDATE `creature_template` SET `npcflag`=2 WHERE `entry`=58038;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (55488, 57800, 57801);
-- The bunnies are not visible as targets for attacks
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|768 WHERE `entry` IN (56657, 57759, 58039, 58042, 58121, 58150);

-- Hagara the Stormbinder: the decoder ring of the quest Proving Your Worth can be stolen
UPDATE `creature_template` SET `pickpocketloot`=55689 WHERE `entry` IN (55689, 57462, 57955, 57956);
DELETE FROM `pickpocketing_loot_template` WHERE `Entry`=55689;
INSERT INTO `pickpocketing_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(55689, 74246, 0, 100, 1, 1, 0, 1, 1, 'Hagara the Stormbinder - Cryptomancer''s Decoder Ring');

-- Madness of Deathwing: the elementium gems and the fragment of Deathwing's jaw do not exclude each other
DELETE FROM `gameobject_loot_template` WHERE `Entry` IN (41161, 41177, 41194, 41207) AND `Item` IN (77952, 78352);
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(41161, 77952, 0, 100, 0, 1, 0, 1, 3, NULL),
(41161, 78352, 0, 100, 1, 1, 0, 1, 1, NULL),
(41177, 77952, 0, 100, 0, 1, 0, 1, 3, NULL),
(41177, 78352, 0, 100, 1, 1, 0, 1, 1, NULL),
(41194, 77952, 0, 100, 0, 1, 0, 1, 3, NULL),
(41194, 78352, 0, 100, 1, 1, 0, 1, 1, NULL),
(41207, 77952, 0, 100, 0, 1, 0, 1, 3, NULL),
(41207, 78352, 0, 100, 1, 1, 0, 1, 1, NULL);

-- Quests
UPDATE `quest_template` SET `StartItem`=78339, `RequiredItemId1`=78339, `RequiredItemCount1`=1, `RequiredItemId2`=77945, `RequiredItemCount2`=1, `RequiredItemId3`=77946, `RequiredItemCount3`=1, `RewardItem1`=77947, `RewardAmount1`=1, `RewardItem2`=77948, `RewardAmount2`=1 WHERE `ID`=30113;
UPDATE `quest_template` SET `RequiredItemId1`=78352, `RequiredItemCount1`=1, `RequiredItemId2`=77947, `RequiredItemCount2`=1, `RequiredItemId3`=77948, `RequiredItemCount3`=1 WHERE `ID`=30118;
UPDATE `quest_template_addon` SET `PrevQuestID`=30106 WHERE `ID`=30107;
UPDATE `quest_template_addon` SET `PrevQuestID`=30107 WHERE `ID`=30108;
UPDATE `quest_template_addon` SET `PrevQuestID`=30109 WHERE `ID`=30113;
UPDATE `quest_template_addon` SET `PrevQuestID`=30113 WHERE `ID`=30116;
UPDATE `quest_template_addon` SET `PrevQuestID`=30116 WHERE `ID`=30118;
UPDATE `quest_template_addon` SET `AllowableClasses`=8 WHERE `ID` IN (30092, 30093, 30106, 30108, 30113, 30118);
UPDATE `quest_template_addon` SET `ProvidedItemCount`=1 WHERE `ID`=30113;

DELETE FROM `creature_queststarter` WHERE `quest` IN (30092, 30093, 30106, 30108, 30113, 30118);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(57770, 30093),
(57770, 30106),
(57770, 30113),
(57777, 30092),
(57777, 30108),
(57777, 30118);

DELETE FROM `creature_questender` WHERE `quest` IN (30092, 30093, 30106, 30108, 30113, 30118);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES
(57770, 30092),
(57770, 30093),
(57770, 30108),
(57777, 30106),
(57777, 30113),
(58038, 30118);

-- Phases
DELETE FROM `phase_area` WHERE `PhaseId` IN (535, 635, 640, 651);
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(3486, 535, 'Ravenholdt Manor - Infiltration'),
(3486, 651, 'Ravenholdt Manor - Betrayal'),
(5435, 635, 'Ruins of Gilneas City - Infiltration'),
(2562, 640, 'Karazhan - Infiltration'),
(2837, 640, 'Master''s Cellar - Infiltration');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup` IN (535, 635, 640, 651);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(26, 535, 3486, 0, 0, 47, 0, 29847, 8, 0, 0, 'Ravenholdt Manor - Phase 535 if quest 29847 is in progress'),
(26, 651, 3486, 0, 0, 47, 0, 30118, 2, 0, 0, 'Ravenholdt Manor - Phase 651 if quest 30118 is complete'),
(26, 651, 3486, 0, 1, 1, 0, 109916, 1, 0, 0, 'Ravenholdt Manor - Phase 651 during the final scene'),
(26, 635, 5435, 0, 0, 47, 0, 30093, 10, 0, 0, 'Ruins of Gilneas City - Phase 635 if quest 30093 is taken'),
(26, 640, 2562, 0, 0, 47, 0, 30109, 10, 0, 0, 'Karazhan - Phase 640 if quest 30109 is taken'),
(26, 640, 2837, 0, 0, 47, 0, 30109, 10, 0, 0, 'Master''s Cellar - Phase 640 if quest 30109 is taken');

-- Auras of the quest areas
DELETE FROM `spell_area` WHERE `spell` IN (105867, 105968, 106015, 106067, 109018, 109020, 109156, 109157, 109158, 109320, 109374, 109376, 110128);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(105867, 5155, 29934, 0, 0, 0, 2, 3, 8, 0),
(105968, 3486, 29934, 29847, 0, 0, 2, 3, 66, 9),
(106015, 3486, 29847, 0, 0, 0, 2, 3, 8, 0),
(106067, 3486, 29847, 0, 0, 0, 2, 3, 8, 0),
(109020, 3486, 29847, 30118, 0, 0, 2, 3, 66, 9),
(109018, 3486, 29847, 30118, 0, 0, 2, 3, 64, 9),
(110128, 3486, 30118, 0, 0, 0, 2, 3, 2, 0),
(109158, 5435, 30092, 30106, 0, 0, 2, 3, 74, 1),
(109156, 5435, 30093, 0, 0, 0, 2, 3, 8, 0),
(109157, 5435, 30093, 0, 0, 0, 2, 3, 8, 0),
(109320, 41, 30108, 30113, 0, 0, 2, 3, 74, 1),
(109374, 2562, 30109, 0, 0, 0, 2, 3, 8, 0),
(109374, 2837, 30109, 0, 0, 0, 2, 3, 8, 0),
(109376, 2562, 30109, 0, 0, 0, 2, 3, 8, 0),
(109376, 2837, 30109, 0, 0, 0, 2, 3, 8, 0);

-- Spells
DELETE FROM `spell_target_position` WHERE `ID` IN (105829, 106212, 106297, 109168, 109169, 109234, 109380, 109381, 109382, 109903);
INSERT INTO `spell_target_position` (`ID`, `EffectIndex`, `MapID`, `PositionX`, `PositionY`, `PositionZ`, `Orientation`, `VerifiedBuild`) VALUES
(105829, 0, 0, -3066, -3985, 267.5, 0.8, 0),
(106212, 0, 0, 16, -1452, 175.7, 5.2, 0),
(106297, 0, 0, 16, -1452, 175.7, 5.2, 0),
(109168, 0, 0, -1390, 1237.6, 35.7, 2.0, 0),
(109169, 0, 0, -1390, 1237.6, 35.7, 2.0, 0),
(109234, 0, 0, -1390, 1237.6, 35.7, 5.0, 0),
(109380, 0, 0, -11162.5, -2142, 65.3, 1.9, 0),
(109381, 0, 0, -11162.5, -2142, 65.3, 1.9, 0),
(109382, 0, 0, -11162.5, -2142, 65.3, 4.7, 0),
(109903, 0, 0, -11378, -2184, 23.1, 3.1, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_fangs\_%';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(106015, 'spell_fangs_watching_eye'),
(109156, 'spell_fangs_watching_eye'),
(109374, 'spell_fangs_watching_eye'),
(106220, 'spell_fangs_teleport_back_timer'),
(106298, 'spell_fangs_teleport_back_timer'),
(109170, 'spell_fangs_teleport_back_timer'),
(109171, 'spell_fangs_teleport_back_timer'),
(109235, 'spell_fangs_teleport_back_timer'),
(109383, 'spell_fangs_teleport_back_timer'),
(109384, 'spell_fangs_teleport_back_timer'),
(109385, 'spell_fangs_teleport_back_timer'),
(106212, 'spell_fangs_teleport_back'),
(106297, 'spell_fangs_teleport_back'),
(109168, 'spell_fangs_teleport_back'),
(109169, 'spell_fangs_teleport_back'),
(109234, 'spell_fangs_teleport_back'),
(109380, 'spell_fangs_teleport_back'),
(109381, 'spell_fangs_teleport_back'),
(109382, 'spell_fangs_teleport_back'),
(106561, 'spell_fangs_throw_grapple'),
(108994, 'spell_fangs_cutscene'),
(109916, 'spell_fangs_cutscene'),
(108994, 'spell_fangs_cutscene_summon'),
(109939, 'spell_fangs_golad_and_tiriosh'),
(109949, 'spell_fangs_fury_of_the_destroyer'),
(1752, 'spell_fangs_tilted_blades'),
(84617, 'spell_fangs_tilted_blades');

DELETE FROM `item_script_names` WHERE `Id`=74749;
INSERT INTO `item_script_names` (`Id`, `ScriptName`) VALUES
(74749, 'item_fangs_charging_decoder_ring');

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (56657, 58039, 58150);
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(56657, 106561, 1, 0),
(58039, 109940, 0, 0),
(58150, 110097, 1, 0);

-- Fear and Vengeance, The Sleeper and The Dreamer, Golad and Tiriosh
DELETE FROM `spell_proc` WHERE `SpellId` IN (109939, 109956, 109960);
INSERT INTO `spell_proc` (`SpellId`, `SpellPhaseMask`, `Chance`) VALUES
(109939, 2, 35),
(109956, 2, 35),
(109960, 2, 35);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (106561, 109235, 109669, 109920, 109951, 110004, 110097);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(13, 1, 106561, 0, 0, 31, 0, 3, 56657, 0, 0, 'Throw Grapple - Target Grapple Rope Bunny'),
(13, 3, 109235, 0, 0, 47, 0, 30093, 10, 0, 0, 'Teleport Back Timing Aura - Victory - Target rogues with quest 30093'),
(13, 1, 109669, 0, 0, 31, 0, 3, 58002, 0, 0, 'Shadow Breath - Target Shadow Breath'),
(13, 1, 109920, 0, 0, 31, 0, 3, 58119, 0, 0, 'Wrathion Wrath - Target Fahrad'),
(13, 1, 109951, 0, 0, 31, 0, 3, 58039, 0, 0, 'Arcane Destruction - Target Arcane Pillar'),
(13, 1, 110004, 0, 0, 31, 0, 3, 57883, 0, 0, 'Arcane Overload - Target Blackwyrm Cultist'),
(13, 1, 110004, 0, 1, 31, 0, 3, 57892, 0, 0, 'Arcane Overload - Target Blackwyrm Mage'),
(13, 1, 110004, 0, 2, 31, 0, 3, 57893, 0, 0, 'Arcane Overload - Target Blackwyrm Bruiser'),
(13, 6, 110004, 0, 0, 31, 0, 4, 0, 0, 0, 'Arcane Overload - Target players'),
(13, 1, 110097, 0, 0, 31, 0, 3, 58150, 0, 0, 'Sabotage - Target Arcane Storage Unit');

-- Gossip
DELETE FROM `npc_text` WHERE `ID` BETWEEN @NPCTEXT AND @NPCTEXT+6;
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `Probability0`, `EmoteDelay0_0`, `Emote0_0`) VALUES
(@NPCTEXT, '', 'Lost. Stolen! This is a terrible blow. Terrible!', 54237, 1, 0, 5),
(@NPCTEXT+1, '', 'We''ve had no luck tracking down the missing black dragon egg.$B$BHave you discovered anything, $n?', 54238, 1, 0, 6),
(@NPCTEXT+2, '', 'Are you familiar with the late dragon Rheastrasza? A little off, that one. She often lurked about the Badlands in the form of a mortal goblin.$B$BRheastrasza came up with a scheme to steal and purify a black dragon egg, severing its tie with the black dragonflight and the corrupted Earth Warder, Deathwing.', 54244, 1, 0, 6),
(@NPCTEXT+3, '', 'Believe it or not, her plan DID work. She acquired an egg - I''m still not certain by what means - and claimed to have severed its link to the tainted flight.$B$BThen Deathwing found out about it.$B$BHe cornered Rheastrasza in a cave in the Badlands, destroying her and all of her work. Or so he thought. Rheastrasza had sacrificed her own eggs to fool the Aspect of Death.$B$BThe single, purified black dragon egg was secreted away and hidden!', 54336, 1, 0, 274),
(@NPCTEXT+4, '', '<Corastrasza does a double-take.>$B$BYou!? YOU helped Rheastrasza? And lived to tell about it?$B$BI underestimate you, $r. No wonder Lord Afrasastrasz sent you to me.$B$BNo doubt you remember what happened next: Rheastrasza was killed by Deathwing, but thanks to her sacrifice a single purified black dragon egg was secreted away and hidden.', 54338, 1, 0, 5),
(@NPCTEXT+5, '', 'That''s why you''re here, $n. The egg was hidden here at the Vermillion Redoubt. Days ago, it disappeared.$B$BWhoever did it was able to elude our sharpest guards. One of the thieves was killed during the abduction, although now I believe he may have been a diversion - the egg is simply GONE.$B$BOn his corpse we found this note. It remains our only clue, but it is written in a dense code and it MUST be deciphered.', 54340, 1, 0, 274),
(@NPCTEXT+6, '', 'Here''s what''s left of the message we found, $n. Can you make any sense of it?', 54349, 1, 0, 0);

DELETE FROM `gossip_menu` WHERE `MenuID` IN (13160, 57030, 57031, 57032, 57033, 57034);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`, `VerifiedBuild`) VALUES
(13160, @NPCTEXT+0, 0),
(13160, @NPCTEXT+1, 0),
(57030, @NPCTEXT+2, 0),
(57031, @NPCTEXT+3, 0),
(57032, @NPCTEXT+4, 0),
(57033, @NPCTEXT+5, 0),
(57034, @NPCTEXT+6, 0);

DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (13160, 13246, 13348, 57030, 57031, 57032, 57033, 57034);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `VerifiedBuild`) VALUES
(13160, 0, 0, 'What happened here? What was stolen?', 54240, 1, 1, 57030, 0),
(13160, 1, 0, 'Lord Afrasastrasz sent me. He said you have a message to decode?', 54347, 1, 1, 57034, 0),
(57030, 0, 0, 'Did it work?', 54335, 1, 1, 57031, 0),
(57030, 1, 0, 'Of course! I helped her back when I was in the Badlands.', 54337, 1, 1, 57032, 0),
(57031, 0, 0, 'What happened to the egg?', 54339, 1, 1, 57033, 0),
(57032, 0, 0, 'What happened to the egg?', 54339, 1, 1, 57033, 0),
(57033, 0, 0, 'I''m your man! Give me the coded message.', 54346, 1, 1, 57034, 0),
(13246, 0, 0, 'I''m ready! Let''s go to Ravenholdt.', 54960, 1, 1, 0, 0),
(13348, 0, 0, 'Can you charge my Cryptomancer''s Decoder Ring?', 54203, 1, 1, 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` IN (14, 15) AND `SourceGroup` IN (13160, 13246, 13348, 57030, 57031, 57032, 57033, 57034);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(14, 13160, @NPCTEXT+0, 0, 0, 9, 0, 29802, 0, 0, 0, 'Corastrasza - Show text if quest 29802 is taken'),
(14, 13160, @NPCTEXT+1, 0, 0, 9, 0, 29802, 0, 0, 1, 'Corastrasza - Show text if quest 29802 is not taken'),
(15, 13160, 0, 0, 0, 9, 0, 29802, 0, 0, 0, 'Corastrasza - Show option if quest 29802 is taken'),
(15, 13160, 1, 0, 0, 9, 0, 29802, 0, 0, 0, 'Corastrasza - Show option if quest 29802 is taken'),
(15, 13160, 1, 0, 0, 2, 0, 74750, 1, 1, 1, 'Corastrasza - Show option if the player does not have the cipher'),
(15, 13160, 1, 0, 0, 2, 0, 74752, 1, 1, 1, 'Corastrasza - Show option if the player does not have the decoded cipher'),
(15, 57030, 1, 0, 0, 8, 0, 27769, 0, 0, 0, 'Corastrasza - Show option if quest 27769 is rewarded'),
(15, 57033, 0, 0, 0, 9, 0, 29802, 0, 0, 0, 'Corastrasza - Show option if quest 29802 is taken'),
(15, 57033, 0, 0, 0, 2, 0, 74750, 1, 1, 1, 'Corastrasza - Show option if the player does not have the cipher'),
(15, 57033, 0, 0, 0, 2, 0, 74752, 1, 1, 1, 'Corastrasza - Show option if the player does not have the decoded cipher'),
(15, 13246, 0, 0, 0, 47, 0, 29934, 8, 0, 0, 'Mostrasz - Show option if quest 29934 is in progress'),
(15, 13348, 0, 0, 0, 9, 0, 29802, 0, 0, 0, 'Ethereal Thaumaturges - Show option if quest 29802 is taken'),
(15, 13348, 0, 0, 0, 2, 0, 74256, 1, 0, 0, 'Ethereal Thaumaturges - Show option if the player has the uncharged ring');

DELETE FROM `smart_scripts` WHERE `source_type`=0 AND (`entryorguid` IN (55488, 57801) OR (`entryorguid`=57800 AND `id` IN (1, 2)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(55488, 0, 0, 0, 62, 0, 100, 0, 13160, 1, 0, 0, 11, 104569, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Corastrasza - On Gossip Option 1 Selected - Cast Give Player Singed Cipher'),
(55488, 0, 1, 0, 62, 0, 100, 0, 57033, 0, 0, 0, 11, 104569, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Corastrasza - On Gossip Option 0 Selected - Cast Give Player Singed Cipher'),
(57800, 0, 1, 2, 62, 0, 100, 0, 13348, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thaumaturge Rafir - On Gossip Option 0 Selected - Close Gossip'),
(57800, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 134, 104480, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thaumaturge Rafir - On Gossip Option 0 Selected - Invoker Cast Charge Decoder Ring'),
(57801, 0, 0, 1, 62, 0, 100, 0, 13348, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thaumaturge Altha - On Gossip Option 0 Selected - Close Gossip'),
(57801, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 134, 104480, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thaumaturge Altha - On Gossip Option 0 Selected - Invoker Cast Charge Decoder Ring');

-- Texts
DELETE FROM `creature_text` WHERE `CreatureID` IN (56333, 56375, 56455, 56456, 56515, 57755, 57761, 57762, 57767, 57770, 57777, 57802, 57805, 57806, 57810, 57883, 57892, 57893, 57910, 58038, 58072, 58118, 58119);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56333, 0, 0, 'Let''s move out, friend! There''s no time to lose.', 12, 0, 100, 0, 0, 26393, 54902, 0, 'Mostrasz'),
(56333, 1, 0, 'Corastrasza is understandably upset. Under her care was the one black dragon egg that we believe was free of the taint of Deathwing''s corruption...', 12, 0, 100, 0, 0, 26394, 54903, 0, 'Mostrasz'),
(56333, 2, 0, '...and it was stolen away from us by thieves in the night!', 12, 0, 100, 0, 0, 26395, 54904, 0, 'Mostrasz'),
(56333, 3, 0, 'You''ve found for us our only lead. The rogues from Ravenholdt are behind this.', 12, 0, 100, 0, 0, 26396, 54905, 0, 'Mostrasz'),
(56333, 4, 0, 'Ravenholdt? It just doesn''t make sense! A mongrel band of petty thieves. How did they even KNOW about the egg?', 12, 0, 100, 0, 0, 26397, 54906, 0, 'Mostrasz'),
(56333, 5, 0, 'We''ll get to the bottom of this. Someone with your skills is exactly what we need.', 12, 0, 100, 0, 0, 26398, 54907, 0, 'Mostrasz'),
(56333, 6, 0, 'What''s the expression? "To catch a thief," they say?', 12, 0, 100, 0, 0, 26399, 54908, 0, 'Mostrasz'),
(56333, 7, 0, 'Look at this devastation. These foothills have never recovered from the campaigns of the second and third wars.', 12, 0, 100, 0, 0, 26400, 54909, 0, 'Mostrasz'),
(56333, 8, 0, 'Ruins and debris litter the landscape... and I consider the thieves and assassins of Ravenholdt to be part of that debris.', 12, 0, 100, 0, 0, 26401, 54910, 0, 'Mostrasz'),
(56333, 9, 0, 'Without a state... without a cause... what drives them, do you wonder?', 12, 0, 100, 0, 0, 26402, 54911, 0, 'Mostrasz'),
(56333, 10, 0, 'And what possessed them to strike out against the red dragonflight? Madness. We must learn more!', 12, 0, 100, 0, 0, 26403, 54912, 0, 'Mostrasz'),
(56333, 11, 0, 'We''re almost to Ravenholdt Manor.', 12, 0, 100, 0, 0, 26404, 54913, 0, 'Mostrasz'),
(56333, 12, 0, 'If they have the egg, it''s too dangerous to risk an all-out assault. You''ll need to sneak in there, find out what they''re up to... And retrieve the egg at any cost.', 12, 0, 100, 0, 0, 26405, 54914, 0, 'Mostrasz'),
(56333, 13, 0, 'Quiet now! We''ll form up a plan within this cave...', 12, 0, 100, 0, 0, 26406, 54915, 0, 'Mostrasz'),
(56375, 0, 0, 'Stay on the ground, and stay hidden. I''ll port you back here if you get into any trouble!', 15, 0, 100, 0, 0, 26414, 55054, 0, 'Mostrasz'),
(56375, 1, 0, 'Don''t forget to use your stealth!', 15, 0, 100, 0, 0, 0, 55276, 0, 'Mostrasz'),
(56375, 2, 0, 'I''ve got you. That was close!', 15, 0, 100, 0, 0, 26407, 55193, 0, 'Mostrasz'),
(56375, 2, 1, 'You need to be careful - they''re on full alert!', 15, 0, 100, 0, 0, 26408, 55194, 0, 'Mostrasz'),
(56375, 2, 2, 'Well... That got ugly. You''re lucky I''m here.', 15, 0, 100, 0, 0, 26409, 55195, 0, 'Mostrasz'),
(56375, 2, 3, 'You weren''t trying to pick their pockets, were you?', 15, 0, 100, 0, 0, 26410, 55196, 0, 'Mostrasz'),
(56375, 2, 4, 'Gotcha! Let''s try that again...', 15, 0, 100, 0, 0, 26411, 55197, 0, 'Mostrasz'),
(56375, 3, 0, 'Are you crazy? They''ll see you if you go flying around in there!', 15, 0, 100, 0, 0, 26412, 55277, 0, 'Mostrasz'),
(56375, 3, 1, 'You can''t fly here. We''ll be spotted for sure!', 15, 0, 100, 0, 0, 26413, 55278, 0, 'Mostrasz'),
(56375, 4, 0, 'Careful! The front door is too heavily guarded. Hmmm - Circle around the back of the manor and maybe we can find another way in.', 15, 0, 100, 0, 0, 0, 55282, 0, 'Mostrasz'),
(56375, 5, 0, 'Where are you going? The manor is in the other direction!', 15, 0, 100, 0, 0, 0, 55283, 0, 'Mostrasz'),
(56375, 6, 0, 'Hmmmm... it doesn''t look like there''s anything over here. Try circling around to the back of the manor.', 15, 0, 100, 0, 0, 0, 55284, 0, 'Mostrasz'),
(56375, 7, 0, 'Ah-hah! There are no guards back here. Maybe you can find a way up onto the roof?', 15, 0, 100, 0, 0, 0, 55285, 0, 'Mostrasz'),
(56375, 8, 0, 'Nice work! Is there a window open up there? Look around!', 15, 0, 100, 0, 0, 0, 55286, 0, 'Mostrasz'),
(56375, 9, 0, 'You did it! You''re in! Now... where would they be keeping the egg? Someplace dark, I would imagine. Be careful!', 15, 0, 100, 0, 0, 0, 55287, 0, 'Mostrasz'),
(56455, 0, 0, 'Thief. Thief!', 12, 0, 100, 0, 0, 0, 55199, 0, 'Ravenholdt Sentry'),
(56455, 0, 1, 'Over here - get $ghim:her;!', 12, 0, 100, 0, 0, 0, 55200, 0, 'Ravenholdt Sentry'),
(56455, 0, 2, 'Intruder!', 12, 0, 100, 0, 0, 0, 55201, 0, 'Ravenholdt Sentry'),
(56455, 0, 3, 'I see you, fool!', 12, 0, 100, 0, 0, 0, 55202, 0, 'Ravenholdt Sentry'),
(56455, 0, 4, 'You cannot...escape!', 12, 0, 100, 0, 0, 0, 55203, 0, 'Ravenholdt Sentry'),
(56455, 0, 5, 'Someone''s here!', 12, 0, 100, 0, 0, 0, 55272, 0, 'Ravenholdt Sentry'),
(56455, 0, 6, 'Ah - hah! Busted!', 12, 0, 100, 0, 0, 0, 55273, 0, 'Ravenholdt Sentry'),
(56455, 0, 7, 'There''s a thief over here!', 12, 0, 100, 0, 0, 0, 55274, 0, 'Ravenholdt Sentry'),
(56455, 0, 8, 'I got one!', 12, 0, 100, 0, 0, 0, 55275, 0, 'Ravenholdt Sentry'),
(56456, 0, 0, 'Thief. Thief!', 12, 0, 100, 0, 0, 0, 55199, 0, 'Ravenholdt Lookout'),
(56456, 0, 1, 'Over here - get $ghim:her;!', 12, 0, 100, 0, 0, 0, 55200, 0, 'Ravenholdt Lookout'),
(56456, 0, 2, 'Intruder!', 12, 0, 100, 0, 0, 0, 55201, 0, 'Ravenholdt Lookout'),
(56456, 0, 3, 'I see you, fool!', 12, 0, 100, 0, 0, 0, 55202, 0, 'Ravenholdt Lookout'),
(56456, 0, 4, 'You cannot...escape!', 12, 0, 100, 0, 0, 0, 55203, 0, 'Ravenholdt Lookout'),
(56456, 0, 5, 'Someone''s here!', 12, 0, 100, 0, 0, 0, 55272, 0, 'Ravenholdt Lookout'),
(56456, 0, 6, 'Ah - hah! Busted!', 12, 0, 100, 0, 0, 0, 55273, 0, 'Ravenholdt Lookout'),
(56456, 0, 7, 'There''s a thief over here!', 12, 0, 100, 0, 0, 0, 55274, 0, 'Ravenholdt Lookout'),
(56456, 0, 8, 'I got one!', 12, 0, 100, 0, 0, 0, 55275, 0, 'Ravenholdt Lookout'),
(56515, 0, 0, 'Thief. Thief!', 12, 0, 100, 0, 0, 0, 55199, 0, 'Ravenholdt Stalker'),
(56515, 0, 1, 'Over here - get $ghim:her;!', 12, 0, 100, 0, 0, 0, 55200, 0, 'Ravenholdt Stalker'),
(56515, 0, 2, 'Intruder!', 12, 0, 100, 0, 0, 0, 55201, 0, 'Ravenholdt Stalker'),
(56515, 0, 3, 'I see you, fool!', 12, 0, 100, 0, 0, 0, 55202, 0, 'Ravenholdt Stalker'),
(56515, 0, 4, 'You cannot...escape!', 12, 0, 100, 0, 0, 0, 55203, 0, 'Ravenholdt Stalker'),
(56515, 0, 5, 'Someone''s here!', 12, 0, 100, 0, 0, 0, 55272, 0, 'Ravenholdt Stalker'),
(56515, 0, 6, 'Ah - hah! Busted!', 12, 0, 100, 0, 0, 0, 55273, 0, 'Ravenholdt Stalker'),
(56515, 0, 7, 'There''s a thief over here!', 12, 0, 100, 0, 0, 0, 55274, 0, 'Ravenholdt Stalker'),
(56515, 0, 8, 'I got one!', 12, 0, 100, 0, 0, 0, 55275, 0, 'Ravenholdt Stalker'),
(57755, 0, 0, 'Thief. Thief!', 12, 0, 100, 0, 0, 0, 55199, 0, 'Fahrad'),
(57755, 0, 1, 'Over here - get $ghim:her;!', 12, 0, 100, 0, 0, 0, 55200, 0, 'Fahrad'),
(57755, 0, 2, 'Intruder!', 12, 0, 100, 0, 0, 0, 55201, 0, 'Fahrad'),
(57755, 0, 3, 'I see you, fool!', 12, 0, 100, 0, 0, 0, 55202, 0, 'Fahrad'),
(57755, 0, 4, 'You cannot...escape!', 12, 0, 100, 0, 0, 0, 55203, 0, 'Fahrad'),
(57755, 0, 5, 'Someone''s here!', 12, 0, 100, 0, 0, 0, 55272, 0, 'Fahrad'),
(57755, 0, 6, 'Ah - hah! Busted!', 12, 0, 100, 0, 0, 0, 55273, 0, 'Fahrad'),
(57755, 0, 7, 'There''s a thief over here!', 12, 0, 100, 0, 0, 0, 55274, 0, 'Fahrad'),
(57755, 0, 8, 'I got one!', 12, 0, 100, 0, 0, 0, 55275, 0, 'Fahrad'),
(57761, 0, 0, 'Your highness, we caught this beast snooping around the caves just outside the compound.', 12, 0, 100, 0, 0, 26375, 56848, 5, 'Fahrad'),
(57761, 1, 0, 'Shall we execute him, my prince?', 12, 0, 100, 0, 0, 26376, 56849, 5, 'Fahrad'),
(57761, 2, 0, 'Yes sir?', 12, 0, 100, 0, 0, 26377, 56850, 5, 'Fahrad'),
(57761, 3, 0, 'Your first target is here, in the ruins of Gilneas. I''ve lost some of my best men already: let''s see if you can fare any better.', 12, 0, 100, 0, 0, 26378, 56479, 0, 'Fahrad'),
(57761, 4, 0, 'If he succeeds in looting the whole of Gilneas, there''s no telling where he''ll hide next. Now is the time to strike.', 12, 0, 100, 0, 0, 26380, 56480, 0, 'Fahrad'),
(57761, 5, 0, 'We''ve just located her here, in the caverns beneath Karazhan. Fearful for her life, she is researching arcane secrets buried beneath the foundation.', 12, 0, 100, 0, 0, 26379, 56566, 0, 'Fahrad'),
(57761, 6, 0, 'She''s surrounded herself with a small army of deranged dragon cultists. They may not by right in the head, but they''re well-armed. And dangerous.', 12, 0, 100, 0, 0, 26381, 56567, 0, 'Fahrad'),
(57761, 7, 0, 'Hmph! A lucky blow against an unprepared opponent.', 12, 0, 100, 0, 0, 26371, 56556, 0, 'Fahrad'),
(57761, 8, 0, 'She allowed herself to be defeated. The others will not be so weak.', 12, 0, 100, 0, 0, 26372, 56730, 0, 'Fahrad'),
(57761, 9, 0, 'Don''t trust this one, your highness - no one is that good.', 12, 0, 100, 0, 0, 26374, 56736, 0, 'Fahrad'),
(57762, 0, 0, 'I''m not afraid of you! Wait - who - who are you?', 12, 0, 100, 0, 0, 26390, 55288, 5, 'Mostrasz'),
(57762, 1, 0, 'But... But Deathwing''s minions may have you killed...', 12, 0, 100, 0, 0, 26391, 55289, 5, 'Mostrasz'),
(57767, 0, 0, 'That''s right, mortal. The prize you seek no longer sleeps within a shell. Here I am: in the flesh.', 12, 0, 100, 0, 0, 26435, 56836, 5, 'Wrathion'),
(57767, 1, 0, 'I''m not some trophy for a red dragon''s mantle-piece, and I''m never going back.', 12, 0, 100, 0, 0, 26436, 56837, 5, 'Wrathion'),
(57767, 2, 0, 'Don''t look so surprised! We dragons are conscious, even within our shells. As I grew, I could hear the plotting and scheming. I was to be born a prisoner.', 12, 0, 100, 0, 0, 26437, 56838, 5, 'Wrathion'),
(57767, 3, 0, 'But I''m one-of-a-kind! A black dragon raised free from the taint of my father''s corruption. And that''s how I intend to stay: free.', 12, 0, 100, 0, 0, 26438, 56839, 5, 'Wrathion'),
(57767, 4, 0, 'Somehow, you managed to elude all of my guards. You slipped in here like a ghost. That makes you... valuable to me. Let''s talk.', 12, 0, 100, 0, 0, 26439, 56840, 5, 'Wrathion'),
(57767, 5, 0, 'You don''t recognize your former prisoner?', 12, 0, 100, 0, 0, 26440, 56841, 5, 'Wrathion'),
(57767, 6, 0, 'No. I want him to deliver a message to the red dragonflight.', 12, 0, 100, 0, 0, 26441, 56842, 5, 'Wrathion'),
(57767, 7, 0, 'Tell them that I am free of my father''s madness, and I will be free of them as well. I am to be left alone: this will be my first and only warning.', 12, 0, 100, 0, 0, 26548, 56843, 5, 'Wrathion'),
(57767, 8, 0, 'Deathwing''s minions should be afraid of ME. Get him out of here.', 12, 0, 100, 0, 0, 26442, 56844, 5, 'Wrathion'),
(57767, 9, 0, 'And Fahrad?', 12, 0, 100, 0, 0, 26443, 56845, 5, 'Wrathion'),
(57767, 10, 0, 'Break his legs.', 12, 0, 100, 0, 0, 26444, 56846, 5, 'Wrathion'),
(57767, 11, 0, 'Now then, my new friend. We have much to talk about.', 12, 0, 100, 0, 0, 26445, 56847, 5, 'Wrathion'),
(57770, 0, 0, 'Watch out! That''s how our other 12 assassins got killed.', 15, 0, 100, 0, 0, 0, 56490, 0, 'Zazzo Twinklefingers'),
(57770, 0, 1, 'You see? They''re wild animals in there!', 15, 0, 100, 0, 0, 0, 56491, 0, 'Zazzo Twinklefingers'),
(57770, 0, 2, 'Zazzo to the rescue! Keep trying...', 15, 0, 100, 0, 0, 0, 56492, 0, 'Zazzo Twinklefingers'),
(57770, 0, 3, 'It''s okay, $n. I''ve got you... this time.', 15, 0, 100, 0, 0, 0, 56493, 0, 'Zazzo Twinklefingers'),
(57770, 0, 4, 'Watch where you''re going! They''re everywhere in that city...', 15, 0, 100, 0, 0, 0, 56494, 0, 'Zazzo Twinklefingers'),
(57770, 0, 5, 'You call that sneaking?', 15, 0, 100, 0, 0, 0, 56495, 0, 'Zazzo Twinklefingers'),
(57770, 1, 0, 'One cannot simply FLY into Gilneas City!', 15, 0, 100, 0, 0, 0, 56496, 0, 'Zazzo Twinklefingers'),
(57770, 1, 1, 'Whoa whoa whoa - they''ve got snipers on all the rooftops. You''ll have to go in by foot!', 15, 0, 100, 0, 0, 0, 56497, 0, 'Zazzo Twinklefingers'),
(57770, 1, 2, 'You can''t just fly in there - you''ll be spotted for sure. Don''t you think we''ve already tried that?', 15, 0, 100, 0, 0, 0, 56498, 0, 'Zazzo Twinklefingers'),
(57770, 1, 3, 'You can''t fly and be stealthy at the same time.... I tried.', 15, 0, 100, 0, 0, 0, 56593, 0, 'Zazzo Twinklefingers'),
(57770, 2, 0, 'You made it! Creed''s dark magic is disrupting my vision - you''re on your own from here. Good luck!', 15, 0, 100, 0, 0, 0, 56529, 0, 'Zazzo Twinklefingers'),
(57770, 3, 0, 'You did it!! You''re my hero, $n! Prince Wrathion will be delighted.', 15, 0, 100, 0, 0, 0, 56537, 0, 'Zazzo Twinklefingers'),
(57770, 4, 0, 'Zazzo to the rescue! Keep trying...', 15, 0, 100, 0, 0, 0, 56492, 0, 'Zazzo Twinklefingers'),
(57770, 4, 1, 'It''s okay, $n. I''ve got you... this time.', 15, 0, 100, 0, 0, 0, 56493, 0, 'Zazzo Twinklefingers'),
(57770, 4, 2, 'You call that sneaking?', 15, 0, 100, 0, 0, 0, 56495, 0, 'Zazzo Twinklefingers'),
(57770, 4, 3, 'Say what you want. I''m not moving an inch.', 15, 0, 100, 0, 0, 0, 56588, 0, 'Zazzo Twinklefingers'),
(57770, 4, 4, 'I know, right?', 15, 0, 100, 0, 0, 0, 56589, 0, 'Zazzo Twinklefingers'),
(57770, 4, 5, 'You''re going to have to pull out every trick you know in order to get in there.', 15, 0, 100, 0, 0, 0, 56590, 0, 'Zazzo Twinklefingers'),
(57770, 4, 6, 'Maybe it''s your gear?', 15, 0, 100, 0, 0, 0, 56591, 0, 'Zazzo Twinklefingers'),
(57770, 4, 7, 'Wrathion believes in you. I know you can do this!', 15, 0, 100, 0, 0, 0, 56592, 0, 'Zazzo Twinklefingers'),
(57770, 5, 0, 'You can''t fly and be stealthy at the same time.... I tried.', 15, 0, 100, 0, 0, 0, 56593, 0, 'Zazzo Twinklefingers'),
(57770, 6, 0, 'You''re in! Nalice has wards that negate my magic, so I won''t be able to help you from here on out. Go get her!', 15, 0, 100, 0, 0, 0, 56595, 0, 'Zazzo Twinklefingers'),
(57770, 7, 0, 'Success! Another corrupt dragon obliterated! Soon, none will stand but Deathwing himself...', 15, 0, 100, 0, 0, 0, 56594, 0, 'Zazzo Twinklefingers'),
(57777, 0, 0, 'As you know, Black Dragons frequently disguise themselves as humanoids in order to tamper with mortal affairs.', 12, 0, 100, 0, 0, 26446, 56447, 0, 'Wrathion'),
(57777, 1, 0, 'While the house of my mad father collapses around him, the few remaining Black Dragons have gone into hiding.', 12, 0, 100, 0, 0, 26447, 56448, 0, 'Wrathion'),
(57777, 2, 0, 'But I can still sense them. My cowardly brothers and sisters will cause untold suffering if we allow them to stay in the shadows.', 12, 0, 100, 0, 0, 26448, 56449, 0, 'Wrathion'),
(57777, 3, 0, 'Moreover, they are a threat to me.', 12, 0, 100, 0, 0, 26449, 56450, 0, 'Wrathion'),
(57777, 4, 0, 'That''s where you come in. Help us to slay them all, and I will reward you handsomely.', 12, 0, 100, 0, 0, 26450, 56451, 0, 'Wrathion'),
(57777, 5, 0, 'The dragon you''re looking for goes by the name "Creed."', 12, 0, 100, 0, 0, 26451, 56481, 0, 'Wrathion'),
(57777, 6, 0, 'He''s deluded a group of diseased humans into thinking they can take their land back. He''s poisoned their blood with his own draconic essence.', 12, 0, 100, 0, 0, 26452, 56482, 0, 'Wrathion'),
(57777, 7, 0, 'If you live through this... I assure you it will be worth it.', 12, 0, 100, 0, 0, 26453, 56835, 0, 'Wrathion'),
(57777, 8, 0, 'Excellent work, friend. You''ve proven that a single skilled assassin can strike a decisive blow where a whole army may fail.', 12, 0, 100, 0, 0, 26424, 56554, 0, 'Wrathion'),
(57777, 9, 0, 'If you wish to continue our work, we will need some additional supplies...', 12, 0, 100, 0, 0, 26425, 56555, 0, 'Wrathion'),
(57777, 10, 0, 'The gems you collected will be able to augment the power of the weapons I gave you, but I require another ingredient.  It will come from your next target.', 12, 0, 100, 0, 0, 26454, 56568, 0, 'Wrathion'),
(57777, 11, 0, 'Her name is "Nalice." And until recently she stood at Wyrmrest Temple as the representative of the black dragonflight. Now? She''s on the run.', 12, 0, 100, 0, 0, 26455, 56569, 0, 'Wrathion'),
(57777, 12, 0, 'I hope to see you back from this mission alive. But if I do not, I want to say I''ve enjoyed seeing you work. You''re a credit to your race. Good luck.', 12, 0, 100, 0, 0, 26456, 56570, 0, 'Wrathion'),
(57777, 13, 0, 'Incredible! Few assassins would be clever enough to infiltrate Nalice''s wards and use her own magic against her.', 12, 0, 100, 0, 0, 26426, 56728, 0, 'Wrathion'),
(57777, 14, 0, 'Perhaps. For that reason, we will need to gather more supplies...', 12, 0, 100, 0, 0, 26427, 56729, 0, 'Wrathion'),
(57777, 15, 0, 'Succeed here, and our work is nearly done. Good luck, hero!', 12, 0, 100, 0, 0, 26458, 56734, 0, 'Wrathion'),
(57777, 16, 0, 'There''s no need to worry, Fahrad. This next mission is ... quite likely ... suicide.', 12, 0, 100, 0, 0, 26430, 56735, 0, 'Wrathion'),
(57777, 17, 0, 'Don''t underestimate my father. Even if you were to crush his body, the core of his madness and rage will still struggle to destroy you.', 12, 0, 100, 0, 0, 26431, 57102, 0, 'Wrathion'),
(57777, 18, 0, 'He will not be defeated until he is utterly annhilated.', 12, 0, 100, 0, 0, 26432, 57103, 0, 'Wrathion'),
(57777, 19, 0, 'I wish I could help but... my father is the one dragon I fear.', 12, 0, 100, 0, 0, 26433, 57104, 0, 'Wrathion'),
(57777, 20, 0, 'Best of luck, rogue. Whatever the outcome, you are truly a champion.', 12, 0, 100, 0, 0, 26434, 57105, 0, 'Wrathion'),
(57802, 0, 0, 'Assassin, eh? Who sent you? Speak, or I will carve the answer from your skull!', 12, 0, 100, 0, 0, 0, 56520, 0, 'Lord Hiram Creed'),
(57802, 1, 0, 'I tire of this disguise. Now we finish this!', 12, 0, 100, 0, 0, 0, 56534, 0, 'Lord Hiram Creed'),
(57802, 2, 0, 'Who... ordered... this?', 12, 0, 100, 0, 0, 0, 56536, 0, 'Lord Hiram Creed'),
(57805, 0, 0, 'Over here - an assassin!', 12, 0, 100, 0, 0, 0, 56499, 0, 'Blackhowl Footsoldier'),
(57805, 0, 1, 'Intruder!', 12, 0, 100, 0, 0, 0, 56500, 0, 'Blackhowl Footsoldier'),
(57805, 0, 2, 'Get $ghim:her;!', 12, 0, 100, 0, 0, 0, 56501, 0, 'Blackhowl Footsoldier'),
(57805, 0, 3, 'What have we here?', 12, 0, 100, 0, 0, 0, 56502, 0, 'Blackhowl Footsoldier'),
(57805, 0, 4, 'Destroy $ghim:her;!', 12, 0, 100, 0, 0, 0, 56503, 0, 'Blackhowl Footsoldier'),
(57805, 0, 5, 'I can smell you, thief!', 12, 0, 100, 0, 0, 0, 56504, 0, 'Blackhowl Footsoldier'),
(57805, 0, 6, 'Die, assassin!', 12, 0, 100, 0, 0, 0, 56505, 0, 'Blackhowl Footsoldier'),
(57806, 0, 0, 'Over here - an assassin!', 12, 0, 100, 0, 0, 0, 56499, 0, 'Blackhowl Packmaster'),
(57806, 0, 1, 'Intruder!', 12, 0, 100, 0, 0, 0, 56500, 0, 'Blackhowl Packmaster'),
(57806, 0, 2, 'Get $ghim:her;!', 12, 0, 100, 0, 0, 0, 56501, 0, 'Blackhowl Packmaster'),
(57806, 0, 3, 'What have we here?', 12, 0, 100, 0, 0, 0, 56502, 0, 'Blackhowl Packmaster'),
(57806, 0, 4, 'Destroy $ghim:her;!', 12, 0, 100, 0, 0, 0, 56503, 0, 'Blackhowl Packmaster'),
(57806, 0, 5, 'I can smell you, thief!', 12, 0, 100, 0, 0, 0, 56504, 0, 'Blackhowl Packmaster'),
(57806, 0, 6, 'Die, assassin!', 12, 0, 100, 0, 0, 0, 56505, 0, 'Blackhowl Packmaster'),
(57810, 0, 0, 'Over here - an assassin!', 12, 0, 100, 0, 0, 0, 56499, 0, 'Blackhowl Sniper'),
(57810, 0, 1, 'Intruder!', 12, 0, 100, 0, 0, 0, 56500, 0, 'Blackhowl Sniper'),
(57810, 0, 2, 'Get $ghim:her;!', 12, 0, 100, 0, 0, 0, 56501, 0, 'Blackhowl Sniper'),
(57810, 0, 3, 'What have we here?', 12, 0, 100, 0, 0, 0, 56502, 0, 'Blackhowl Sniper'),
(57810, 0, 4, 'Destroy $ghim:her;!', 12, 0, 100, 0, 0, 0, 56503, 0, 'Blackhowl Sniper'),
(57810, 0, 5, 'I can smell you, thief!', 12, 0, 100, 0, 0, 0, 56504, 0, 'Blackhowl Sniper'),
(57810, 0, 6, 'Die, assassin!', 12, 0, 100, 0, 0, 0, 56505, 0, 'Blackhowl Sniper'),
(57883, 0, 0, 'Fool!', 12, 0, 100, 0, 0, 0, 56583, 0, 'Blackwyrm Cultist'),
(57883, 0, 1, 'Terminate $ghim:her;.', 12, 0, 100, 0, 0, 0, 56584, 0, 'Blackwyrm Cultist'),
(57892, 0, 0, 'Fool!', 12, 0, 100, 0, 0, 0, 56583, 0, 'Blackwyrm Mage'),
(57892, 0, 1, 'Terminate $ghim:her;.', 12, 0, 100, 0, 0, 0, 56584, 0, 'Blackwyrm Mage'),
(57893, 0, 0, 'Fool!', 12, 0, 100, 0, 0, 0, 56583, 0, 'Blackwyrm Bruiser'),
(57893, 0, 1, 'Terminate $ghim:her;.', 12, 0, 100, 0, 0, 0, 56584, 0, 'Blackwyrm Bruiser'),
(57910, 0, 0, 'An assassin! Did the little whelpling send you after me? Come, rogue. Let''s dance.', 12, 0, 100, 0, 0, 0, 56895, 0, 'Nalice'),
(57910, 1, 0, 'I''ve got some secrets of my own, rogue.', 12, 0, 100, 0, 0, 0, 56896, 0, 'Nalice'),
(57910, 2, 0, 'I... I need more time!', 12, 0, 100, 0, 0, 0, 56897, 0, 'Nalice'),
(57910, 3, 0, 'This isn''t how it ends. Not for me. I''m a survivor.', 12, 0, 100, 0, 0, 0, 56898, 0, 'Nalice'),
(57910, 4, 0, '|TInterface\\Icons\\inv_weapon_shortblade_45.blp:20|t%s begins to cast |cFF9900CC|Hspell:109887|h[Arcane Infused Weapon]|h|r! Avoid her attacks!', 41, 0, 100, 0, 0, 0, 56878, 0, 'Nalice'),
(57910, 5, 0, '|TInterface\\Icons\\ability_warrior_riposte:20|t%s begins to cast |cFF9900CC|Hspell:109893|h[Arcane Infused Armor]|h|r! Expose her armor!', 41, 0, 100, 0, 0, 0, 56879, 0, 'Nalice'),
(57910, 6, 0, '|TInterface\\Icons\\spell_arcane_arcaneresilience.blp:20|t%s begins to cast |cFFFF0000|Hspell:109807|h[Arcane Destruction]|h|r! Activate the pillars to stop her!', 41, 0, 100, 0, 0, 0, 56880, 0, 'Nalice'),
(58038, 0, 0, 'Your eyes do not deceive you. The treacherous red dragonflight sought to kill me off. I hope now you see the truth about them.', 12, 0, 100, 0, 0, 26459, 56829, 0, 'Wrathion'),
(58072, 0, 0, 'Thief. Thief!', 12, 0, 100, 0, 0, 0, 55199, 0, 'Winstone Wolfe'),
(58072, 0, 1, 'Over here - get $ghim:her;!', 12, 0, 100, 0, 0, 0, 55200, 0, 'Winstone Wolfe'),
(58072, 0, 2, 'Intruder!', 12, 0, 100, 0, 0, 0, 55201, 0, 'Winstone Wolfe'),
(58072, 0, 3, 'I see you, fool!', 12, 0, 100, 0, 0, 0, 55202, 0, 'Winstone Wolfe'),
(58072, 0, 4, 'You cannot...escape!', 12, 0, 100, 0, 0, 0, 55203, 0, 'Winstone Wolfe'),
(58072, 0, 5, 'Someone''s here!', 12, 0, 100, 0, 0, 0, 55272, 0, 'Winstone Wolfe'),
(58072, 0, 6, 'Ah - hah! Busted!', 12, 0, 100, 0, 0, 0, 55273, 0, 'Winstone Wolfe'),
(58072, 0, 7, 'There''s a thief over here!', 12, 0, 100, 0, 0, 0, 55274, 0, 'Winstone Wolfe'),
(58072, 0, 8, 'I got one!', 12, 0, 100, 0, 0, 0, 55275, 0, 'Winstone Wolfe'),
(58118, 0, 0, 'I can feel it... As if a dark shadow has been lifted from the land. Dead! My father is dead!', 12, 0, 100, 0, 0, 26460, 56854, 5, 'Wrathion'),
(58118, 1, 0, 'Champion, you have your reward. But there is one final dragon we need to slay.', 12, 0, 100, 0, 0, 26461, 56855, 5, 'Wrathion'),
(58118, 2, 0, 'Fahrad! I was just talking about you. The final Black Dragon. The one who''s been more hidden than any of them.', 12, 0, 100, 0, 0, 26462, 56856, 5, 'Wrathion'),
(58118, 3, 0, 'Yes. You rescued me while I was still within my egg, and I owe you my life.', 12, 0, 100, 0, 0, 26463, 56858, 5, 'Wrathion'),
(58118, 4, 0, 'But you are a Black Dragon. And you share the corruption of all my brothers and sisters.', 12, 0, 100, 0, 0, 26464, 56859, 5, 'Wrathion'),
(58118, 5, 0, 'Do you deny it? The dark visions? The voices in your head?', 12, 0, 100, 0, 0, 26465, 56860, 5, 'Wrathion'),
(58118, 6, 0, 'And what are they telling you now, Fahrad? What do your dark masters whisper?', 12, 0, 100, 0, 0, 26466, 56861, 5, 'Wrathion'),
(58118, 7, 0, 'I will NEVER be controlled! The Red Dragonflight has no idea what they unleashed when they experimented on my egg.', 12, 0, 100, 0, 0, 26467, 56862, 5, 'Wrathion'),
(58118, 8, 0, 'Hero... strike now! Use your newfound power to FINISH HIM.', 12, 0, 100, 0, 0, 26468, 56863, 5, 'Wrathion'),
(58118, 9, 0, 'It is done, friend. To my knowledge, I am the only black dragon who remains.', 12, 0, 100, 0, 0, 26469, 56864, 5, 'Wrathion'),
(58118, 10, 0, 'A new age for mortals has dawned, and heroes like you are among the vanguard.', 12, 0, 100, 0, 0, 26470, 56865, 5, 'Wrathion'),
(58118, 11, 0, 'I must go now - disappear.', 12, 0, 100, 0, 0, 26471, 56866, 5, 'Wrathion'),
(58118, 12, 0, 'Perhaps we will meet again. I hope we find ourselves on the same side...', 12, 0, 100, 0, 0, 26472, 56867, 5, 'Wrathion'),
(58119, 0, 0, 'My Prince, we should leave this place, in case they come back to finish the job.', 12, 0, 100, 0, 0, 26383, 56871, 5, 'Fahrad'),
(58119, 1, 0, 'Your highness. I have never tried to conceal what I am from you.', 12, 0, 100, 0, 0, 26384, 56872, 5, 'Fahrad'),
(58119, 2, 0, 'That''s - not true!', 12, 0, 100, 0, 0, 26385, 56873, 5, 'Fahrad'),
(58119, 3, 0, 'No, No! I''m in control of the voices. They''re here to help me.', 12, 0, 100, 0, 0, 26386, 56874, 5, 'Fahrad'),
(58119, 4, 0, 'Kill... they want me to kill you now... oh, why did you have to go and anger them?', 12, 0, 100, 0, 0, 26387, 56875, 5, 'Fahrad'),
(58119, 5, 0, 'You have proven too difficult to control!', 12, 0, 100, 0, 0, 26388, 56876, 5, 'Fahrad'),
(58119, 6, 0, 'Nooooo!', 12, 0, 100, 0, 0, 0, 56868, 5, 'Fahrad');

-- Auras
DELETE FROM `creature_template_addon` WHERE `entry` IN (56314, 56375, 56455, 56456, 56657, 57755, 57770, 57777, 57805, 57806, 57810, 57861, 57883, 57892, 57893, 58038, 58042, 58072);
INSERT INTO `creature_template_addon` (`entry`, `SheathState`, `auras`) VALUES
(56314, 1, '85096'),
(56375, 1, '49414'),
(56455, 1, '106198'),
(56456, 1, '106198'),
(56657, 1, '106567'),
(57755, 1, '106198'),
(57770, 1, '49414'),
(57777, 1, '82343'),
(57805, 1, '109155'),
(57806, 1, '109155'),
(57810, 1, '109155'),
(57861, 1, '109155'),
(57883, 1, '109366'),
(57892, 1, '109366'),
(57893, 1, '109366'),
(58038, 1, '80797'),
(58042, 1, '81555'),
(58072, 1, '106198');

-- Spawns
DELETE FROM `creature` WHERE `guid` BETWEEN @CGUID+0 AND @CGUID+91;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `PhaseId`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `MovementType`) VALUES
(@CGUID+0, 56375, 0, 267, 3486, 1, 1, 0, 0, 18, -1448, 176, 5.2, 120, 0),
(@CGUID+1, 57777, 0, 267, 3486, 1, 0, 169, 0, 4, -1623, 196.8, 0.35, 120, 0),
(@CGUID+2, 57761, 0, 267, 3486, 1, 0, 169, 1, 8.2, -1619.5, 196.8, 0.35, 120, 0),
(@CGUID+3, 56657, 0, 267, 3486, 1, 0, 535, 0, 12.2, -1645, 194.7, 1.5708, 120, 0),
(@CGUID+4, 56455, 0, 267, 3486, 1, 0, 535, 1, 22.1, -1613.4, 195.5, 0.59, 120, 0),
(@CGUID+5, 56455, 0, 267, 3486, 1, 0, 535, 1, 14.3, -1604.9, 195.5, 0.89, 120, 0),
(@CGUID+6, 56455, 0, 267, 3486, 1, 0, 535, 1, -31.7, -1577.2, 194.5, 0.07, 120, 0),
(@CGUID+7, 56455, 0, 267, 3486, 1, 0, 535, 1, -29.1, -1577.4, 194.5, 3.23, 120, 0),
(@CGUID+8, 56455, 0, 267, 3486, 1, 0, 535, 1, 28.9, -1586.3, 194.1, 1.62, 120, 0),
(@CGUID+9, 56455, 0, 267, 3486, 1, 0, 535, 1, 19.2, -1585.1, 194.6, 1.45, 120, 0),
(@CGUID+10, 56455, 0, 267, 3486, 1, 0, 535, 1, 47.4, -1508.6, 173.5, 5.32, 120, 0),
(@CGUID+11, 56455, 0, 267, 3486, 1, 0, 535, 1, 60, -1500.4, 173.7, 5.1, 120, 0),
(@CGUID+12, 56456, 0, 267, 3486, 1, 0, 535, 1, 12, -1568, 190.9, 5.39, 120, 0),
(@CGUID+13, 56456, 0, 267, 3486, 1, 0, 535, 1, 61.7, -1516.7, 173.9, 4.9, 120, 0),
(@CGUID+14, 56456, 0, 267, 3486, 1, 0, 535, 1, 66.6, -1534.3, 175.1, 0.04, 120, 0),
(@CGUID+15, 56456, 0, 267, 3486, 1, 0, 535, 1, 126, -1523.1, 167.4, 0.0, 120, 0),
(@CGUID+16, 58072, 0, 267, 3486, 1, 0, 535, 0, 23.9, -1586, 194.6, 1.57, 120, 0),
(@CGUID+17, 57755, 0, 267, 3486, 1, 0, 535, 1, 0.7, -1581.2, 203.9, 1.57, 120, 0),
(@CGUID+18, 57770, 0, 4706, 5435, 1, 1, 0, 1, -1388, 1235, 35.7, 2.0, 120, 0),
(@CGUID+19, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1446, 1321, 37.1, 3.14, 120, 0),
(@CGUID+20, 57806, 0, 4706, 5435, 1, 0, 635, 0, -1443.5, 1370, 35.6, 1.6, 120, 0),
(@CGUID+21, 57861, 0, 4706, 5435, 1, 0, 635, 0, -1447, 1374, 35.6, 1.6, 120, 0),
(@CGUID+22, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1469, 1386, 36, 4.7, 120, 0),
(@CGUID+23, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1476, 1349, 35.6, 4.7, 120, 0),
(@CGUID+24, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1500, 1400, 35.6, 0.4, 120, 0),
(@CGUID+25, 57806, 0, 4706, 5435, 1, 0, 635, 0, -1507.2, 1396.6, 35.6, 3.0, 120, 0),
(@CGUID+26, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1518.1, 1391.5, 35.6, 2.0, 120, 0),
(@CGUID+27, 57806, 0, 4706, 5435, 1, 0, 635, 0, -1503.5, 1388.5, 35.6, 4.7, 120, 2),
(@CGUID+28, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1532.6, 1384.8, 36, 1.9, 120, 0),
(@CGUID+29, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1543.5, 1345, 35.6, 4.6, 120, 0),
(@CGUID+30, 57806, 0, 4706, 5435, 1, 0, 635, 0, -1549.3, 1376.2, 35.6, 1.57, 120, 0),
(@CGUID+31, 57861, 0, 4706, 5435, 1, 0, 635, 0, -1546.5, 1379, 36, 1.57, 120, 0),
(@CGUID+32, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1590.9, 1327.9, 35.9, 2.4, 120, 0),
(@CGUID+33, 57861, 0, 4706, 5435, 1, 0, 635, 0, -1627.8, 1319.2, 22.1, 3.6, 120, 0),
(@CGUID+34, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1633, 1352, 20.1, 1.7, 120, 0),
(@CGUID+35, 57806, 0, 4706, 5435, 1, 0, 635, 0, -1671.9, 1335.3, 15.1, 4.71, 120, 0),
(@CGUID+36, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1668, 1336.3, 15.1, 4.71, 120, 0),
(@CGUID+37, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1740, 1340.2, 19.9, 0, 120, 2),
(@CGUID+38, 57805, 0, 4706, 5435, 1, 0, 635, 1, -1750, 1360, 20, 0.3, 120, 0),
(@CGUID+39, 57806, 0, 4706, 5435, 1, 0, 635, 0, -1735, 1395, 20.6, 3.0, 120, 0),
(@CGUID+40, 57810, 0, 4706, 5435, 1, 0, 635, 1, -1680, 1442, 52.4, 4.2, 120, 0),
(@CGUID+41, 57810, 0, 4706, 5435, 1, 0, 635, 1, -1670, 1435, 52.4, 4.2, 120, 0),
(@CGUID+42, 57810, 0, 4706, 5435, 1, 0, 635, 1, -1736, 1437, 52.4, 5.2, 120, 0),
(@CGUID+43, 57802, 0, 4706, 5435, 1, 0, 635, 1, -1703, 1418, 21.8, 4.9, 60, 0),
(@CGUID+44, 57770, 0, 41, 2562, 1, 1, 0, 1, -11162, -2145, 64.8, 1.9, 120, 0),
(@CGUID+45, 57893, 0, 41, 2837, 1, 0, 640, 1, -11182, -2106, 31.2, 4.71, 120, 0),
(@CGUID+46, 57883, 0, 41, 2837, 1, 0, 640, 0, -11194, -2104, 31.2, 4.71, 120, 0),
(@CGUID+47, 58150, 0, 41, 2837, 1, 0, 640, 0, -11188, -2099, 31.2, 0, 120, 0),
(@CGUID+48, 57883, 0, 41, 2837, 1, 0, 640, 0, -11185, -2129, 27, 4.71, 120, 0),
(@CGUID+49, 57892, 0, 41, 2837, 1, 0, 640, 1, -11198, -2127, 27, 4.71, 120, 0),
(@CGUID+50, 58150, 0, 41, 2837, 1, 0, 640, 0, -11191, -2122, 27, 0, 120, 0),
(@CGUID+51, 57883, 0, 41, 2837, 1, 0, 640, 0, -11214, -2153, 22.7, 3.4, 120, 0),
(@CGUID+52, 57893, 0, 41, 2837, 1, 0, 640, 1, -11218, -2172, 22.7, 3.4, 120, 0),
(@CGUID+53, 57892, 0, 41, 2837, 1, 0, 640, 1, -11211, -2175, 22.7, 3.4, 120, 0),
(@CGUID+54, 58150, 0, 41, 2837, 1, 0, 640, 0, -11210, -2164, 22.7, 0, 120, 0),
(@CGUID+55, 57893, 0, 41, 2837, 1, 0, 640, 1, -11240, -2180, 22.7, 3.14, 120, 0),
(@CGUID+56, 57883, 0, 41, 2837, 1, 0, 640, 0, -11240, -2196, 22.7, 3.14, 120, 0),
(@CGUID+57, 57892, 0, 41, 2837, 1, 0, 640, 1, -11243, -2200, 22.7, 3.14, 120, 0),
(@CGUID+58, 58150, 0, 41, 2837, 1, 0, 640, 0, -11235, -2188, 22.7, 0, 120, 0),
(@CGUID+59, 57893, 0, 41, 2837, 1, 0, 640, 1, -11275, -2190, 22.7, 3.14, 120, 0),
(@CGUID+60, 57883, 0, 41, 2837, 1, 0, 640, 0, -11275, -2195, 22.7, 3.14, 120, 0),
(@CGUID+61, 58150, 0, 41, 2837, 1, 0, 640, 0, -11267, -2192, 22.7, 0, 120, 0),
(@CGUID+62, 57893, 0, 41, 2837, 1, 0, 640, 1, -11322, -2186, 22.7, 3.14, 120, 0),
(@CGUID+63, 57892, 0, 41, 2837, 1, 0, 640, 1, -11322, -2191, 22.7, 3.14, 120, 0),
(@CGUID+64, 58150, 0, 41, 2837, 1, 0, 640, 0, -11314, -2189, 22.7, 0, 120, 0),
(@CGUID+65, 57910, 0, 41, 2837, 1, 0, 640, 1, -11383, -2184, 23.1, 3.14, 60, 0),
(@CGUID+66, 58039, 0, 41, 2837, 1, 0, 640, 0, -11373, -2170, 23.1, 0, 120, 0),
(@CGUID+67, 58039, 0, 41, 2837, 1, 0, 640, 0, -11393, -2170, 23.1, 0, 120, 0),
(@CGUID+68, 58039, 0, 41, 2837, 1, 0, 640, 0, -11373, -2198, 23.1, 0, 120, 0),
(@CGUID+69, 58039, 0, 41, 2837, 1, 0, 640, 0, -11393, -2198, 23.1, 0, 120, 0),
(@CGUID+70, 58038, 0, 267, 3486, 1, 0, 651, 1, -35, -1580, 194.7, 0.1, 120, 0),
(@CGUID+71, 58043, 0, 267, 3486, 1, 0, 651, 0, -29, -1589, 194.6, 2.2, 120, 0),
(@CGUID+72, 58044, 0, 267, 3486, 1, 0, 651, 0, -22, -1583, 194.5, 2.8, 120, 0),
(@CGUID+73, 58044, 0, 267, 3486, 1, 0, 651, 0, -17, -1595, 194.5, 1.1, 120, 0),
(@CGUID+74, 58044, 0, 267, 3486, 1, 0, 651, 0, -31, -1601, 194.5, 5.4, 120, 0),
(@CGUID+75, 58044, 0, 267, 3486, 1, 0, 651, 0, -13, -1577, 194.5, 0.4, 120, 0),
(@CGUID+76, 58044, 0, 267, 3486, 1, 0, 651, 0, 20, -1584, 194.6, 3.9, 120, 0),
(@CGUID+77, 58042, 0, 267, 3486, 1, 0, 651, 0, 23.9, -1589, 195.4, 0, 120, 0),
(@CGUID+78, 58042, 0, 267, 3486, 1, 0, 651, 0, 32, -1593, 195.4, 0, 120, 0),
(@CGUID+79, 58042, 0, 267, 3486, 1, 0, 651, 0, 14, -1587, 195, 0, 120, 0),
(@CGUID+80, 58042, 0, 267, 3486, 1, 0, 651, 0, 0, -1586, 195, 0, 120, 0),
(@CGUID+81, 58042, 0, 267, 3486, 1, 0, 651, 0, -6, -1588, 195.4, 0, 120, 0),
(@CGUID+82, 58042, 0, 267, 3486, 1, 0, 651, 0, 5, -1581, 195, 0, 120, 0),
(@CGUID+83, 58042, 0, 267, 3486, 1, 0, 651, 0, 12.2, -1630, 204.3, 0, 120, 0),
(@CGUID+84, 58042, 0, 267, 3486, 1, 0, 651, 0, 12.2, -1639, 210, 0, 120, 0),
(@CGUID+85, 58042, 0, 267, 3486, 1, 0, 651, 0, 0.7, -1581, 203.9, 0, 120, 0),
(@CGUID+86, 58042, 0, 267, 3486, 1, 0, 651, 0, -14, -1602, 194.5, 0, 120, 0),
(@CGUID+87, 58042, 0, 267, 3486, 1, 0, 651, 0, 38, -1604, 195.5, 0, 120, 0),
(@CGUID+88, 58042, 0, 267, 3486, 1, 0, 651, 0, 20, -1597, 195.4, 0, 120, 0),
(@CGUID+89, 58042, 0, 267, 3486, 1, 0, 651, 0, 4, -1604, 195.4, 0, 120, 0),
(@CGUID+90, 58042, 0, 267, 3486, 1, 0, 651, 0, 9, -1612, 196.7, 0, 120, 0),
(@CGUID+91, 58042, 0, 267, 3486, 1, 0, 651, 0, 24, -1622, 197.6, 0, 120, 0);

DELETE FROM `creature_addon` WHERE `guid` BETWEEN @CGUID+0 AND @CGUID+91;
INSERT INTO `creature_addon` (`guid`, `waypointPathId`, `StandState`, `SheathState`, `auras`) VALUES
(@CGUID+2, 0, 0, 1, '60921'),
(@CGUID+27, (@CGUID+27)*10, 0, 1, '109155'),
(@CGUID+37, (@CGUID+37)*10, 0, 1, '109155'),
(@CGUID+71, 0, 7, 1, ''),
(@CGUID+72, 0, 7, 1, ''),
(@CGUID+73, 0, 7, 1, ''),
(@CGUID+74, 0, 7, 1, ''),
(@CGUID+75, 0, 7, 1, ''),
(@CGUID+76, 0, 7, 1, '');

DELETE FROM `waypoint_data` WHERE `id` IN ((@CGUID+27)*10, (@CGUID+37)*10);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `delay`, `move_type`) VALUES
((@CGUID+27)*10, 1, -1503.5, 1388.5, 35.6, 9000, 0),
((@CGUID+27)*10, 2, -1509.4, 1369.4, 36, 0, 0),
((@CGUID+27)*10, 3, -1508, 1345, 35.6, 9000, 0),
((@CGUID+27)*10, 4, -1509.4, 1369.4, 36, 0, 0),
((@CGUID+37)*10, 1, -1740, 1340.2, 19.9, 9000, 0),
((@CGUID+37)*10, 2, -1716.4, 1339.6, 20.3, 0, 0),
((@CGUID+37)*10, 3, -1696.6, 1340, 15.8, 0, 0),
((@CGUID+37)*10, 4, -1684.8, 1328.7, 16, 0, 0),
((@CGUID+37)*10, 5, -1685.2, 1312.8, 20.3, 9000, 0),
((@CGUID+37)*10, 6, -1684.8, 1328.7, 16, 0, 0),
((@CGUID+37)*10, 7, -1696.6, 1340, 15.8, 0, 0),
((@CGUID+37)*10, 8, -1716.4, 1339.6, 20.3, 0, 0);
