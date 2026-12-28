-- Dragon Soul: Black Blood of the Earth, Dark Globule, arrival of Hagara, crystals and speeches (belongs to the changes in CavernsOfTime/DragonSoul)

-- Morchok: the blood which covers the ground during the Black Blood of the Earth
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_morchok_black_blood_splash';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(103180, 'spell_morchok_black_blood_splash');

-- Yor'sahj: the Dark Globule around the arena calls Forgotten Ones
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_yorsahj_dark_globule' WHERE `entry`=57382;

-- Hagara: the Focusing Iris in the middle of the platform calls her, she comes out of the portal opposite to the entrance
UPDATE `gameobject_template` SET `ScriptName`='go_hagara_the_focusing_iris' WHERE `entry`=210132;
UPDATE `creature` SET `position_x`=13539.5, `position_y`=13612, `position_z`=131.5, `orientation`=0 WHERE `guid`=409600 AND `id`=57924;

-- she speaks on the Hover Disk after the last wave
DELETE FROM `creature_text` WHERE (`CreatureID`=57926 AND `GroupID`=4) OR (`CreatureID`=55689 AND `GroupID`=0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(57926, 4, 0, 'Swagger all you like; you pups don''t stand a chance. Flee now, while you can.', 14, 0, 100, 0, 0, 26251, 0, 55646, 0, 'Hagara the Stormbinder - trash, all waves defeated');

-- the cries of the Feedback belong to the last crystal and to the last conductor only
DELETE FROM `creature_text` WHERE `CreatureID`=55689 AND ((`GroupID`=6 AND `ID`=3) OR (`GroupID`=8 AND `ID`=3) OR `GroupID` IN (12, 13));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55689, 12, 0, 'Aughhhh!', 14, 0, 100, 0, 0, 26238, 0, 55664, 0, 'Hagara the Stormbinder - Feedback, last crystal destroyed'),
(55689, 13, 0, 'Impossible!', 14, 0, 100, 0, 0, 26231, 0, 55671, 0, 'Hagara the Stormbinder - Feedback, last conductor overloaded');

-- Creatures of the other difficulties do not use the helper models (infernals and invisible stalkers) which the normal difficulty never shows, e.g. the Frozen Binding Crystals
UPDATE `creature_template_model` SET `Probability`=0 WHERE `Idx`=0 AND `CreatureID` IN (
20166,20167,21584,21786,25557,25558,30522,30757,30771,30777,30805,30808,31461,31462,31550,31874,31875,31878,33352,33353,33395,33402,33942,34131,34153,34174,34189,34228,34649,35278,
35279,35280,37564,37610,37634,40670,40671,40672,40673,40674,40675,49973,49979,49985,50187,50188,50189,50379,52522,53358,53359,53719,53720,53721,53722,54051,54564,57295,57813,57832,
57833,57884,57885,57886,57887,57888,57889,58862,58863,58864);
UPDATE `creature_template_model` SET `Probability`=0 WHERE `Idx`=1 AND `CreatureID` IN (
20308,21625,31458,31628,33906,33907,34110,37564,38128,38129,38641,38699,38700,38701,38702,38773,38774,38775,38776,38777,57295,57437,57438,57439,57698,57813,57832,57833,57845,57846,
57866,57868,57870);
