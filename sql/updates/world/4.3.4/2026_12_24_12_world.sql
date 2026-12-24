-- Quest line of the legendary staff "Dragonwrath, Tarecgosa's Rest"

SET @CGUID := 397000;
SET @OGUID := 239900;
SET @MENU  := 57050;
SET @TEXT  := 730000;

-- ----------------------------------------------------------------------------
-- Quests
-- ----------------------------------------------------------------------------
-- Priest, Shaman, Mage, Warlock and Druid
UPDATE `quest_template_addon` SET `AllowableClasses`= 1488 WHERE `ID` IN (29129, 29132, 29134, 29135, 29193, 29194, 29225, 29234, 29239, 29240, 29269, 29270, 29285, 29307, 29308, 29309, 29312, 29452, 29453);
-- Alliance
UPDATE `quest_template_addon` SET `AllowableRaces`= 2098253 WHERE `ID` IN (29453, 29132, 29307, 29312);
-- Horde
UPDATE `quest_template_addon` SET `AllowableRaces`= 946 WHERE `ID` IN (29452, 29129, 29308, 29309);
UPDATE `quest_template_addon` SET `NextQuestID`= 29132 WHERE `ID`= 29453;
UPDATE `quest_template_addon` SET `PrevQuestID`= 29135 WHERE `ID`= 29193;
UPDATE `quest_template_addon` SET `PrevQuestID`= 29234 WHERE `ID`= 29239;
UPDATE `quest_template_addon` SET `PrevQuestID`= 29239 WHERE `ID`= 29240;
UPDATE `quest_template_addon` SET `PrevQuestID`= 29285 WHERE `ID` IN (29307, 29308);
-- The hidden quest is rewarded by opening the portal and must not replace "Delegation"
UPDATE `quest_template_addon` SET `NextQuestID`= 0, `ExclusiveGroup`= 0 WHERE `ID` IN (29234, 29432);

-- ----------------------------------------------------------------------------
-- Creature templates
-- ----------------------------------------------------------------------------
UPDATE `creature_template` SET `ScriptName`= 'npc_dragonwrath_vision_of_the_future' WHERE `entry`= 52605;
UPDATE `creature_template` SET `ScriptName`= 'npc_dragonwrath_coldarra_watcher' WHERE `entry`= 52833;
UPDATE `creature_template` SET `ScriptName`= 'npc_dragonwrath_tarecgosa_intro' WHERE `entry`= 52832;
UPDATE `creature_template` SET `ScriptName`= 'npc_dragonwrath_ambush' WHERE `entry`= 53164;
UPDATE `creature_template` SET `ScriptName`= 'npc_dragonwrath_at_one' WHERE `entry`= 53182;
UPDATE `creature_template` SET `ScriptName`= 'npc_dragonwrath_alignment' WHERE `entry`= 53227;
UPDATE `creature_template` SET `ScriptName`= 'npc_dragonwrath_quest_giver', `npcflag`= `npcflag` | 1 WHERE `entry` IN (15192, 53009, 53149, 53215);
UPDATE `creature_template` SET `ScriptName`= 'npc_dragonwrath_hallegosa', `npcflag`= `npcflag` | 1 WHERE `entry` IN (53371, 53466);
UPDATE `creature_template` SET `npcflag`= `npcflag` | 1 WHERE `entry` IN (52835, 52995);
UPDATE `creature_template` SET `AIName`= 'SmartAI' WHERE `entry` IN (52382, 52408);

