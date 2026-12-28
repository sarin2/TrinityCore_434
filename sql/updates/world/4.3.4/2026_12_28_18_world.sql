-- Sunwell Plateau: repairs of the repair stage (map 580)

-- Brutallus: the scene with Madrigosa starts when the raid comes down to the garden
DELETE FROM `areatrigger_scripts` WHERE `entry` = 4853;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(4853, 'at_sunwell_madrigosa');

-- Brutallus: Encapsulate of Madrigosa only reaches him
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 44883 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 44883, 0, 0, 31, 0, 3, 24882, 0, 0, 0, 0, '', 'Encapsulate - Target Brutallus');

-- Brutallus: the lines "I will crush you!" and "That was fun, but I still await a true challenge!" belong to other broadcast texts
UPDATE `creature_text` SET `BroadcastTextId` = 25224 WHERE `CreatureID` = 24882 AND `GroupID` = 2 AND `ID` = 0;
UPDATE `creature_text` SET `Text` = 'That was fun, but I still await a true challenge!', `BroadcastTextId` = 25225 WHERE `CreatureID` = 24882 AND `GroupID` = 3 AND `ID` = 0;

-- Felmyst: "The end has come!" belongs to another broadcast text
UPDATE `creature_text` SET `BroadcastTextId` = 25641 WHERE `CreatureID` = 25038 AND `GroupID` = 1 AND `ID` = 1;

-- Felmyst: raid boss emote before every breath
DELETE FROM `creature_text` WHERE `CreatureID` = 25038 AND `GroupID` IN (6, 7);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(25038, 7, 0, '%s takes a deep breath.', 41, 0, 100, 0, 0, 0, 0, 24548, 0, 'felmyst EMOTE_DEEP_BREATH');

-- Felmyst: the line after her death is spoken by Kalecgos
DELETE FROM `creature_text` WHERE `CreatureID` = 25319 AND `GroupID` = 11;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(25319, 11, 0, 'Madrigosa deserved a far better fate. You did what had to be done, but this battle is far from over!', 14, 0, 100, 0, 0, 12439, 0, 25261, 2, 'kalecgos YELL_KALECGOS');

-- Felmyst: the cloud over Brutallus flows to the corpse of Madrigosa
UPDATE `creature_template` SET `ScriptName` = 'npc_brutallus_death_cloud' WHERE `entry` = 25703;

-- Eredar Twins: they greet the raid with one line each
DELETE FROM `areatrigger_scripts` WHERE `entry` = 4937;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(4937, 'at_sunwell_eredar_twins');
DELETE FROM `creature_text` WHERE `CreatureID` IN (25165, 25166) AND `GroupID` IN (0, 1, 2, 3, 10);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(25165, 0, 0, 'Misery...confusion...mistrust. These are the hallmarks.', 12, 0, 100, 0, 0, 12484, 0, 25512, 1, 'sacrolash SAY_INTRO_SACROLASH'),
(25165, 10, 0, 'Alythess directs Conflagration at $n.', 41, 0, 100, 0, 0, 0, 0, 24426, 0, 'sacrolash EMOTE_CONFLAGRATION_SAC'),
(25166, 0, 0, 'Depravity...hatred...chaos. These are the pillars.', 12, 0, 100, 0, 0, 0, 0, 25511, 1, 'alythess SAY_INTRO_ALYTHESS'),
(25166, 10, 0, 'Sacrolash directs Shadow Nova at $n.', 41, 0, 100, 0, 0, 0, 0, 24424, 0, 'alythess EMOTE_SHADOW_NOVA_ALY');

-- Eredar Twins: the raid lock counts them after the death of both, not with Sacrolash
UPDATE `instance_encounters` SET `creditType` = 1, `creditEntry` = 61100 WHERE `entry` = 727;

-- Entropius: Negative Energy hits one more player every 13 seconds
DELETE FROM `spell_script_names` WHERE `spell_id` = 46285 AND `ScriptName` = 'spell_entropius_negative_energy_damage';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(46285, 'spell_entropius_negative_energy_damage');

-- Negative Energy (46289): the C++ script casts the damage already, this row cast it a second time
DELETE FROM `spell_scripts` WHERE `id` = 46289;

-- Kil'jaeden: his own broadcast texts for the end of the Darkness
UPDATE `creature_text` SET `BroadcastTextId` = 25553 WHERE `CreatureID` = 25315 AND `GroupID` = 4 AND `ID` = 0;
UPDATE `creature_text` SET `BroadcastTextId` = 25554 WHERE `CreatureID` = 25315 AND `GroupID` = 4 AND `ID` = 1;
UPDATE `creature_text` SET `BroadcastTextId` = 25555 WHERE `CreatureID` = 25315 AND `GroupID` = 4 AND `ID` = 2;

