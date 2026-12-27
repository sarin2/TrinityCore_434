-- Pit of Saron: lines of the opening, of the freed slaves and of the attack of Sindragosa
DELETE FROM `creature_text` WHERE (`CreatureID` = 36794 AND `GroupID` BETWEEN 4 AND 7) OR (`CreatureID` = 36993 AND `GroupID` BETWEEN 6 AND 10) OR (`CreatureID` = 36990 AND `GroupID` BETWEEN 5 AND 8) OR (`CreatureID` = 37592 AND `GroupID` = 3) OR `CreatureID` IN (37591, 37580, 37581, 38188, 38189, 36888);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT t.`c`, t.`g`, 0, IF(b.`Text` <> '', b.`Text`, b.`Text1`), t.`ty`, 0, 100, t.`e`, 0, b.`SoundEntriesID`, 0, b.`ID`, t.`r`, t.`cm`
FROM (
          SELECT 36794 AS `c`, 4 AS `g`, 37093 AS `b`, 14 AS `ty`, 0 AS `e`, 0 AS `r`, 'Scourgelord Tyrannus - Opening' AS `cm`
UNION ALL SELECT 36794, 5, 37094, 14, 0, 0, 'Scourgelord Tyrannus - Opening'
UNION ALL SELECT 36794, 6, 37095, 14, 0, 0, 'Scourgelord Tyrannus - Opening'
UNION ALL SELECT 36794, 7, 37096, 14, 0, 0, 'Scourgelord Tyrannus - Opening'
UNION ALL SELECT 36993, 6, 37087, 14, 5, 0, 'Lady Jaina Proudmoore - Opening'
UNION ALL SELECT 36993, 7, 37088, 14, 5, 0, 'Lady Jaina Proudmoore - Opening'
UNION ALL SELECT 36993, 8, 37089, 14, 1, 0, 'Lady Jaina Proudmoore - Opening'
UNION ALL SELECT 36993, 9, 37090, 12, 1, 0, 'Lady Jaina Proudmoore - Opening'
UNION ALL SELECT 36993, 10, 37091, 12, 1, 0, 'Lady Jaina Proudmoore - Opening'
UNION ALL SELECT 36990, 5, 37392, 14, 5, 0, 'Lady Sylvanas Windrunner - Opening'
UNION ALL SELECT 36990, 6, 37393, 14, 1, 0, 'Lady Sylvanas Windrunner - Opening'
UNION ALL SELECT 36990, 7, 37394, 12, 1, 0, 'Lady Sylvanas Windrunner - Opening'
UNION ALL SELECT 36990, 8, 37395, 12, 0, 0, 'Lady Sylvanas Windrunner - Opening'
UNION ALL SELECT 37591, 3, 37178, 14, 0, 0, 'Martin Victus - Death of Garfrost'
UNION ALL SELECT 37592, 3, 37178, 14, 0, 0, 'Gorkun Ironskull - Death of Garfrost'
UNION ALL SELECT 36888, 0, 36718, 14, 0, 0, 'Rescued Alliance Slave - On the way to the ramp'
UNION ALL SELECT 37580, 0, 37232, 14, 0, 0, 'Martin Victus - Speech of Tyrannus'
UNION ALL SELECT 37580, 1, 37320, 14, 0, 0, 'Martin Victus - Death of Tyrannus'
UNION ALL SELECT 37580, 2, 37321, 14, 0, 0, 'Martin Victus - Death of Tyrannus'
UNION ALL SELECT 37581, 0, 37232, 14, 0, 0, 'Gorkun Ironskull - Speech of Tyrannus'
UNION ALL SELECT 37581, 1, 37320, 14, 0, 0, 'Gorkun Ironskull - Death of Tyrannus'
UNION ALL SELECT 37581, 2, 37321, 14, 0, 0, 'Gorkun Ironskull - Death of Tyrannus'
UNION ALL SELECT 38188, 0, 37479, 14, 0, 0, 'Lady Jaina Proudmoore - Attack of Sindragosa'
UNION ALL SELECT 38188, 1, 37478, 12, 0, 0, 'Lady Jaina Proudmoore - After Sindragosa'
UNION ALL SELECT 38188, 2, 37480, 12, 0, 0, 'Lady Jaina Proudmoore - After Sindragosa'
UNION ALL SELECT 38189, 0, 37540, 14, 0, 0, 'Lady Sylvanas Windrunner - Attack of Sindragosa'
UNION ALL SELECT 38189, 1, 37541, 12, 0, 0, 'Lady Sylvanas Windrunner - After Sindragosa'
) t JOIN `broadcast_text` b ON b.`ID` = t.`b`;
-- Gorkun Ironskull 37592 only ever stands at the forge, his other lines belong to 37581; his answer has a voice
UPDATE `creature_text` SET `Sound` = 17150 WHERE `CreatureID` IN (37580, 37581) AND `GroupID` = 0;

-- Tyrannus is heard everywhere in the pit, he is far away from the forge and from the ramp
UPDATE `creature_text` SET `TextRange` = 3 WHERE `CreatureID` = 36658 AND `GroupID` IN (0, 3, 4);

-- The champions of the opening come through the portal, only the mages wait at the side of their leader
DELETE FROM `creature` WHERE `guid` IN (201804, 201841, 201882, 201911, 201948, 201961, 202001, 202077, 202180, 201803, 201863, 201989) AND `id` IN (37584, 37587) AND `map` = 658;
UPDATE `creature` SET `ScriptName` = 'npc_pos_opening_leader' WHERE `guid` = 201886 AND `id` = 36990;
UPDATE `creature_template` SET `ScriptName` = 'npc_pos_outro_leader' WHERE `entry` IN (38188, 38189);

