-- Karazhan: the infernal which has just been called is the one that lands
DELETE FROM `spell_script_names` WHERE `spell_id` = 30834;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (30834, 'spell_malchezaar_infernal_relay');

-- Karazhan: Shade of Aran, Summon Blizzard activates the blizzard stalker
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 29969;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 29969, 0, 0, 31, 0, 3, 17161, 0, 0, 0, 0, '', 'Shade of Aran - Summon Blizzard - target Shade of Aran Blizzard');

-- Karazhan: Barnes begins to talk 16 seconds after he has been addressed
UPDATE `script_waypoint` SET `waittime` = 1500 WHERE `entry` = 16812 AND `pointid` = 0;

-- Karazhan: Barnes announces that he prepares the audience
DELETE FROM `creature_text` WHERE `CreatureID` = 16812 AND `GroupID` = 12;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(16812, 12, 0, 'Splendid. I''m going to get the audience ready. Break a leg!', 12, 0, 100, 0, 0, 0, 0, 14056, 0, 'Barnes SAY_BARNES_START');

-- Karazhan: Barnes has an own text and option for each play after a wipe
UPDATE `npc_text` SET `text0_0` = 'Wow, you totally bombed out there. Let''s think of that as a rehearsal, shall we? Ready to go out again?', `Probability0` = 1 WHERE `ID` = 8975;
DELETE FROM `npc_text` WHERE `ID` = 8982;
INSERT INTO `npc_text` (`ID`, `text0_0`, `BroadcastTextID0`, `Probability0`, `Emote0_0`) VALUES
(8982, 'The romantic plays are really tough, but you''ll do better this time. You have TALENT. Ready?', 14119, 1, 1);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 7421 AND `OptionID` IN (1, 2, 3);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(7421, 1, 0, 'The wolf''s going down.', 14074, 0, 0, 0, 0, 0, 0, NULL, 0, 0),
(7421, 2, 0, 'I''ll nail it!', 14120, 0, 0, 0, 0, 0, 0, NULL, 0, 0),
(7421, 3, 0, 'I''ve never been more ready.', 14121, 0, 0, 0, 0, 0, 0, NULL, 0, 0);

-- Karazhan: scenery of the three plays, shown by the instance script
DELETE FROM `gameobject` WHERE `guid` BETWEEN 413600 AND 413607;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(413600, 183491, 532, 3457, 3457, 1, 0, 1, 169, 0, -1, -10890.9, -1744.06, 90.4765, -1.67552, 0, 0, -0.743146, 0.669129, 180, 100, 1, '', 0),
(413601, 183492, 532, 3457, 3457, 1, 0, 1, 169, 0, -1, -10880.2, -1760.6, 90.4765, -1.67552, 0, 0, -0.743146, 0.669129, 180, 100, 1, '', 0),
(413602, 183492, 532, 3457, 3457, 1, 0, 1, 169, 0, -1, -10898.7, -1752.38, 90.4765, -1.67552, 0, 0, -0.743146, 0.669129, 180, 100, 1, '', 0),
(413603, 183492, 532, 3457, 3457, 1, 0, 1, 169, 0, -1, -10907.4, -1759.4, 90.4765, -1.67552, 0, 0, -0.743146, 0.669129, 180, 100, 1, '', 0),
(413604, 183493, 532, 3457, 3457, 1, 0, 1, 169, 0, -1, -10888.7, -1756.65, 90.4765, -1.67552, 0, 0, -0.743146, 0.669129, 180, 100, 1, '', 0),
(413605, 183443, 532, 3457, 3457, 1, 0, 1, 169, 0, -1, -10890.9, -1744.06, 90.4765, -1.67552, 0, 0, -0.743146, 0.669129, 180, 100, 1, '', 0),
(413606, 183494, 532, 3457, 3457, 1, 0, 1, 169, 0, -1, -10905.8, -1749.38, 110.477, -1.67552, 0, 0, -0.743146, 0.669129, 180, 100, 1, '', 0),
(413607, 183495, 532, 3457, 3457, 1, 0, 1, 169, 0, -1, -10895.9, -1748.06, 90.4765, -1.67552, 0, 0, -0.743146, 0.669129, 180, 100, 1, '', 0);
UPDATE `gameobject` SET `spawntimesecs` = 180 WHERE `guid` IN (24346, 24381, 24382, 24383, 24384) AND `map` = 532;
DELETE FROM `spawn_group_template` WHERE `groupId` IN (605, 606, 607);
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(605, 'Karazhan - Opera - Wizard of Oz', 4),
(606, 'Karazhan - Opera - Big Bad Wolf', 4),
(607, 'Karazhan - Opera - Romulo and Julianne', 4);
DELETE FROM `spawn_group` WHERE `groupId` IN (605, 606, 607);
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(605, 1, 24346), (605, 1, 24381), (605, 1, 24382), (605, 1, 24383), (605, 1, 24384),
(606, 1, 413600), (606, 1, 413601), (606, 1, 413602), (606, 1, 413603), (606, 1, 413604),
(607, 1, 413605), (607, 1, 413606), (607, 1, 413607);

