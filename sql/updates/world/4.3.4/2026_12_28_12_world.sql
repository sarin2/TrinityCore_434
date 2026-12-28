-- The Battle for Mount Hyjal: lines, conversations, skeletons and soul charges like the original
-- Archimonde Channel Target: stays at the World Tree. It had the path of a creature on another map and walked away as soon as its grid was loaded
UPDATE `creature` SET `MovementType`=0 WHERE `guid`=6747;
UPDATE `creature_addon` SET `waypointPathId`=0 WHERE `guid`=6747;

-- Soul Charge: only Archimonde himself takes the souls away
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_archimonde_soul_charge';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(32045, 'spell_archimonde_soul_charge'),
(32051, 'spell_archimonde_soul_charge'),
(32052, 'spell_archimonde_soul_charge');

-- Doomfire: the burn does damage until it goes out
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_archimonde_doomfire';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(31944, 'spell_archimonde_doomfire');

-- Lady Jaina Proudmoore, Thrall: come back together with the defenders of their base
UPDATE `creature` SET `spawntimesecs`=300 WHERE `guid` IN (48419, 52942);

-- Lady Jaina Proudmoore, Thrall: the lines of the retreat
DELETE FROM `creature_text` WHERE (`CreatureID`=17772 AND `GroupID` IN (7, 8)) OR (`CreatureID`=17852 AND `GroupID`=7);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17772, 7, 0, '%s begins channelling a massive teleport spell. ', 16, 0, 100, 0, 0, 0, 0, 15310, 0, 'jaina hyjal TELEPORT'),
(17772, 8, 0, 'Lord Thrall, it is time to go!', 12, 0, 100, 0, 0, 0, 0, 15311, 0, 'jaina hyjal HURRY'),
(17852, 7, 0, '%s nods at Lady Jaina Proudmoore.', 16, 0, 100, 0, 0, 0, 0, 15313, 0, 'thrall hyjal TELEPORT');

-- Rage Winterchill: third line for a killed enemy
DELETE FROM `creature_text` WHERE `CreatureID`=17767 AND `GroupID`=1 AND `ID`=2;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17767, 1, 2, 'Your world is ours now!', 14, 0, 100, 0, 0, 11056, 0, 18227, 0, 'Rage Winterchill - SAY_ONSLAY3');

-- Archimonde: the sound that belongs to this Air Burst line
UPDATE `creature_text` SET `Sound`=11043 WHERE `CreatureID`=17968 AND `GroupID`=3 AND `ID`=0;