-- Epilogue of Kil'jaeden
DELETE FROM `creature_text` WHERE `CreatureID` IN (26246, 26247);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(26246, 0, 0, 'Mortal heroes - your victory here today was foretold long ago. My brother''s anguished cry of defeat will echo across the universe - bringing renewed hope to all those who still stand against the Burning Crusade.', 12, 0, 100, 0, 0, 0, 0, 25403, 1, 'velen SAY_VELEN_1'),
(26246, 1, 0, 'As the Legion''s final defeat draws ever-nearer, stand proud in the knowledge that you have saved worlds without number from the flame.', 12, 0, 100, 0, 0, 0, 0, 25404, 1, 'velen SAY_VELEN_2'),
(26246, 2, 0, 'Just as this day marks an ending, so too does it herald a new beginning...', 12, 0, 100, 0, 0, 0, 0, 25405, 1, 'velen SAY_VELEN_3'),
(26246, 3, 0, 'The creature Entropius, whom you were forced to destroy, was once the noble naaru, M''uru. In life, M''uru channeled vast energies of LIGHT and HOPE. For a time, a misguided few sought to steal those energies...', 12, 0, 100, 0, 0, 0, 0, 25407, 1, 'velen SAY_VELEN_4'),
(26246, 4, 0, 'Then fortunate it is, that I have reclaimed the noble naaru''s spark from where it fell! Where faith dwells, hope is never lost, young blood elf.', 12, 0, 100, 0, 0, 0, 0, 25409, 1, 'velen SAY_VELEN_5'),
(26246, 5, 0, 'Gaze now, mortals - upon the HEART OF M''URU! Unblemished. Bathed by the light of Creation - just as it was at the Dawn.', 12, 0, 100, 0, 0, 0, 0, 25411, 1, 'velen SAY_VELEN_6'),
(26246, 6, 0, 'In time, the light and hope held within - will rebirth more than this mere fount of power... Mayhap, they will rebirth the soul of a nation.', 12, 0, 100, 0, 0, 0, 0, 25412, 1, 'velen SAY_VELEN_7'),
(26246, 7, 0, 'Salvation, young one. It waits for us all.', 12, 0, 100, 0, 0, 0, 0, 25414, 1, 'velen SAY_VELEN_8'),
(26246, 8, 0, 'Farewell...', 12, 0, 100, 0, 0, 0, 0, 25415, 1, 'velen SAY_VELEN_9'),
(26247, 0, 0, 'Our arrogance was unpardonable. We damned one of the most noble beings of all. We may never atone for this sin.', 12, 0, 100, 0, 0, 0, 0, 25408, 1, 'liadrin SAY_LIADRIN_1'),
(26247, 1, 0, 'Can it be?', 12, 0, 100, 0, 0, 0, 0, 25410, 1, 'liadrin SAY_LIADRIN_2'),
(26247, 2, 0, 'Blessed ancestors! I feel it... so much love... so much grace... there are... no words... impossible to describe...', 12, 0, 100, 0, 0, 0, 0, 25413, 1, 'liadrin SAY_LIADRIN_3');

-- Velen's beam reaches the core of Entropius at the epilogue
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 46818 AND `ElseGroup` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 46818, 0, 1, 31, 0, 3, 26262, 0, 0, 0, 0, '', 'Call Entropius - target The Core of Entropius');