-- Karazhan: Medivh and Arcanagos speak the official texts
DELETE FROM `creature_text` WHERE `CreatureID` IN (17651, 17652);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17651, 0, 0, 'You''ve got my attention, dragon.  You''ll find I''m not as easily scared as the villagers below.', 14, 0, 100, 0, 0, 0, 0, 14295, 0, 'Image of Medivh SAY_DIALOG_MEDIVH_1'),
(17651, 1, 0, 'You dare challenge me at my own dwelling?  Your arrogance is astounding, even for a dragon!', 14, 0, 100, 0, 0, 0, 0, 14297, 0, 'Image of Medivh SAY_DIALOG_MEDIVH_3'),
(17651, 2, 0, 'I do not know what you speak of, dragon... but  I will not be bullied by this display of insolence.  I''ll leave Karazhan when it suits me!', 14, 0, 100, 0, 0, 0, 0, 14299, 0, 'Image of Medivh SAY_DIALOG_MEDIVH_5'),
(17651, 3, 0, '%s begins to cast a spell of great power, weaving his own essence into the magic.', 16, 0, 100, 0, 0, 0, 0, 14308, 0, 'Image of Medivh EMOTE_DIALOG_MEDIVH_7'),
(17651, 4, 0, 'He should not have angered me.  I must go... recover my strength now...', 12, 0, 100, 0, 0, 0, 0, 14316, 0, 'Image of Medivh SAY_DIALOG_MEDIVH_9'),
(17652, 0, 0, 'Your dabbling in the arcane has gone too far, Medivh.  You''ve attracted the attention of powers beyond your understanding.  You must leave Karazhan at once!', 14, 0, 100, 0, 0, 0, 0, 14296, 0, 'Image of Arcanagos SAY_DIALOG_ARCANAGOS_2'),
(17652, 1, 0, 'A dark power seeks to use you, Medivh!  If you stay, dire days will follow.  You must hurry, we don''t have much time!', 14, 0, 100, 0, 0, 0, 0, 14298, 0, 'Image of Arcanagos SAY_DIALOG_ARCANAGOS_4'),
(17652, 2, 0, 'You leave me no alternative.  I will stop you by force if you won''t listen to reason!', 14, 0, 100, 0, 0, 0, 0, 14300, 0, 'Image of Arcanagos SAY_DIALOG_ARCANAGOS_6'),
(17652, 3, 0, 'What have you done, wizard?  This cannot be!  I''m burning from... within!', 14, 0, 100, 0, 0, 0, 0, 14294, 0, 'Image of Arcanagos SAY_DIALOG_ARCANAGOS_8');

-- Karazhan: the beasts of the servants' quarters announce themselves
DELETE FROM `creature_text` WHERE `CreatureID` IN (16179, 16180, 16181);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(16179, 0, 0, '%s skitters out from the shadows...', 16, 0, 100, 0, 0, 0, 0, 12324, 1, 'Hyakiss the Lurker EMOTE_SPAWN'),
(16180, 0, 0, '%s flaps down from the ceiling...', 16, 0, 100, 0, 0, 0, 0, 12322, 1, 'Shadikith the Glider EMOTE_SPAWN'),
(16181, 0, 0, '%s howls through the halls...', 16, 0, 100, 0, 0, 0, 0, 12323, 1, 'Rokad the Ravager EMOTE_SPAWN');

-- Karazhan: spells of Hyakiss the Lurker and Shadikith the Glider
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 16180;
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (16179, 16180);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(16179, 0, 0, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 11, 22766, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hyakiss the Lurker - On Reset - Cast ''Sneak'''),
(16179, 0, 1, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 28, 22766, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hyakiss the Lurker - On Aggro - Remove Aura ''Sneak'''),
(16179, 0, 2, 0, 0, 0, 100, 0, 5000, 5000, 8000, 12000, 0, 11, 29901, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Hyakiss the Lurker - In Combat - Cast ''Acidic Fang'''),
(16179, 0, 3, 0, 0, 0, 100, 0, 8000, 12000, 15000, 20000, 0, 11, 29896, 0, 0, 0, 0, 0, 5, 40, 1, 0, 0, 0, 0, 0, 'Hyakiss the Lurker - In Combat - Cast ''Hyakiss'' Web'''),
(16180, 0, 0, 0, 0, 0, 100, 0, 8000, 12000, 15000, 25000, 0, 11, 29903, 0, 0, 0, 0, 0, 28, 45, 1, 1, 0, 0, 0, 0, 'Shadikith the Glider - In Combat - Cast ''Dive'''),
(16180, 0, 1, 0, 0, 0, 100, 0, 5000, 8000, 15000, 25000, 0, 11, 29904, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadikith the Glider - In Combat - Cast ''Sonic Burst'''),
(16180, 0, 2, 0, 0, 0, 100, 0, 12000, 16000, 15000, 25000, 0, 11, 29905, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadikith the Glider - In Combat - Cast ''Wing Buffet''');