-- The first Deathbringer on the ramp calls her helpers herself, the troop at the ice wall is sent by Tyrannus
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_ymirjar_deathbringer' WHERE `entry` = 36892;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36892 AND `source_type` = 0;
DELETE FROM `creature` WHERE `guid` IN (201872, 201894, 202074, 202093) AND `id` IN (36893, 36840) AND `map` = 658;
DELETE FROM `creature` WHERE `guid` IN (201828, 202104, 202128, 201852, 201874) AND `id` IN (36841, 36842) AND `map` = 658;

-- Scenes that start at an area trigger
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (5573, 5578, 5579, 5589);
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(5573, 'at_pos_opening'),
(5578, 'at_pos_ambush_1'),
(5579, 'at_pos_ambush_2'),
(5589, 'at_pos_rescued_slave');

-- Spells with a script
DELETE FROM `spell_script_names` WHERE `spell_id` IN (70521, 70525, 70639);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(70521, 'spell_pos_frost_bomb'),
(70525, 'spell_pos_call_of_the_leader'),
(70639, 'spell_pos_call_of_the_leader');

-- Empowered Blizzard, Ice Lance Volley and Shriek of the Highborne hit the raised champions (not the living mages), Frost Bomb the freed slaves
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceId` = 0 AND (`SourceEntry` IN (70130, 70464, 70521, 70525, 70639) OR (`SourceEntry` = 70512 AND `ConditionValue2` = 36796));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 70130, 0, 0, 31, 0, 3, 36796, 0, 0, 0, 0, '', 'Empowered Blizzard targets Corrupted Champion'),
(13, 1, 70464, 0, 0, 31, 0, 3, 36796, 0, 0, 0, 0, '', 'Ice Lance Volley targets Corrupted Champion'),
(13, 1, 70512, 0, 6, 31, 0, 3, 36796, 0, 0, 0, 0, '', 'Shriek of the Highborne targets Corrupted Champion'),
(13, 1, 70521, 0, 0, 31, 0, 3, 24110, 0, 0, 0, 0, '', 'Frost Bomb falls at a trigger creature'),
(13, 2, 70521, 0, 0, 31, 0, 3, 37572, 0, 0, 0, 0, '', 'Frost Bomb targets Freed Alliance Slave'),
(13, 2, 70521, 0, 1, 31, 0, 3, 37575, 0, 0, 0, 0, '', 'Frost Bomb targets Freed Alliance Slave'),
(13, 2, 70521, 0, 2, 31, 0, 3, 37576, 0, 0, 0, 0, '', 'Frost Bomb targets Freed Alliance Slave'),
(13, 2, 70521, 0, 3, 31, 0, 3, 37577, 0, 0, 0, 0, '', 'Frost Bomb targets Freed Horde Slave'),
(13, 2, 70521, 0, 4, 31, 0, 3, 37578, 0, 0, 0, 0, '', 'Frost Bomb targets Freed Horde Slave'),
(13, 2, 70521, 0, 5, 31, 0, 3, 37579, 0, 0, 0, 0, '', 'Frost Bomb targets Freed Horde Slave'),
(13, 2, 70521, 0, 6, 31, 0, 3, 37580, 0, 0, 0, 0, '', 'Frost Bomb targets Martin Victus'),
(13, 2, 70521, 0, 7, 31, 0, 3, 37581, 0, 0, 0, 0, '', 'Frost Bomb targets Gorkun Ironskull'),
(13, 1, 70525, 0, 0, 31, 0, 3, 24110, 0, 0, 0, 0, '', 'Call of Jaina leads to a trigger creature'),
(13, 1, 70639, 0, 0, 31, 0, 3, 24110, 0, 0, 0, 0, '', 'Call of Sylvanas leads to a trigger creature');

-- Halls of Reflection: emotes when the ghosts appear and when they return after Falric
DELETE FROM `creature_text` WHERE `CreatureID` = 37704 AND `GroupID` IN (1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT 37704, IF(`ID` = 38623, 1, 2), 0, `Text`, 41, 0, 100, 0, 0, 0, 0, `ID`, 0, IF(`ID` = 38623, 'Frostmourne Altar Bunny - EMOTE_SPIRITS_APPEAR', 'Frostmourne Altar Bunny - EMOTE_SPIRITS_RISE_AGAIN')
FROM `broadcast_text` WHERE `ID` IN (38623, 38818);

-- Halls of Reflection: the ghosts of the waves speak when they die
DELETE FROM `creature_text` WHERE `CreatureID` IN (38172, 38173, 38175, 38176, 38177) AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT ct.`entry`, 0, CASE bt.`ID` WHEN 38525 THEN 0 ELSE bt.`ID` - 38526 END, bt.`Text`, 12, 0, 100, 0, 0, 0, 0, bt.`ID`, 0, CONCAT(ct.`name`, ' - SAY_GHOST_DEATH')
FROM `creature_template` ct JOIN `broadcast_text` bt ON bt.`ID` IN (38525, 38527, 38528, 38529)
WHERE ct.`entry` IN (38172, 38173, 38175, 38176, 38177);

-- Marwyn: one line belongs to Shared Suffering, one to Well of Corruption
DELETE FROM `creature_text` WHERE `CreatureID` = 38113 AND (`GroupID` IN (5, 6) OR (`GroupID` IN (1, 3) AND `ID` = 1));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(38113, 5, 0, 'Choke on your suffering!', 14, 0, 100, 0, 0, 16736, 0, 37950, 0, 'marwyn SAY_SHARED_SUFFERING'),
(38113, 6, 0, 'Waste away into nothingness!', 14, 0, 100, 0, 0, 16740, 0, 37955, 0, 'marwyn SAY_WELL_OF_CORRUPTION');