-- Gauntlet of the ramp behind Felmyst: Commander, Deathbringers and the imp trigger (places between the known guards, estimates)
DELETE FROM `creature` WHERE `guid` BETWEEN 414800 AND 414808;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `VerifiedBuild`) VALUES
(414800, 25837, 580, 4075, 4075, 1, 0, 1, 169, 0, -1, 0, 1, 1701, 505, 86.08, 2.09, 604800, 0, 0, 227630, 0, 0, NULL, NULL, NULL, 0),
(414801, 25848, 580, 4075, 4075, 1, 0, 1, 169, 0, -1, 0, 0, 1697, 512, 85.27, 2.09, 604800, 0, 0, 1, 0, 0, NULL, NULL, NULL, 0),
(414802, 25485, 580, 4075, 4075, 1, 0, 1, 169, 0, -1, 0, 1, 1580, 533, 34.6, 5.03, 604800, 0, 0, 227630, 0, 0, NULL, NULL, NULL, 0),
(414803, 25485, 580, 4075, 4075, 1, 0, 1, 169, 0, -1, 0, 1, 1646.5, 505.5, 50.58, 2.6, 604800, 0, 0, 227630, 0, 0, NULL, NULL, NULL, 0),
(414804, 25485, 580, 4075, 4075, 1, 0, 1, 169, 0, -1, 0, 1, 1772, 498.5, 74.16, 2.2, 604800, 0, 0, 227630, 0, 0, NULL, NULL, NULL, 0),
(414805, 25485, 580, 4075, 4075, 1, 0, 1, 169, 0, -1, 0, 1, 1600, 578, 84.23, 5.13, 604800, 0, 0, 227630, 0, 0, NULL, NULL, NULL, 0),
(414806, 25485, 580, 4075, 4075, 1, 0, 1, 169, 0, -1, 0, 1, 1694, 505, 86.03, 2.09, 604800, 0, 0, 227630, 0, 0, NULL, NULL, NULL, 0),
(414807, 25485, 580, 4075, 4075, 1, 0, 1, 169, 0, -1, 0, 1, 1680, 546, 85.15, 2.28, 604800, 0, 0, 227630, 0, 0, NULL, NULL, NULL, 0),
(414808, 25837, 580, 4075, 4075, 1, 0, 1, 169, 0, -1, 0, 1, 1787, 588, 85.27, 3.7, 604800, 0, 0, 227630, 0, 0, NULL, NULL, NULL, 0);
UPDATE `creature_template` SET `ScriptName` = 'npc_sunwell_gauntlet_imp_trigger' WHERE `entry` = 25848;

-- The first fight on the ramp starts it; the last guards in front of the curtain call for help
DELETE FROM `creature_text` WHERE `CreatureID` IN (25837, 25486);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(25837, 0, 0, 'Bring forth the imps!', 14, 0, 100, 0, 0, 0, 0, 25050, 1, 'Shadowsword Commander - start of the gauntlet'),
(25486, 0, 0, 'Intruders! Do not let them into the Sanctum!', 14, 0, 100, 0, 0, 0, 0, 25482, 0, 'Shadowsword Vanquisher - on aggro in front of the curtain');
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 25486 AND `id` IN (3, 4)) OR (`entryorguid` = 25483 AND `id` = 3) OR (`entryorguid` = 25506 AND `id` = 3) OR (`entryorguid` = 25373 AND `id` = 5) OR (`entryorguid` = 25485 AND `id` = 2) OR (`entryorguid` = 25851 AND `id` IN (1, 4, 5, 6, 7)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(25486, 0, 3, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 34, 100, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadowsword Vanquisher - On Aggro - Set Instance Data 100 to 1'),
(25486, 0, 4, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadowsword Vanquisher - On Aggro - Say Line 0 (only the one in front of the curtain)'),
(25483, 0, 3, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 34, 100, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadowsword Manafiend - On Aggro - Set Instance Data 100 to 1'),
(25506, 0, 3, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 34, 100, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadowsword Lifeshaper - On Aggro - Set Instance Data 100 to 1'),
(25373, 0, 5, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 34, 100, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadowsword Soulbinder - On Aggro - Set Instance Data 100 to 1'),
(25485, 0, 2, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 34, 100, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadowsword Deathbringer - On Aggro - Set Instance Data 100 to 1'),
(25851, 0, 1, 4, 0, 0, 100, 2, 5000, 5000, 30000, 40000, 0, 11, 47287, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Volatile Fiend - In Combat - Cast ''Burning Destruction'''),
(25851, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 2200, 2200, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 'Volatile Fiend - In Combat - Create Timed Event 1'),
(25851, 0, 5, 0, 59, 0, 100, 0, 1, 0, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Volatile Fiend - On Timed Event 1 Triggered - Kill Self'),
(25851, 0, 6, 7, 34, 0, 100, 0, 16, 1, 0, 0, 0, 11, 47287, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Volatile Fiend - On Reached Foot of the Ramp - Cast ''Burning Destruction'''),
(25851, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 2200, 2200, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 'Volatile Fiend - On Reached Foot of the Ramp - Create Timed Event 1');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 5 AND `SourceEntry` = 25486 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 5, 25486, 0, 0, 31, 1, 3, 25486, 44421, 0, 0, 0, '', 'Shadowsword Vanquisher - Say Line 0 only for the guard in front of the curtain');

-- The Black Morass: 21136 is the unused twin of the Infinite Chronomancer of the waves, without experience like its heroic row 22165 (the difference gave a warning at every start)
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 64 WHERE `entry` = 21136;