-- Karazhan: Arcane Protector chooses one of three defense modes
DELETE FROM `creature_text` WHERE `CreatureID` = 16504;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(16504, 0, 0, 'Activating defense mode EL-7M.', 12, 0, 100, 0, 0, 0, 0, 13449, 0, 'Arcane Protector SAY_MODE_MELEE'),
(16504, 1, 0, 'Activating defense mode EL-5R.', 12, 0, 100, 0, 0, 0, 0, 13450, 0, 'Arcane Protector SAY_MODE_RANGED'),
(16504, 2, 0, 'Activating defense mode EL-2S.', 12, 0, 100, 0, 0, 0, 0, 13451, 0, 'Arcane Protector SAY_MODE_SPELL');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 16504 AND `source_type` = 0 AND `id` IN (0, 3);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (1650400, 1650401, 1650402) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(16504, 0, 0, 0, 0, 0, 100, 0, 4000, 8000, 25000, 35000, 0, 87, 1650400, 1650401, 1650402, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Arcane Protector - In Combat - Run Random Script (Defense Mode)'),
(16504, 0, 3, 0, 0, 0, 100, 0, 10000, 15000, 20000, 30000, 0, 11, 29840, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Arcane Protector - In Combat - Cast ''Fist of Stone'''),
(1650400, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Arcane Protector - On Script - Say Line 0 (Melee)'),
(1650400, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 29788, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Arcane Protector - On Script - Cast ''Return Fire'' (Melee)'),
(1650401, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Arcane Protector - On Script - Say Line 1 (Ranged)'),
(1650401, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 29794, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Arcane Protector - On Script - Cast ''Return Fire'' (Ranged)'),
(1650402, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Arcane Protector - On Script - Say Line 2 (Spells)'),
(1650402, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 29793, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Arcane Protector - On Script - Cast ''Return Fire'' (Spells)');

-- Karazhan: missing spells of the trash
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 16596;
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 16410 AND `id` = 3) OR (`entryorguid` = 16412 AND `id` IN (2, 3)) OR (`entryorguid` = 16178 AND `id` = 3) OR `entryorguid` = 16596);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(16178, 0, 3, 0, 0, 0, 100, 0, 6000, 10000, 12000, 18000, 0, 11, 29309, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Phase Hound - In Combat - Cast ''Phase Shift'''),
(16410, 0, 3, 0, 0, 0, 100, 0, 8000, 12000, 20000, 30000, 0, 11, 29546, 0, 0, 0, 0, 0, 5, 35, 1, 0, 0, 0, 0, 0, 'Spectral Retainer - In Combat - Cast ''Oath of Fealty'''),
(16412, 0, 2, 0, 0, 0, 100, 0, 3000, 6000, 15000, 20000, 0, 11, 29675, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ghostly Baker - In Combat - Cast ''Roast'''),
(16412, 0, 3, 0, 0, 0, 100, 0, 7000, 10000, 10000, 15000, 0, 11, 29676, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ghostly Baker - In Combat - Cast ''Rolling Pin'''),
(16596, 0, 0, 0, 0, 0, 100, 0, 5000, 5000, 20000, 20000, 0, 11, 29935, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Greater Fleshbeast - In Combat - Cast ''Gaping Maw'''),
(16596, 0, 1, 0, 0, 0, 100, 0, 10000, 10000, 15000, 15000, 0, 11, 29939, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Greater Fleshbeast - In Combat - Cast ''Infectious Poison''');

-- Karazhan: Shade of Aran announces his arcane explosion
DELETE FROM `creature_text` WHERE `CreatureID` = 16524 AND `GroupID` = 10;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(16524, 10, 0, '%s begins channelling his mana into a powerful arcane spell.', 16, 0, 100, 0, 0, 0, 0, 13515, 0, 'Shade of Aran EMOTE_EXPLOSION');