-- Firelands
UPDATE `creature_template` SET `ScriptName`= 'npc_firelands_dull_focus' WHERE `entry` IN (53951, 53963, 53968, 53970);
UPDATE `creature_template` SET `ScriptName`= 'npc_firelands_circle_of_thorns_portal', `npcflag`= 0 WHERE `entry` IN (54247, 54250);
UPDATE `creature_template` SET `ScriptName`= 'npc_firelands_branch_of_nordrassil' WHERE `entry`= 53796;
UPDATE `creature_template` SET `ScriptName`= 'npc_firelands_heart_of_ragnaros' WHERE `entry`= 54293;
UPDATE `creature_template` SET `ScriptName`= 'npc_firelands_burning_treant' WHERE `entry`= 53832;
UPDATE `creature_template` SET `ScriptName`= 'npc_firelands_tormented_protector' WHERE `entry`= 53825;
UPDATE `creature_template` SET `ScriptName`= 'npc_firelands_volcanus' WHERE `entry`= 53833;
-- Estimated values
UPDATE `creature_template` SET `DamageModifier`= 15, `mechanic_immune_mask`= 650854271 WHERE `entry` IN (53825, 53833);
UPDATE `creature_template` SET `DamageModifier`= 20, `mechanic_immune_mask`= 650854271 WHERE `entry` IN (53975, 53976);
-- CREATURE_STATIC_FLAG_UNKILLABLE, the event continues when the protector is slain
UPDATE `creature_template` SET `StaticFlags`= `StaticFlags` & ~8 WHERE `entry` IN (53825, 53975);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`= 54247;

-- The Nexus
UPDATE `creature_template` SET `ScriptName`= 'npc_nexus_tarecgosa' WHERE `entry`= 53505;
UPDATE `creature_template` SET `ScriptName`= 'npc_nexus_thyrinar' WHERE `entry`= 53472;
UPDATE `creature_template` SET `ScriptName`= 'npc_nexus_legendary_guardian' WHERE `entry` IN (53414, 53484, 53486, 53513, 53532, 53614);
-- Estimated values
UPDATE `creature_template` SET `DamageModifier`= 1.5 WHERE `entry` IN (53414, 53484, 53486, 53513, 53532);
UPDATE `creature_template` SET `DamageModifier`= 2 WHERE `entry` IN (53472, 53614);

-- The heart is surrounded by flames, the finished staff by arcane energies
UPDATE `creature_template_addon` SET `auras`= '42726' WHERE `entry`= 54293;
DELETE FROM `creature_template_addon` WHERE `entry`= 53422;
INSERT INTO `creature_template_addon` (`entry`, `SheathState`, `auras`) VALUES
(53422, 1, '101105');

DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (53422, 54233);
INSERT INTO `creature_template_movement` (`CreatureId`, `HoverInitiallyEnabled`, `GravityInitiallyDisabled`) VALUES
(53422, 0, 1),
(54233, 0, 1);

DELETE FROM `creature_equip_template` WHERE `CreatureID` IN (53422, 54233);
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`) VALUES
(53422, 1, 71086),
(54233, 1, 71084);

