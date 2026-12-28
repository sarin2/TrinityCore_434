-- Mount Hyjal: helpers for four quests (25310, 25550, 25555, 25776) and the missing phases of the Gates of Sothann and the Seat of the Chosen
-- Sethria (41255, quest 25776): she fights with her own skills, becomes a dragon at 66 % and the signal rocket calls the druids. The transformation belongs to the fight and is no permanent aura.
-- The damage follows the reports of the time (600 to 1000 for a hit on cloth).
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_mh_sethria', `DamageModifier`=0.45, `flags_extra`=`flags_extra`|0x200000 WHERE `entry`=41255;
UPDATE `creature_template` SET `KillCredit1`=41255, `DamageModifier`=0.45, `flags_extra`=`flags_extra`|0x200000, `StaticFlags`=`StaticFlags`&~0x8 WHERE `entry`=41261;
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=41255;
UPDATE `creature_addon` SET `auras`='' WHERE `guid`=386918 AND `auras`='77355';
DELETE FROM `creature_text` WHERE `CreatureID` IN (41255, 41261, 41287, 40814, 40955);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41255, 0, 0, 'You are little more than insects! When I am done with you, I will burn your shrine to the ground!', 14, 0, 100, 0, 0, 21682, 0, 41209, 0, 'Sethria - Becomes a dragon'),
(41255, 1, 0, 'You buy time... but not your lives... my hatchery remains...', 14, 0, 100, 0, 0, 21683, 0, 41210, 0, 'Sethria - Death'),
(41261, 0, 0, 'You are little more than insects! When I am done with you, I will burn your shrine to the ground!', 14, 0, 100, 0, 0, 21682, 0, 41209, 0, 'Sethria - Becomes a dragon'),
(41261, 1, 0, 'You buy time... but not your lives... my hatchery remains...', 14, 0, 100, 0, 0, 21683, 0, 41210, 0, 'Sethria - Death'),
(41287, 0, 0, 'We''re coming, $n! Keep her occupied while we loop around for an attack.', 12, 0, 100, 0, 0, 0, 0, 41211, 1, 'Druid of the Talon - Signal rocket seen'),
(40814, 0, 0, 'Feel the fury of Ragnaros!', 14, 0, 100, 0, 0, 0, 0, 40894, 0, 'Azralon the Gatekeeper - Half of the health'),
(40955, 0, 0, 'You know nothing of fury, worm!', 14, 0, 100, 0, 0, 19638, 0, 40892, 0, 'Goldrinn - Arrives'),
(40955, 1, 0, 'Let this be a lesson to those who would defile Hyjal.', 12, 0, 100, 0, 0, 19639, 0, 40891, 0, 'Goldrinn - Azralon defeated');

-- The druids are storm crows from the start (their model), they do not change their shape on the way
DELETE FROM `smart_scripts` WHERE `entryorguid`=41287 AND `source_type`=0 AND `id`=1;

-- Twilight Fissure (41942) of Sethria and of the Twilight Encroachers: explodes after five seconds
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_mh_twilight_fissure', `unit_flags`=`unit_flags`|0x2000000 WHERE `entry`=41942;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41942 AND `source_type`=0;

-- Azralon the Gatekeeper (40814, quest 25555): the horn calls the druids and, at half of his health, Goldrinn.
-- His cleave did 6000 to 7000 damage, twice as much here.
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_mh_azralon', `DamageModifier`=0.6, `flags_extra`=`flags_extra`|0x200000 WHERE `entry`=40814;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_mh_goldrinn' WHERE `entry`=40955;
DELETE FROM `smart_scripts` WHERE `entryorguid`=40814 AND `source_type`=0;

-- King Moltron (40998, quest 25550) and Tortolla (40999), who comes when the drums are used. Both hit as hard as reported (4100 to 5800 on the turtle, 5200 to 7300 on the king).
UPDATE `creature_template` SET `DamageModifier`=1.95, `flags_extra`=`flags_extra`|0x200000 WHERE `entry`=40998;
UPDATE `creature_template` SET `AIName`='SmartAI', `unit_flags`=`unit_flags`&~0x200, `DamageModifier`=2.45 WHERE `entry`=40999;
DELETE FROM `smart_scripts` WHERE `entryorguid`=40998 AND `source_type`=0 AND `id`=1;
DELETE FROM `smart_scripts` WHERE `entryorguid`=40999 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(40998, 0, 1, 0, 8, 0, 100, 0, 76607, 0, 5000, 5000, 12, 40999, 4, 15000, 0, 0, 0, 8, 0, 0, 0, 3822, -2784, 998.4, 0.65, 'King Moltron - On Spellhit ''Drums of the Turtle God'' - Summon Creature ''Tortolla'''),
(40999, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 40998, 100, 0, 0, 0, 0, 0, 'Tortolla - Just Summoned - Start Attacking King Moltron'),
(40999, 0, 1, 0, 0, 0, 100, 0, 3000, 5000, 9000, 12000, 11, 80604, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Tortolla - In Combat - Cast ''Crushing Bite'''),
(40999, 0, 2, 0, 9, 0, 100, 0, 0, 10, 12000, 16000, 11, 80605, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Tortolla - Within 0-10 Range - Cast ''Headbutt''');

-- Garnoth, Fist of the Legion (39726, quest 25310): whoever takes the power of the flame draws his attention
DELETE FROM `smart_scripts` WHERE `entryorguid`=39726 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39726, 0, 1, 0, 8, 0, 100, 0, 75554, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Garnoth, Fist of the Legion - On Spellhit ''Flame Ascendancy'' - Start Attacking');

