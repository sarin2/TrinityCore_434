-- High King Maulgar: "%s laughs." is an emote, he yelled the placeholder
UPDATE `creature_text` SET `Type`=16 WHERE `CreatureID`=18831 AND `GroupID`=3 AND `ID`=1;

-- Gruul the Dragonkiller: he roars when he shatters the stoned players
DELETE FROM `creature_text` WHERE `CreatureID`=19044 AND `GroupID`=6;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(19044, 6, 0, '%s roars!', 16, 0, 100, 0, 0, 0, 0, 14029, 0, 'gruul EMOTE_ROAR');

-- Doom Lord Kazzak: his line for every killed player
DELETE FROM `creature_text` WHERE `CreatureID`=18728 AND `GroupID`=7;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(18728, 7, 0, 'Your own strength feeds me, $n!', 14, 0, 100, 0, 0, 0, 0, 8461, 0, 'kazzak SAY_CAPTURE_SOUL');

-- Lair Brute and Gronn-Priest: call for aid when they are near death
DELETE FROM `creature_text` WHERE `CreatureID` IN (19389, 21350) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(19389, 0, 0, '%s lets out a massive roar, calling for aid!', 16, 0, 100, 0, 0, 0, 0, 2441, 0, 'Lair Brute - call for aid'),
(21350, 0, 0, '%s lets out a massive roar, calling for aid!', 16, 0, 100, 0, 0, 0, 0, 2441, 0, 'Gronn-Priest - call for aid');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=19389 AND `id` IN (3, 4)) OR (`entryorguid`=21350 AND `id` IN (3, 4)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(19389, 0, 3, 4, 2, 0, 100, 1, 0, 15, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Lair Brute - Between 0-15% Health - Say Line 0 (No Repeat)'),
(19389, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 39, 20, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Lair Brute - Linked - Call For Help'),
(21350, 0, 3, 4, 2, 0, 100, 1, 0, 15, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gronn-Priest - Between 0-15% Health - Say Line 0 (No Repeat)'),
(21350, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 39, 20, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gronn-Priest - Linked - Call For Help');

-- Lair Brute: Charge needs a distance of 8 to 25 yards, a random target was often too close
UPDATE `smart_scripts` SET `target_type`=28, `target_param1`=25, `target_param2`=1, `target_param3`=1, `comment`='Lair Brute - In Combat - Cast ''Charge'' (farthest player within 25 yards)' WHERE `entryorguid`=19389 AND `source_type`=0 AND `id`=1 AND `link`=0;

-- Doomwalker: Overrun forgets the threat (script effect of 32637)
DELETE FROM `spell_script_names` WHERE `spell_id`=32637 AND `ScriptName`='spell_doomwalker_overrun';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(32637, 'spell_doomwalker_overrun');

-- Doomwalker: walks his path before the gates of the Black Temple, it was already linked in creature_addon
UPDATE `creature` SET `MovementType`=2 WHERE `guid`=84633 AND `id`=17711;