-- ----------------------------------------------------------------------------
-- Gameobjects
-- ----------------------------------------------------------------------------
DELETE FROM `gameobject_template` WHERE `entry`= 209100;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data1`, `AIName`, `ScriptName`) VALUES
(209100, 10, 10729, 'Branch of Nordrassil', '', '', '', 1, 29234, '', 'go_firelands_branch_of_nordrassil');

DELETE FROM `gameobject_template_locale` WHERE `entry`= 209100;
INSERT INTO `gameobject_template_locale` (`entry`, `locale`, `name`) VALUES
(209100, 'koKR', '놀드랏실의 가지');

-- Additional Rhyolite Fragments on the Ridge of Ancient Flame
DELETE FROM `gameobject` WHERE `guid` BETWEEN @OGUID+0 AND @OGUID+7;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(@OGUID+0, 209033, 720, 15, 169, -425, -300, 99.06, 0.5, 0.247404, 0.968912, 7200, 255, 1),
(@OGUID+1, 209033, 720, 15, 169, -418, -265, 101.97, 1.2, 0.564642, 0.825336, 7200, 255, 1),
(@OGUID+2, 209033, 720, 15, 169, -400, -300, 100.64, 2.1, 0.867423, 0.497571, 7200, 255, 1),
(@OGUID+3, 209033, 720, 15, 169, -395, -270, 100.53, 2.9, 0.992713, 0.120503, 7200, 255, 1),
(@OGUID+4, 209033, 720, 15, 169, -388, -250, 99.00, 3.6, 0.973848, -0.227202, 7200, 255, 1),
(@OGUID+5, 209033, 720, 15, 169, -430, -282, 101.66, 4.4, 0.808496, -0.588501, 7200, 255, 1),
(@OGUID+6, 209033, 720, 15, 169, -405, -255, 98.82, 5.2, 0.515501, -0.856889, 7200, 255, 1),
(@OGUID+7, 209033, 720, 15, 169, -382, -290, 100.24, 6.0, 0.14112, -0.989992, 7200, 255, 1);

-- ----------------------------------------------------------------------------
-- Creature spawns
-- ----------------------------------------------------------------------------
DELETE FROM `creature` WHERE `guid` BETWEEN @CGUID+0 AND @CGUID+16;
INSERT INTO `creature` (`guid`, `id`, `map`, `spawnMask`, `PhaseId`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `unit_flags`) VALUES
-- Coldarra
(@CGUID+0, 52833, 571, 1, 169, 0, 3930, 6589, 170.68, 2.6, 300, 0),
(@CGUID+1, 52835, 571, 1, 430, 0, 3920, 6595, 168.9, 5.74, 300, 0),
(@CGUID+2, 53149, 571, 1, 438, 0, 3987, 6758, 157.74, 0.6, 300, 0),
(@CGUID+3, 53147, 571, 1, 438, 0, 3996, 6764, 159.4, 3.9, 300, 768),
(@CGUID+4, 53210, 571, 1, 441, 0, 3987, 6758, 157.74, 0.6, 300, 0),
(@CGUID+5, 53215, 571, 1, 448, 0, 3715, 7236, 225.82, 2.2, 300, 0),
(@CGUID+6, 53349, 571, 1, 449, 0, 4015, 7228, 183.3, 3.6, 300, 0),
-- Amber Ledge
(@CGUID+7, 53009, 571, 1, 169, 0, 3531, 5888, 143.88, 2.4, 300, 0),
(@CGUID+8, 54233, 571, 1, 169, 1, 3499, 5920, 141.36, 5.5, 300, 0),
-- Nordrassil
(@CGUID+9, 52995, 1, 1, 169, 0, 5543, -3566, 1570.07, 3.9, 300, 0),
-- Stormwind and Orgrimmar
(@CGUID+10, 53466, 0, 1, 169, 0, -8642, 771, 97.14, 4.2, 300, 0),
(@CGUID+11, 53371, 1, 1, 169, 0, 1601, -4369, 21.17, 2.4, 300, 0),
(@CGUID+12, 53422, 0, 1, 449, 1, -8652, 752, 98.1, 5.66, 300, 0),
(@CGUID+13, 53422, 1, 1, 449, 1, 1596, -4362, 22.2, 2.43, 300, 0),
-- The Nexus
(@CGUID+14, 53505, 576, 3, 430, 0, 162, -7, -16.64, 3.1, 300, 0),
(@CGUID+15, 53567, 576, 3, 459, 0, 620, 80, -20.32, 3.1, 300, 0),
-- Firelands
(@CGUID+16, 53796, 720, 15, 169, 0, 457, 507, 244.5, 3.9, 604800, 0);

DELETE FROM `creature_addon` WHERE `guid`= @CGUID+3;
INSERT INTO `creature_addon` (`guid`, `StandState`, `SheathState`) VALUES
(@CGUID+3, 7, 1);

-- ----------------------------------------------------------------------------
-- Gossip
-- ----------------------------------------------------------------------------
DELETE FROM `npc_text` WHERE `ID` BETWEEN @TEXT+0 AND @TEXT+5;
INSERT INTO `npc_text` (`ID`, `BroadcastTextID0`, `Probability0`) VALUES
(@TEXT+0, 51463, 1), -- Tarecgosa
(@TEXT+1, 51612, 1), -- Kalecgos, Nordrassil
(@TEXT+2, 51616, 1),
(@TEXT+3, 51618, 1),
(@TEXT+4, 51613, 1), -- Kalecgos, Borean Tundra
(@TEXT+5, 51870, 1); -- Kalecgos, before the council

DELETE FROM `gossip_menu` WHERE `MenuID` BETWEEN @MENU+0 AND @MENU+7 OR (`MenuID`= 12763 AND `TextID`= 17951);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES
(@MENU+0, @TEXT+0),
(@MENU+1, @TEXT+1),
(@MENU+2, @TEXT+2),
(@MENU+3, @TEXT+3),
(@MENU+4, @TEXT+4),
(@MENU+5, @TEXT+4),
(@MENU+6, @TEXT+5),
(@MENU+7, 18131),
(12763, 17951);

DELETE FROM `creature_template_gossip` WHERE `CreatureID` IN (52835, 52995, 53009, 53149, 53215, 53371, 53466);
INSERT INTO `creature_template_gossip` (`CreatureID`, `MenuID`) VALUES
(52835, @MENU+0),
(52995, @MENU+1),
(53009, @MENU+4),
(53149, @MENU+5),
(53215, @MENU+6),
(53371, @MENU+7),
(53466, @MENU+7);

UPDATE `gossip_menu_option` SET `OptionType`= 1, `OptionNpcflag`= 1 WHERE (`MenuID`= 6539 AND `OptionID`= 16) OR (`MenuID`= 12760 AND `OptionID`= 0);
DELETE FROM `gossip_menu_option` WHERE `MenuID` BETWEEN @MENU+0 AND @MENU+7 OR (`MenuID`= 12763 AND `OptionID`= 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`) VALUES
(12763, 0, 0, 'I am ready to meet with Anachronos, Coridormi. ', 51262, 1, 1, 0),
(@MENU+1, 0, 0, 'My vision in the Eye of Eternity haunts me, Kalecgos. What do you make of it?', 51615, 1, 1, @MENU+2),
(@MENU+2, 0, 0, 'Who is Tarecgosa? I could not have made it through the Nexus without her.', 51617, 1, 1, @MENU+3),
(@MENU+4, 0, 0, 'I am prepared to accompany you, Kalecgos.', 51659, 1, 1, 0),
(@MENU+5, 0, 0, 'It would be my honor, Kalecgos.', 51729, 1, 1, 0),
(@MENU+6, 0, 0, 'I am willing, Kalecgos. I shall cast Tarecgosa''s vote on her behalf.', 51745, 1, 1, 0),
(@MENU+7, 0, 0, 'I am ready to take part in the ceremony, Hallegosa.', 51883, 1, 1, 0);