-- Shadowy Necromancer and the defenders of both bases: lines of the battle (chance of 20 %, estimate)
DELETE FROM `creature_text` WHERE `CreatureID` IN (17899, 17919, 17920, 17921, 17932, 17933, 17934);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17899, 0, 0, 'Rise, my soldiers, and march for me!', 12, 0, 100, 0, 0, 0, 0, 18445, 0, 'Shadowy Necromancer - SAY_RAISE 1'),
(17899, 1, 0, 'You will... ultimately fail.', 12, 0, 100, 0, 0, 0, 0, 18446, 0, 'Shadowy Necromancer - SAY_DEATH 1'),
(17899, 1, 1, 'My life... to the master.', 12, 0, 100, 0, 0, 0, 0, 18447, 0, 'Shadowy Necromancer - SAY_DEATH 2'),
(17899, 1, 2, 'A pleasure... to serve the master.', 12, 0, 100, 0, 0, 0, 0, 18448, 0, 'Shadowy Necromancer - SAY_DEATH 3'),
(17899, 2, 0, 'One less enemy of the master!', 12, 0, 100, 0, 0, 0, 0, 18449, 0, 'Shadowy Necromancer - SAY_SLAY 1'),
(17899, 2, 1, 'Lambs for the slaughter!', 12, 0, 100, 0, 0, 0, 0, 18450, 0, 'Shadowy Necromancer - SAY_SLAY 2'),
(17919, 0, 0, 'Let these monsters taste cold steel!', 12, 0, 100, 0, 0, 0, 0, 18456, 0, 'Alliance Footman - SAY_AGGRO 1'),
(17919, 0, 1, 'Back, hold them back!', 12, 0, 100, 0, 0, 0, 0, 18457, 0, 'Alliance Footman - SAY_AGGRO 2'),
(17919, 1, 0, 'Agghh!', 12, 0, 100, 0, 0, 0, 0, 18458, 0, 'Alliance Footman - SAY_DEATH 1'),
(17919, 1, 1, 'I... can''t....', 12, 0, 100, 0, 0, 0, 0, 18459, 0, 'Alliance Footman - SAY_DEATH 2'),
(17919, 2, 0, 'Back to the void with you!', 12, 0, 100, 0, 0, 0, 0, 18460, 0, 'Alliance Footman - SAY_SLAY 1'),
(17919, 2, 1, 'One less demon to contend with!', 12, 0, 100, 0, 0, 0, 0, 18461, 0, 'Alliance Footman - SAY_SLAY 2'),
(17920, 0, 0, 'For Lordaeron! For victory!', 12, 0, 100, 0, 0, 0, 0, 18462, 0, 'Alliance Knight - SAY_AGGRO 1'),
(17920, 0, 1, 'Rout these demons!', 12, 0, 100, 0, 0, 0, 0, 18463, 0, 'Alliance Knight - SAY_AGGRO 2'),
(17920, 1, 0, 'Good will... prevail.', 12, 0, 100, 0, 0, 0, 0, 18464, 0, 'Alliance Knight - SAY_DEATH 1'),
(17920, 1, 1, 'Light receive me!', 12, 0, 100, 0, 0, 0, 0, 18465, 0, 'Alliance Knight - SAY_DEATH 2'),
(17920, 2, 0, 'For the Light!', 12, 0, 100, 0, 0, 0, 0, 18466, 0, 'Alliance Knight - SAY_SLAY 1'),
(17920, 2, 1, 'Justice is served!', 12, 0, 100, 0, 0, 0, 0, 18467, 0, 'Alliance Knight - SAY_SLAY 2'),
(17921, 0, 0, 'I''m itchin'' to shoot somethin''!', 12, 0, 100, 0, 0, 0, 0, 18468, 0, 'Alliance Rifleman - SAY_AGGRO 1'),
(17921, 0, 1, 'Blow ''em away!', 12, 0, 100, 0, 0, 0, 0, 18469, 0, 'Alliance Rifleman - SAY_AGGRO 2'),
(17921, 1, 0, 'Carry on the fight!', 12, 0, 100, 0, 0, 0, 0, 18470, 0, 'Alliance Rifleman - SAY_DEATH 1'),
(17921, 1, 1, 'For... Khaz... Modan!', 12, 0, 100, 0, 0, 0, 0, 18471, 0, 'Alliance Rifleman - SAY_DEATH 2'),
(17921, 2, 0, 'Take that, ya freakish git!', 12, 0, 100, 0, 0, 0, 0, 18472, 0, 'Alliance Rifleman - SAY_SLAY 1'),
(17921, 2, 1, 'That''s what I''m talkin'' about!', 12, 0, 100, 0, 0, 0, 0, 18473, 0, 'Alliance Rifleman - SAY_SLAY 2'),
(17932, 0, 0, 'Have at them! Lok-Tar!', 12, 0, 100, 0, 0, 0, 0, 18485, 0, 'Horde Grunt - SAY_AGGRO 1'),
(17932, 0, 1, 'Destroy them all!', 12, 0, 100, 0, 0, 0, 0, 18486, 0, 'Horde Grunt - SAY_AGGRO 2'),
(17932, 1, 0, 'Keep... fighting!', 12, 0, 100, 0, 0, 0, 0, 18487, 0, 'Horde Grunt - SAY_DEATH 1'),
(17932, 1, 1, 'Spill their... blood!', 12, 0, 100, 0, 0, 0, 0, 18488, 0, 'Horde Grunt - SAY_DEATH 2'),
(17932, 2, 0, 'Demon filth!', 12, 0, 100, 0, 0, 0, 0, 18489, 0, 'Horde Grunt - SAY_SLAY 1'),
(17932, 2, 1, 'Another one down!', 12, 0, 100, 0, 0, 0, 0, 18490, 0, 'Horde Grunt - SAY_SLAY 2'),
(17933, 0, 0, 'For the Earth Mother!', 12, 0, 100, 0, 0, 0, 0, 18493, 0, 'Tauren Warrior - SAY_AGGRO 1'),
(17933, 0, 1, 'Crush them!', 12, 0, 100, 0, 0, 0, 0, 18494, 0, 'Tauren Warrior - SAY_AGGRO 2'),
(17933, 1, 0, 'I return... to the earth.', 12, 0, 100, 0, 0, 0, 0, 18495, 0, 'Tauren Warrior - SAY_DEATH 1'),
(17933, 1, 1, 'My spirit... goes on.', 12, 0, 100, 0, 0, 0, 0, 18496, 0, 'Tauren Warrior - SAY_DEATH 2'),
(17933, 2, 0, 'Balance must be restored!', 12, 0, 100, 0, 0, 0, 0, 18497, 0, 'Tauren Warrior - SAY_SLAY 1'),
(17933, 2, 1, 'This world is not for you!', 12, 0, 100, 0, 0, 0, 0, 18498, 0, 'Tauren Warrior - SAY_SLAY 2'),
(17934, 0, 0, 'Take their heads!', 12, 0, 100, 0, 0, 0, 0, 18499, 0, 'Horde Headhunter - SAY_AGGRO 1'),
(17934, 0, 1, 'We kill ''em good, mon.', 12, 0, 100, 0, 0, 0, 0, 18500, 0, 'Horde Headhunter - SAY_AGGRO 2'),
(17934, 1, 0, 'Dis no good....', 12, 0, 100, 0, 0, 0, 0, 18501, 0, 'Horde Headhunter - SAY_DEATH 1'),
(17934, 1, 1, 'It all over... now.', 12, 0, 100, 0, 0, 0, 0, 18502, 0, 'Horde Headhunter - SAY_DEATH 2'),
(17934, 2, 0, 'You stay dead.', 12, 0, 100, 0, 0, 0, 0, 18503, 0, 'Horde Headhunter - SAY_SLAY 1'),
(17934, 2, 1, 'Da Legion gonna pay.', 12, 0, 100, 0, 0, 0, 0, 18504, 0, 'Horde Headhunter - SAY_SLAY 2');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=17934;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (17919, 17920, 17932, 17933, 17934) AND `id` IN (10, 11, 12);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(17919, 0, 10, 0, 4, 0, 20, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Footman - On Aggro - Say Line 0'),
(17919, 0, 11, 0, 6, 0, 20, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Footman - On Just Died - Say Line 1'),
(17919, 0, 12, 0, 5, 0, 20, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Footman - On Killed Unit - Say Line 2'),
(17920, 0, 10, 0, 4, 0, 20, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Knight - On Aggro - Say Line 0'),
(17920, 0, 11, 0, 6, 0, 20, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Knight - On Just Died - Say Line 1'),
(17920, 0, 12, 0, 5, 0, 20, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Knight - On Killed Unit - Say Line 2'),
(17932, 0, 10, 0, 4, 0, 20, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Grunt - On Aggro - Say Line 0'),
(17932, 0, 11, 0, 6, 0, 20, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Grunt - On Just Died - Say Line 1'),
(17932, 0, 12, 0, 5, 0, 20, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Grunt - On Killed Unit - Say Line 2'),
(17933, 0, 10, 0, 4, 0, 20, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tauren Warrior - On Aggro - Say Line 0'),
(17933, 0, 11, 0, 6, 0, 20, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tauren Warrior - On Just Died - Say Line 1'),
(17933, 0, 12, 0, 5, 0, 20, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tauren Warrior - On Killed Unit - Say Line 2'),
(17934, 0, 10, 0, 4, 0, 20, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Headhunter - On Aggro - Say Line 0'),
(17934, 0, 11, 0, 6, 0, 20, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Headhunter - On Just Died - Say Line 1'),
(17934, 0, 12, 0, 5, 0, 20, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Headhunter - On Killed Unit - Say Line 2');

-- Raise Dead: the skeletons rise from the nearest corpse
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (31617, 31624, 31625);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 7, 31617, 0, 0, 31, 0, 3, 0, 0, 0, 0, 0, '', 'Raise Dead - target is a creature'),
(13, 7, 31617, 0, 0, 36, 0, 0, 0, 0, 1, 0, 0, '', 'Raise Dead - target is dead'),
(13, 7, 31624, 0, 0, 31, 0, 3, 0, 0, 0, 0, 0, '', 'Raise Dead - target is a creature'),
(13, 7, 31624, 0, 0, 36, 0, 0, 0, 0, 1, 0, 0, '', 'Raise Dead - target is dead'),
(13, 7, 31625, 0, 0, 31, 0, 3, 0, 0, 0, 0, 0, '', 'Raise Dead - target is a creature'),
(13, 7, 31625, 0, 0, 36, 0, 0, 0, 0, 1, 0, 0, '', 'Raise Dead - target is dead');

-- The casters of both bases: lines of the battle (chance of 20 %, estimate)
DELETE FROM `creature_text` WHERE `CreatureID` IN (17922, 17928, 17935, 17936);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17922, 0, 0, 'I think a change is in order....', 12, 0, 100, 0, 0, 0, 0, 18474, 0, 'Alliance Sorceress - SAY_AGGRO 1'),
(17922, 0, 1, 'You could use a makeover.', 12, 0, 100, 0, 0, 0, 0, 18475, 0, 'Alliance Sorceress - SAY_AGGRO 2'),
(17922, 1, 0, 'Not... my best... day.', 12, 0, 100, 0, 0, 0, 0, 18476, 0, 'Alliance Sorceress - SAY_DEATH 1'),
(17922, 1, 1, 'Res...?', 12, 0, 100, 0, 0, 0, 0, 18477, 0, 'Alliance Sorceress - SAY_DEATH 2'),
(17922, 2, 0, 'Next!', 12, 0, 100, 0, 0, 0, 0, 18478, 0, 'Alliance Sorceress - SAY_SLAY 1'),
(17928, 1, 0, 'For... Quel''Thalas.', 12, 0, 100, 0, 0, 0, 0, 18480, 0, 'Alliance Priest - SAY_DEATH 1'),
(17928, 1, 1, 'Stay... the course.', 12, 0, 100, 0, 0, 0, 0, 18481, 0, 'Alliance Priest - SAY_DEATH 2'),
(17928, 2, 0, 'Vengeance is ours!', 12, 0, 100, 0, 0, 0, 0, 18482, 0, 'Alliance Priest - SAY_SLAY 1'),
(17935, 1, 0, 'Bad mojo.', 12, 0, 100, 0, 0, 0, 0, 18506, 0, 'Horde Witch Doctor - SAY_DEATH 1'),
(17935, 1, 1, 'I no gonna make it....', 12, 0, 100, 0, 0, 0, 0, 18507, 0, 'Horde Witch Doctor - SAY_DEATH 2'),
(17935, 2, 0, 'It all over for you, mon.', 12, 0, 100, 0, 0, 0, 0, 18505, 0, 'Horde Witch Doctor - SAY_SLAY 1'),
(17936, 1, 0, 'My spirit will fight on.', 12, 0, 100, 0, 0, 0, 0, 18509, 0, 'Horde Shaman - SAY_DEATH 1'),
(17936, 1, 1, 'I am one... with all.', 12, 0, 100, 0, 0, 0, 0, 18510, 0, 'Horde Shaman - SAY_DEATH 2'),
(17936, 2, 0, 'The spirits condemn you!', 12, 0, 100, 0, 0, 0, 0, 18508, 0, 'Horde Shaman - SAY_SLAY 1');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (17922, 17928, 17935, 17936) AND `id` IN (10, 11, 12);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(17922, 0, 10, 0, 4, 0, 20, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Sorceress - On Aggro - Say Line 0'),
(17922, 0, 11, 0, 6, 0, 20, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Sorceress - On Just Died - Say Line 1'),
(17922, 0, 12, 0, 5, 0, 20, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Sorceress - On Killed Unit - Say Line 2'),
(17928, 0, 11, 0, 6, 0, 20, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Priest - On Just Died - Say Line 1'),
(17928, 0, 12, 0, 5, 0, 20, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Alliance Priest - On Killed Unit - Say Line 2'),
(17935, 0, 11, 0, 6, 0, 20, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Witch Doctor - On Just Died - Say Line 1'),
(17935, 0, 12, 0, 5, 0, 20, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Witch Doctor - On Killed Unit - Say Line 2'),
(17936, 0, 11, 0, 6, 0, 20, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Shaman - On Just Died - Say Line 1'),
(17936, 0, 12, 0, 5, 0, 20, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Horde Shaman - On Killed Unit - Say Line 2');
