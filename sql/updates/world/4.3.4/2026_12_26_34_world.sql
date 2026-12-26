-- Halls of Origination, The Deadmines and Shadowfang Keep: texts, trash skills and scenes like in the original encounters (belongs to the changes in the scripts of these dungeons)

-- Halls of Origination: Temple Guardian Anhuur and Anraphet spoke English on Korean clients, Anhuur's second kill line was missing
UPDATE `creature_text` SET `BroadcastTextId`=44782 WHERE `CreatureID`=39425 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=44785 WHERE `CreatureID`=39425 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=44786 WHERE `CreatureID`=39425 AND `GroupID`=4 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=44784 WHERE `CreatureID`=39425 AND `GroupID`=5 AND `ID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=39425 AND `GroupID`=4 AND `ID`=1;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39425, 4, 1, 'A product of your own insolence.', 14, 0, 100, 0, 0, 18583, 44783, 0, 'Temple Guardian Anhuur - Slay');
UPDATE `creature_text` SET `BroadcastTextId`=40277 WHERE `CreatureID`=39788 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=47919 WHERE `CreatureID`=39788 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=47920 WHERE `CreatureID`=39788 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=47922 WHERE `CreatureID`=39788 AND `GroupID`=3 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=47921 WHERE `CreatureID`=39788 AND `GroupID`=3 AND `ID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=47923 WHERE `CreatureID`=39788 AND `GroupID`=4 AND `ID`=0;

-- Halls of Origination: the Spatial Flux of Isiset and of the groups in front of her sends energy fluxes, each one connected by a beam
UPDATE `creature_template` SET `ScriptName`='npc_hoo_spatial_flux' WHERE `entry` IN (39612, 48707);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=74043;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 74043, 0, 0, 31, 0, 3, 39612, 0, 0, 0, 0, '', 'Energy Flux Visual - target Spatial Flux (group)'),
(13, 1, 74043, 0, 1, 31, 0, 3, 48707, 0, 0, 0, 0, '', 'Energy Flux Visual - target Spatial Flux (Isiset)');