-- Ziradormi and Coridormi send the player to Anachronos
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (52382, 52408) AND `source_type`= 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `action_type`, `action_param1`, `action_param2`, `target_type`, `comment`) VALUES
(52382, 0, 0, 1, 62, 0, 100, 0, 12760, 0, 72, 0, 0, 7, 'Ziradormi - On Gossip Option 0 Selected - Close Gossip'),
(52382, 0, 1, 0, 61, 0, 100, 0, 0, 0, 85, 97410, 2, 7, 'Ziradormi - On Link - Invoker Cast Player Teleport'),
(52408, 0, 0, 1, 62, 0, 100, 0, 12763, 0, 72, 0, 0, 7, 'Coridormi - On Gossip Option 0 Selected - Close Gossip'),
(52408, 0, 1, 0, 61, 0, 100, 0, 0, 0, 85, 97410, 2, 7, 'Coridormi - On Link - Invoker Cast Player Teleport');

-- ----------------------------------------------------------------------------
-- Conditions: gossip
-- 47 = quest state, 2 = completed, 8 = incomplete, 64 = rewarded, 1 = not taken
-- ----------------------------------------------------------------------------
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`= 14 AND ((`SourceGroup`= 6539 AND `SourceEntry`= 17956) OR (`SourceGroup` IN (12760, 12763) AND `SourceEntry`= 17951));
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`= 15 AND ((`SourceGroup`= 6539 AND `SourceEntry`= 16) OR (`SourceGroup` IN (12760, 12763) AND `SourceEntry`= 0) OR `SourceGroup` BETWEEN @MENU+0 AND @MENU+7);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionValue1`, `ConditionValue2`, `Comment`) VALUES
(14, 6539, 17956, 0, 47, 29134, 10, 'Anachronos - Show gossip text if quest "A Wrinkle in Time" is taken'),
(14, 12760, 17951, 0, 47, 29129, 10, 'Ziradormi - Show gossip text if quest "A Legendary Engagement" is taken'),
(14, 12763, 17951, 0, 47, 29132, 10, 'Coridormi - Show gossip text if quest "A Legendary Engagement" is taken'),
(15, 6539, 16, 0, 47, 29134, 8, 'Anachronos - Show gossip option if quest "A Wrinkle in Time" is incomplete'),
(15, 12760, 0, 0, 47, 29129, 10, 'Ziradormi - Show gossip option if quest "A Legendary Engagement" is taken'),
(15, 12760, 0, 1, 47, 29134, 74, 'Ziradormi - Show gossip option if quest "A Wrinkle in Time" is taken or rewarded'),
(15, 12763, 0, 0, 47, 29132, 10, 'Coridormi - Show gossip option if quest "A Legendary Engagement" is taken'),
(15, 12763, 0, 1, 47, 29134, 74, 'Coridormi - Show gossip option if quest "A Wrinkle in Time" is taken or rewarded'),
(15, @MENU+1, 0, 0, 8, 29194, 0, 'Kalecgos - Show gossip option if quest "Through a Glass, Darkly" is rewarded'),
(15, @MENU+4, 0, 0, 47, 29240, 8, 'Kalecgos - Show gossip option if quest "Emergency Extraction" is incomplete'),
(15, @MENU+5, 0, 0, 47, 29269, 8, 'Kalecgos - Show gossip option if quest "At One" is incomplete'),
(15, @MENU+6, 0, 0, 47, 29285, 8, 'Kalecgos - Show gossip option if quest "Alignment" is incomplete'),
(15, @MENU+7, 0, 0, 47, 29309, 8, 'Hallegosa - Show gossip option if quest "The Stuff of Legends" (Horde) is incomplete'),
(15, @MENU+7, 0, 1, 47, 29312, 8, 'Hallegosa - Show gossip option if quest "The Stuff of Legends" (Alliance) is incomplete');

-- ----------------------------------------------------------------------------
-- Conditions: spell targets
-- ----------------------------------------------------------------------------
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`= 13 AND `SourceEntry` IN (98439, 100191, 100193, 100247, 100528, 101067, 101068, 101069, 101254);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionValue1`, `ConditionValue2`, `Comment`) VALUES
(13, 1, 98439, 0, 47, 29269, 8, 'Essence of Tarecgosa - Target players on quest "At One"'),
(13, 1, 100191, 0, 31, 4, 0, 'Flamewake - Target players'),
(13, 1, 100193, 0, 31, 4, 0, 'Raging Flames - Target players'),
(13, 1, 100247, 0, 31, 4, 0, 'Flame Torment - Target players'),
(13, 4, 100528, 0, 31, 3, 54020, 'Open Fiery Portal - Target bunny at the Circle of Thorns'),
(13, 4, 101067, 0, 31, 3, 54020, 'Open Fiery Portal - Target bunny at the Circle of Thorns'),
(13, 4, 101068, 0, 31, 3, 54020, 'Open Fiery Portal - Target bunny at the Circle of Thorns'),
(13, 4, 101069, 0, 31, 3, 54020, 'Open Fiery Portal - Target bunny at the Circle of Thorns'),
(13, 1, 101254, 0, 31, 3, 52409, 'Heart of Ragnaros - Target Ragnaros');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_dragonwrath_smouldering', 'spell_dragonwrath_extract_essence', 'spell_dragonwrath_extract_essence_credit', 'spell_dragonwrath_master_whisper', 'spell_dragonwrath_whisper_timer', 'spell_firelands_blessed_defender', 'spell_firelands_molten_fixation', 'spell_firelands_heart_of_ragnaros', 'spell_firelands_summon_heart_of_ragnaros');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(101093, 'spell_dragonwrath_smouldering'),
(101140, 'spell_dragonwrath_extract_essence'),
(101384, 'spell_dragonwrath_extract_essence_credit'),
(100785, 'spell_dragonwrath_master_whisper'),
(100873, 'spell_dragonwrath_master_whisper'),
(101151, 'spell_dragonwrath_master_whisper'),
(100786, 'spell_dragonwrath_whisper_timer'),
(100874, 'spell_dragonwrath_whisper_timer'),
(101154, 'spell_dragonwrath_whisper_timer'),
(100274, 'spell_firelands_blessed_defender'),
(100324, 'spell_firelands_molten_fixation'),
(101253, 'spell_firelands_heart_of_ragnaros'),
(101126, 'spell_firelands_summon_heart_of_ragnaros');

-- ----------------------------------------------------------------------------
-- Phases
-- ----------------------------------------------------------------------------
DELETE FROM `phase_area` WHERE `AreaId` IN (4024, 4265, 5151, 5170) AND `PhaseId` IN (169, 430, 438, 441, 448, 449, 459);
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(4024, 169, 'Coldarra - Default phase during the quest line of the legendary staff'),
(4024, 430, 'Coldarra - Tarecgosa Intro'),
(4024, 438, 'Coldarra - After the ambush'),
(4024, 441, 'Coldarra - At One'),
(4024, 448, 'Coldarra - Alignment'),
(4024, 449, 'Coldarra - Post Alignment'),
(4265, 430, 'The Nexus - Through a Glass, Darkly'),
(4265, 459, 'The Nexus - Through a Glass, Darkly - Complete'),
(5151, 169, 'Stormwind - Default phase during the quest line of the legendary staff'),
(5151, 449, 'Stormwind - The Stuff of Legends - Dragonwrath, Tarecgosa''s Rest'),
(5170, 169, 'Orgrimmar - Default phase during the quest line of the legendary staff'),
(5170, 449, 'Orgrimmar - The Stuff of Legends - Dragonwrath, Tarecgosa''s Rest');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`= 26 AND `SourceEntry` IN (4024, 4265, 5151, 5170) AND `SourceGroup` IN (169, 430, 438, 441, 448, 449, 459);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionValue1`, `ConditionValue2`, `Comment`) VALUES
(26, 430, 4024, 0, 47, 29193, 66, 'Coldarra - Phase 430 if quest 29193 is complete or rewarded'),
(26, 430, 4024, 0, 47, 29194, 43, 'Coldarra - Phase 430 if quest 29194 is not rewarded'),
(26, 438, 4024, 0, 47, 29240, 66, 'Coldarra - Phase 438 if quest 29240 is complete or rewarded'),
(26, 438, 4024, 0, 47, 29269, 9, 'Coldarra - Phase 438 if quest 29269 is not taken or incomplete'),
(26, 441, 4024, 0, 47, 29269, 66, 'Coldarra - Phase 441 if quest 29269 is complete or rewarded'),
(26, 441, 4024, 0, 47, 29270, 1, 'Coldarra - Phase 441 if quest 29270 is not taken'),
(26, 448, 4024, 0, 47, 29270, 74, 'Coldarra - Phase 448 if quest 29270 is taken or rewarded'),
(26, 448, 4024, 0, 47, 29285, 9, 'Coldarra - Phase 448 if quest 29285 is not taken or incomplete'),
(26, 449, 4024, 0, 47, 29285, 66, 'Coldarra - Phase 449 if quest 29285 is complete or rewarded'),
(26, 449, 4024, 0, 47, 29307, 1, 'Coldarra - Phase 449 if quest 29307 is not taken'),
(26, 449, 4024, 0, 47, 29308, 1, 'Coldarra - Phase 449 if quest 29308 is not taken'),
(26, 169, 4024, 0, 47, 29193, 66, 'Coldarra - Phase 169 together with phase 430'),
(26, 169, 4024, 0, 47, 29194, 43, 'Coldarra - Phase 169 together with phase 430'),
(26, 169, 4024, 1, 47, 29240, 66, 'Coldarra - Phase 169 together with phase 438'),
(26, 169, 4024, 1, 47, 29269, 9, 'Coldarra - Phase 169 together with phase 438'),
(26, 169, 4024, 2, 47, 29269, 66, 'Coldarra - Phase 169 together with phase 441'),
(26, 169, 4024, 2, 47, 29270, 1, 'Coldarra - Phase 169 together with phase 441'),
(26, 169, 4024, 3, 47, 29270, 74, 'Coldarra - Phase 169 together with phase 448'),
(26, 169, 4024, 3, 47, 29285, 9, 'Coldarra - Phase 169 together with phase 448'),
(26, 169, 4024, 4, 47, 29285, 66, 'Coldarra - Phase 169 together with phase 449'),
(26, 169, 4024, 4, 47, 29307, 1, 'Coldarra - Phase 169 together with phase 449'),
(26, 169, 4024, 4, 47, 29308, 1, 'Coldarra - Phase 169 together with phase 449'),
(26, 430, 4265, 0, 47, 29194, 8, 'The Nexus - Phase 430 if quest 29194 is incomplete'),
(26, 459, 4265, 0, 47, 29194, 2, 'The Nexus - Phase 459 if quest 29194 is complete'),
(26, 459, 4265, 1, 47, 29194, 64, 'The Nexus - Phase 459 if quest 29194 is rewarded'),
(26, 459, 4265, 1, 47, 29225, 1, 'The Nexus - Phase 459 if quest 29225 is not taken'),
(26, 449, 5151, 0, 47, 29312, 2, 'Stormwind - Phase 449 if quest 29312 is complete'),
(26, 169, 5151, 0, 47, 29312, 2, 'Stormwind - Phase 169 together with phase 449'),
(26, 449, 5170, 0, 47, 29309, 2, 'Orgrimmar - Phase 449 if quest 29309 is complete'),
(26, 169, 5170, 0, 47, 29309, 2, 'Orgrimmar - Phase 169 together with phase 449');