-- Targets of the four quest items and of the transformation
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (75554, 76421, 76607, 77346, 77355);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=75557;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=40998 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 2, 75554, 0, 0, 31, 0, 3, 39726, 0, 0, 0, 0, '', 'Flame Ascendancy - Target Garnoth, Fist of the Legion'),
(13, 2, 75554, 0, 0, 36, 0, 0, 0, 0, 0, 0, 0, '', 'Flame Ascendancy - Target is alive'),
(13, 2, 76421, 0, 0, 31, 0, 3, 40814, 0, 0, 0, 0, '', 'Horn of Cenarius - Target Azralon the Gatekeeper'),
(13, 2, 76421, 0, 0, 36, 0, 0, 0, 0, 0, 0, 0, '', 'Horn of Cenarius - Target is alive'),
(13, 2, 76607, 0, 0, 31, 0, 3, 40998, 0, 0, 0, 0, '', 'Drums of the Turtle God - Target King Moltron'),
(13, 2, 76607, 0, 0, 36, 0, 0, 0, 0, 0, 0, 0, '', 'Drums of the Turtle God - Target is alive'),
(13, 1, 77346, 0, 0, 31, 0, 3, 41261, 0, 0, 0, 0, '', 'Signal Rocket - Target Sethria in the dragon form'),
(13, 1, 77346, 0, 0, 36, 0, 0, 0, 0, 0, 0, 0, '', 'Signal Rocket - Target is alive'),
(13, 2, 77355, 0, 0, 32, 0, 16, 0, 0, 0, 0, 0, '', 'Dragon Transform - Throws players back'),
(17, 0, 75557, 0, 0, 31, 1, 3, 39726, 0, 0, 0, 0, '', 'Ascendant Strike - Only on Garnoth, Fist of the Legion'),
(22, 2, 40998, 0, 0, 29, 1, 40999, 100, 0, 1, 0, 0, '', 'King Moltron - Summon Tortolla only when he is not there yet');

-- Gates of Sothann (4998) and Seat of the Chosen (4995): both areas had no phases, so Garnoth (quest 25310), Gromm'ko (quest 25496) and everything else of phase 170 and 171 vanished for whoever entered them.
-- 170: Burning Legion, until Twilight Riot (25531) is rewarded. 172: Ysera opens the portal, from the end of Twilight Riot to the end of Slash and Burn (25608). 173: the outpost of the Guardians of Hyjal, after Slash and Burn.
DELETE FROM `phase_area` WHERE `AreaId` IN (4995, 4998);
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(4995, 169, 'Mount Hyjal - Seat of the Chosen - Default phase'),
(4995, 170, 'Mount Hyjal - Seat of the Chosen - Phase 170 until Twilight Riot is rewarded'),
(4995, 171, 'Mount Hyjal - Seat of the Chosen - Phase 171 after Twilight Riot'),
(4998, 169, 'Mount Hyjal - Gates of Sothann - Default phase'),
(4998, 170, 'Mount Hyjal - Gates of Sothann - Phase 170 until Twilight Riot is rewarded'),
(4998, 171, 'Mount Hyjal - Gates of Sothann - Phase 171 after Twilight Riot'),
(4998, 172, 'Mount Hyjal - Gates of Sothann - Phase 172 from Twilight Riot to Slash and Burn'),
(4998, 173, 'Mount Hyjal - Gates of Sothann - Phase 173 after Slash and Burn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry` IN (4995, 4998);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(26, 170, 4995, 0, 0, 47, 0, 25531, 11, 0, 0, 0, 0, '', 'Phase 170 in area 4995 if quest 25531 is not rewarded'),
(26, 171, 4995, 0, 0, 47, 0, 25531, 64, 0, 0, 0, 0, '', 'Phase 171 in area 4995 if quest 25531 is rewarded'),
(26, 170, 4998, 0, 0, 47, 0, 25531, 11, 0, 0, 0, 0, '', 'Phase 170 in area 4998 if quest 25531 is not rewarded'),
(26, 171, 4998, 0, 0, 47, 0, 25531, 64, 0, 0, 0, 0, '', 'Phase 171 in area 4998 if quest 25531 is rewarded'),
(26, 172, 4998, 0, 0, 47, 0, 25531, 66, 0, 0, 0, 0, '', 'Phase 172 in area 4998 if quest 25531 is complete or rewarded AND'),
(26, 172, 4998, 0, 0, 47, 0, 25608, 66, 0, 1, 0, 0, '', 'Phase 172 in area 4998 if quest 25608 is not complete or rewarded'),
(26, 173, 4998, 0, 0, 47, 0, 25608, 66, 0, 0, 0, 0, '', 'Phase 173 in area 4998 if quest 25608 is complete or rewarded');
-- Ysera, Jarod, the presence of Cenarius, the trigger of the portal and two drakes
UPDATE `creature` SET `PhaseId`=172 WHERE `guid` IN (388777, 388883, 388884, 388885, 388886, 388887) AND `id` IN (40931, 40772, 41026, 40928, 40934) AND `PhaseId`=170;
-- The outpost
UPDATE `creature` SET `PhaseId`=173 WHERE `map`=1 AND `areaId`=4998 AND `id` IN (38952, 40772, 40773, 40816, 43549, 43554, 43555, 40780) AND `PhaseId` IN (169, 171);
-- Gromm'ko, the Butcher and High Cultist Azennios stood twice at the same place
DELETE FROM `creature_addon` WHERE `guid` IN (388715, 388716, 388718);
DELETE FROM `creature` WHERE `guid` IN (388715, 388716, 388718) AND `id` IN (40409, 40412, 40491);
-- Both quests of the outpost belong behind Slash and Burn
UPDATE `quest_template_addon` SET `PrevQuestID`=25608 WHERE `ID` IN (25554, 25644) AND `PrevQuestID`=0;