-- Halls of Origination: the groups in front of the upper bosses had no abilities
-- Lifewarden Nymph: Shoot, Entangling Shot and Tranquility for injured allies
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (40033, 40251, 40668, 40715, 41364, 41371);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (40033, 40251, 40668, 40715, 41364, 41371);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(40715, 0, 0, 0, 0, 0, 100, 0, 1000, 1000, 2400, 2400, 0, 11, 75958, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Lifewarden Nymph - In Combat - Cast ''Shoot'''),
(40715, 0, 1, 0, 0, 0, 100, 0, 6000, 8000, 15000, 18000, 0, 11, 75961, 0, 0, 0, 0, 0, 5, 45, 0, 0, 0, 0, 0, 0, 'Lifewarden Nymph - In Combat - Cast ''Entangling Shot'''),
(40715, 0, 2, 0, 74, 0, 100, 0, 0, 60, 20, 25000, 30000, 11, 75940, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Lifewarden Nymph - On Friendly Between 0-60% Health - Cast ''Tranquility'''),
-- Living Vine
(40668, 0, 0, 0, 0, 0, 100, 0, 4000, 6000, 10000, 13000, 0, 11, 75153, 0, 0, 0, 0, 0, 5, 40, 0, 0, 0, 0, 0, 0, 'Living Vine - In Combat - Cast ''Spore Blast'''),
-- Void Seeker
(41371, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 12000, 15000, 0, 11, 76146, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Void Seeker - In Combat - Cast ''Shadow Bolt Volley'''),
(41371, 0, 1, 0, 0, 0, 100, 0, 8000, 11000, 36000, 40000, 0, 11, 76903, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Void Seeker - In Combat - Cast ''Anti-Magic Prison'''),
-- Void Lord: his Dark State stuns him, he fights as soon as both Void Seekers are dead
(41364, 0, 0, 1, 0, 0, 100, 1, 1000, 1000, 1000, 1000, 0, 28, 77458, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Void Lord - In Combat - Remove Aura ''Dark State'' (No Repeat)'),
(41364, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Void Lord - Linked - Set Event Phase 1'),
(41364, 0, 2, 0, 0, 1, 100, 0, 4000, 6000, 12000, 15000, 0, 11, 76146, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Void Lord - In Combat - Cast ''Shadow Bolt Volley'' (Phase 1)'),
(41364, 0, 3, 4, 7, 0, 100, 0, 0, 0, 0, 0, 0, 28, 77458, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Void Lord - On Evade - Remove Aura ''Dark State'' (comes back at home)'),
(41364, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Void Lord - Linked - Set Event Phase 0'),
-- Flux Animator
(40033, 0, 0, 0, 0, 0, 100, 0, 2000, 4000, 7000, 9000, 0, 11, 81013, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flux Animator - In Combat - Cast ''Arcane Barrage'''),
-- Stone Trogg Brute
(40251, 0, 0, 0, 0, 0, 100, 0, 4000, 6000, 8000, 11000, 0, 11, 77373, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Stone Trogg Brute - In Combat - Cast ''Clobber''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=41364 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 41364, 0, 0, 29, 1, 41371, 60, 0, 1, 0, 0, '', 'Void Lord - fights if no living Void Seeker is within 60 yards');

-- Halls of Origination: Arcane Barrage of the Flux Animator hits one enemy, not everyone in the instance
DELETE FROM `spell_script_names` WHERE `spell_id` IN (81013, 89863);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81013, 'spell_isiset_arcane_barrage'),
(89863, 'spell_isiset_arcane_barrage');

-- Halls of Origination: missing abilities of the Sun-Touched Speaker and the Temple Swiftstalker
DELETE FROM `smart_scripts` WHERE (`source_type`=0 AND `entryorguid`=39373 AND `id`=2) OR (`source_type`=0 AND `entryorguid`=48139 AND `id`=5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39373, 0, 2, 0, 0, 0, 100, 0, 10000, 12000, 15000, 18000, 0, 11, 75241, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Sun-Touched Speaker - In Combat - Cast ''Reverberating Stomp'''),
(48139, 0, 5, 0, 0, 0, 100, 0, 9000, 11000, 13000, 16000, 0, 11, 84836, 0, 0, 0, 0, 0, 5, 30, 0, 0, 0, 0, 0, 0, 'Temple Swiftstalker - In Combat - Cast ''Multi-Shot''');

-- The Deadmines and Shadowfang Keep: closer to the original encounters (pack bl_e2)
-- Shadowfang Keep: lines without a broadcast text were shown in English on every client
UPDATE `creature_text` SET `BroadcastTextId`=48817 WHERE `CreatureID`=46962 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=50178 WHERE `CreatureID`=46962 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=50412, `Text`='|TInterface\\Icons\\spell_holy_healingaura.blp:20|tBaron Ashbury begins to cast |cFFFF0000|Hspell:93468|h[Stay of Execution]|h|r!' WHERE `CreatureID`=46962 AND `GroupID`=3 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=50174 WHERE `CreatureID`=46962 AND `GroupID`=4 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=50414 WHERE `CreatureID`=46962 AND `GroupID`=5 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48820, `Text`='Killed by lowly commoners. How droll...' WHERE `CreatureID`=46962 AND `GroupID`=6 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48821 WHERE `CreatureID`=3887 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48823 WHERE `CreatureID`=3887 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48825 WHERE `CreatureID`=3887 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48824, `Text`='May your soul rest in peace.' WHERE `CreatureID`=3887 AND `GroupID`=2 AND `ID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=48826 WHERE `CreatureID`=4278 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=50323 WHERE `CreatureID`=4278 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48828 WHERE `CreatureID`=4278 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48827 WHERE `CreatureID`=4278 AND `GroupID`=2 AND `ID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=48829 WHERE `CreatureID`=4278 AND `GroupID`=3 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48830 WHERE `CreatureID`=46963 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48832 WHERE `CreatureID`=46963 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48831 WHERE `CreatureID`=46963 AND `GroupID`=1 AND `ID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=48833 WHERE `CreatureID`=46963 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48834 WHERE `CreatureID`=46964 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48835 WHERE `CreatureID`=46964 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48837 WHERE `CreatureID`=46964 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48836 WHERE `CreatureID`=46964 AND `GroupID`=2 AND `ID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=50242 WHERE `CreatureID`=46964 AND `GroupID`=3 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48838 WHERE `CreatureID`=46964 AND `GroupID`=4 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48843 WHERE `CreatureID`=48124 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48845 WHERE `CreatureID`=48124 AND `GroupID`=0 AND `ID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=48842 WHERE `CreatureID`=48124 AND `GroupID`=0 AND `ID`=2;
UPDATE `creature_text` SET `BroadcastTextId`=48733 WHERE `CreatureID`=47862 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=47190 WHERE `CreatureID`=47027 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=ELT(`GroupID`+1, 47099, 47100, 47102, 47103, 47365, 47101, 47157, 47189, 47366, 47378, 47384, 47403, 47404, 47418) WHERE `CreatureID`=47006 AND `GroupID` BETWEEN 0 AND 13 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=ELT(`GroupID`+1, 47440, 47441, 47442, 47443, 47466, 47467, 47469, 47470, 47486, 47489, 47500, 47502, 47508) WHERE `CreatureID`=47293 AND `GroupID` BETWEEN 0 AND 12 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=ELT(`GroupID`+1, 47468, 47471, 47487, 47504) WHERE `CreatureID`=47294 AND `GroupID` BETWEEN 0 AND 3 AND `ID`=0;

-- Missing lines of Baron Ashbury, Magistrate Henry Maleb, Belmont, Cromush, Glubtok and the Oaf Lackeys
DELETE FROM `creature_text` WHERE (`CreatureID`=46962 AND `GroupID` IN (7, 8, 9)) OR (`CreatureID`=47862 AND `GroupID`=1) OR (`CreatureID`=47293 AND `GroupID` BETWEEN 13 AND 17) OR (`CreatureID`=47294 AND `GroupID` IN (4, 5)) OR (`CreatureID`=47162 AND `GroupID`=8) OR (`CreatureID`=48445 AND `GroupID`=0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(46962, 7, 0, 'There was no sport in that kill.', 14, 0, 100, 0, 0, 0, 0, 48818, 0, 'Baron Ashbury - SAY_SLAY'),
(46962, 7, 1, 'Pathetic.', 14, 0, 100, 0, 0, 0, 0, 48819, 0, 'Baron Ashbury - SAY_SLAY'),
(46962, 8, 0, 'If I had my way, you would be long dead. Your kind disgusts me.', 12, 0, 100, 0, 0, 0, 0, 48730, 0, 'Baron Ashbury - before the encounter 1'),
(46962, 9, 0, 'I''m trying to convince Godfrey to just kill all of you to end your misery, but he keeps telling me no. More pain and suffering for the lot of you, then!', 12, 0, 100, 0, 0, 0, 0, 48731, 0, 'Baron Ashbury - before the encounter 2'),
(47862, 1, 0, 'Bastard.', 12, 0, 100, 1, 0, 0, 0, 48732, 0, 'Magistrate Henry Maleb'),
(47293, 13, 0, 'But of course. We have the Horde''s best interests in mind, sir. These heroes were just about to continue on and kill Springvale for us.', 12, 0, 100, 2, 0, 0, 0, 47479, 0, 'Deathstalker Commander Belmont to Player'),
(47293, 14, 0, 'I''ve sent my men forward on the rooftops to secure the area around Lord Walden.', 12, 0, 100, 0, 0, 0, 0, 47482, 0, 'Deathstalker Commander Belmont to Player'),
(47293, 15, 0, 'Of course, somebody''s going to have to take care of the small army between here and there.', 12, 0, 100, 0, 0, 0, 0, 47483, 0, 'Deathstalker Commander Belmont to Player'),
(47293, 16, 0, 'Deathstalker Command Belmont grins.', 16, 0, 100, 0, 0, 0, 0, 47484, 0, 'Deathstalker Commander Belmont to Player'),
(47293, 17, 0, 'Heroes, you must kill Godfrey! I''ll make sure nothing interferes!', 12, 0, 100, 5, 0, 0, 0, 47511, 0, 'Deathstalker Commander Belmont to Player'),
(47294, 4, 0, 'Be warned, Belmont. If I find out that you''re lying...', 12, 0, 100, 396, 0, 0, 0, 47472, 0, 'High Warlord Cromush to Player'),
(47294, 5, 0, 'You''ll see the Warchief''s wrath firsthand.', 12, 0, 100, 397, 0, 0, 0, 47473, 0, 'High Warlord Cromush to Player'),
(47162, 8, 0, '''Sploded dat one!', 14, 0, 100, 0, 0, 21155, 0, 47434, 0, 'Glubtok - SAY_SLAY'),
(48445, 0, 0, '%s becomes enraged!', 16, 0, 100, 0, 0, 0, 0, 24144, 0, 'Oaf Lackey - Enrage');

-- Horde: the last three lines after Silverlaine were gestures without words
UPDATE `smart_scripts` SET `action_type`=1, `action_param1`=4, `comment`='Actionlist - Self: Talk 4' WHERE `entryorguid`=4729400 AND `source_type`=9 AND `id`=3 AND `link`=0;
UPDATE `smart_scripts` SET `action_type`=1, `action_param1`=5, `comment`='Actionlist - Self: Talk 5' WHERE `entryorguid`=4729400 AND `source_type`=9 AND `id`=4 AND `link`=0;
UPDATE `smart_scripts` SET `action_type`=1, `action_param1`=13, `comment`='Actionlist - Self: Talk 13' WHERE `entryorguid`=4729300 AND `source_type`=9 AND `id`=7 AND `link`=0;
-- Horde: Belmont speaks 8.5 s after the death of Baron Ashbury and opens the courtyard three seconds earlier
UPDATE `smart_scripts` SET `event_param1`=5000, `event_param2`=5000, `comment`='Actionlist - Self: Talk 0' WHERE `entryorguid`=4729301 AND `source_type`=9 AND `id`=2 AND `link`=0;
UPDATE `smart_scripts` SET `event_param1`=5500, `event_param2`=5500, `comment`='Actionlist - Self: Talk 3' WHERE `entryorguid`=4729301 AND `source_type`=9 AND `id`=6 AND `link`=0;
UPDATE `smart_scripts` SET `event_param1`=6500, `event_param2`=6500, `comment`='Actionlist - Self: Talk 1' WHERE `entryorguid`=4729301 AND `source_type`=9 AND `id`=3 AND `link`=0;
UPDATE `smart_scripts` SET `event_param1`=9300, `event_param2`=9300, `comment`='Actionlist - Self: Talk 2' WHERE `entryorguid`=4729301 AND `source_type`=9 AND `id`=5 AND `link`=0;
-- Horde: the last line of Belmont in front of Lord Godfrey belongs to his gesture
UPDATE `smart_scripts` SET `action_type`=1, `action_param1`=17, `comment`='Actionlist - Self: Talk 17' WHERE `entryorguid`=4729303 AND `source_type`=9 AND `id`=6 AND `link`=0;

-- Horde: Belmont talks after the death of Commander Springvale
DELETE FROM `smart_scripts` WHERE (`entryorguid`=-395386 AND `source_type`=0) OR (`entryorguid`=4729304 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-395386, 0, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4729304, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Deathstalker Commander Belmont - On Just Created - Run Script'),
(4729304, 9, 0, 0, 0, 0, 100, 0, 8000, 8000, 0, 0, 0, 1, 14, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Actionlist - Self: Talk 14'),
(4729304, 9, 1, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 15, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Actionlist - Self: Talk 15'),
(4729304, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 16, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Actionlist - Self: Talk 16');

-- Baron Ashbury and Magistrate Henry Maleb talk when the players come near (the mastiffs in the corridor see them, the cell has no line of sight), the mastiffs growl and slobber
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47862, 48124);
DELETE FROM `smart_scripts` WHERE (`entryorguid` IN (47862, 48124) AND `source_type`=0) OR (`entryorguid` IN (4786200, 4786201) AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47862, 0, 0, 0, 38, 0, 100, 0, 0, 1, 300000, 300000, 0, 87, 4786200, 4786201, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Magistrate Henry Maleb - On Data Set 0 1 - Run Random Script'),
(4786200, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 84, 8, 0, 0, 0, 0, 0, 19, 46962, 50, 0, 0, 0, 0, 0, 'Actionlist - Baron Ashbury: Talk 8'),
(4786200, 9, 1, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Actionlist - Self: Talk 0'),
(4786201, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 84, 9, 0, 0, 0, 0, 0, 19, 46962, 50, 0, 0, 0, 0, 0, 'Actionlist - Baron Ashbury: Talk 9'),
(4786201, 9, 1, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Actionlist - Self: Talk 1'),
(48124, 0, 0, 0, 60, 0, 100, 0, 20000, 120000, 120000, 240000, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rabid Mastiff - On Update - Talk 0'),
(48124, 0, 1, 0, 10, 0, 100, 0, 0, 25, 5000, 5000, 1, 45, 0, 1, 0, 0, 0, 0, 19, 47862, 40, 0, 0, 0, 0, 0, 'Rabid Mastiff - On Player In Sight - Set Data To Magistrate Henry Maleb');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=47862 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 47862, 0, 0, 13, 1, 0, 0, 2, 0, 0, 0, '', 'Magistrate Henry Maleb - talks only before the encounter with Baron Ashbury');

-- Oaf Lackey: the enrage has an emote
DELETE FROM `smart_scripts` WHERE `entryorguid`=48445 AND `source_type`=0 AND `id`=2;
UPDATE `smart_scripts` SET `link`=2 WHERE `entryorguid`=48445 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48445, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Oaf Lackey - Between 0-30% Health - Say Line 0');

-- Admiral Ripsnarl: one line belongs to the second fog, the other one to the third
DELETE FROM `creature_text` WHERE `CreatureID`=47626 AND ((`GroupID`=4 AND `ID`=1) OR `GroupID`=7);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47626, 7, 0, 'I will rip your heart from your chest!', 14, 0, 100, 0, 0, 19880, 0, 48007, 0, 'Admiral Ripsnarl - SAY_THIRD_FOG');

-- Goblin Teleporter: the ship is available as soon as Admiral Ripsnarl has been engaged
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12691 AND `SourceEntry`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12691, 2, 0, 0, 13, 1, 3, 3, 2, 0, 0, 0, '', 'Goblin Teleporter - ship if Admiral Ripsnarl is dead'),
(15, 12691, 2, 0, 1, 13, 1, 3, 1, 0, 0, 0, 0, '', 'Goblin Teleporter - ship if Admiral Ripsnarl has been engaged');
