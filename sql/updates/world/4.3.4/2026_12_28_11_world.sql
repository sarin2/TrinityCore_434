-- Old Hillsbrad Foothills, The Black Morass and Magisters' Terrace: quests, stations, waves, helpers, spells and lines like the original
-- Old Hillsbrad: Thrall can be killed by his enemies (players are friendly to him), his script brings him back to his last station. The respawn time is only used when the server stops in between
UPDATE `creature_template` SET `StaticFlags`=`StaticFlags` & ~8 WHERE `entry` IN (17876, 20548);
UPDATE `creature` SET `spawntimesecs`=20 WHERE `guid`=83989;

-- Old Hillsbrad: Thrall waits for the end of the fight against Epoch Hunter and for the final scene, not for a fixed time
UPDATE `script_waypoint` SET `waittime`=0 WHERE `entry`=17876 AND `pointid` IN (105, 106);

-- Lieutenant Drake: his way through the courtyard
DELETE FROM `waypoint_data` WHERE `id`=415800;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `move_type`, `action`, `action_chance`, `wpguid`) VALUES
(415800, 1, 2125.84, 88.2535, 54.883, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 2, 2111.01, 93.8022, 52.6356, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 3, 2106.7, 114.753, 53.1965, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 4, 2107.76, 138.746, 52.5109, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 5, 2114.83, 160.142, 52.4738, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 6, 2125.24, 178.909, 52.7283, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 7, 2151.02, 208.901, 53.1551, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 8, 2177, 233.069, 52.4409, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 9, 2190.71, 227.831, 53.2742, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 10, 2178.14, 214.219, 53.0779, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 11, 2154.99, 202.795, 52.6446, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 12, 2132, 191.834, 52.5709, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 13, 2117.59, 166.708, 52.7686, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 14, 2093.61, 139.441, 52.7616, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 15, 2086.29, 104.95, 52.9246, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 16, 2094.23, 81.2788, 52.6946, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 17, 2108.7, 85.3075, 53.3294, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 18, 2125.5, 88.9481, 54.7953, NULL, 0, 0, 0, 0, 0, 100, 0),
(415800, 19, 2128.2, 70.9763, 64.4221, NULL, 0, 0, 0, 0, 0, 100, 0);

-- Epoch Hunter: his three calls are spoken one after the other, "You cannot fight fate!" belongs to his breath
DELETE FROM `creature_text` WHERE `CreatureID`=18096 AND `BroadcastTextId` IN (16019, 16021, 16693);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(18096, 3, 2, 'You cannot fight fate!', 14, 0, 100, 0, 0, 10422, 0, 16693, 0, 'epoch hunter SAY_BREATH3'),
(18096, 5, 0, 'Taretha''s life hangs in the balance. Surely you care for her. Surely you wish to save her... ', 14, 0, 100, 0, 0, 10419, 0, 16019, 0, 'epoch hunter SAY_TARETHA'),
(18096, 6, 0, 'Ah, there you are. I had hoped to accomplish this with a bit of subtlety, but I suppose direct confrontation was inevitable. Your future, Thrall, must not come to pass and so... you and your troublesome friends must die!', 14, 0, 100, 0, 0, 10420, 0, 16021, 0, 'epoch hunter SAY_THRALL');

-- Old Hillsbrad: missing lines
DELETE FROM `creature_text` WHERE (`CreatureID`=17848 AND `GroupID`=2 AND `ID`=0) OR (`CreatureID`=17876 AND `GroupID` IN (16, 17, 18, 19, 20, 21)) OR (`CreatureID`=18092 AND `GroupID`=0) OR (`CreatureID`=18094 AND `GroupID`=0) OR (`CreatureID`=18170 AND `GroupID`=0) OR (`CreatureID`=18171 AND `GroupID`=0) OR (`CreatureID`=18172 AND `GroupID`=0) OR (`CreatureID`=18723 AND `GroupID` IN (0, 1, 2)) OR (`CreatureID`=18887 AND `GroupID` IN (2, 3)) OR (`CreatureID`=23177 AND `GroupID`=0) OR (`CreatureID`=23178 AND `GroupID`=0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17848, 2, 0, 'No more meddling for you!', 14, 0, 100, 0, 0, 10432, 0, 16662, 0, 'Lieutenant Drake SAY_SLAY1'),
(17876, 16, 0, 'Thrall tries to calm the horse down.', 16, 0, 100, 0, 0, 0, 0, 15970, 0, 'thrall hillsbrad EMOTE_TH_CALM_HORSE'),
(17876, 17, 0, 'Thrall startles the horse with a fierce yell!', 16, 0, 100, 0, 0, 0, 0, 16499, 0, 'thrall hillsbrad EMOTE_TH_STARTLE_HORSE'),
(17876, 18, 0, 'Taretha isn''t here. Let''s head into town.', 12, 0, 100, 0, 0, 0, 0, 15974, 0, 'thrall hillsbrad SAY_TH_BARN_END'),
(17876, 19, 0, 'She''s not here.', 12, 0, 100, 0, 0, 0, 0, 15975, 0, 'thrall hillsbrad SAY_TH_CHURCH'),
(17876, 20, 0, 'I''m glad you''re safe, Taretha. None of this would have been possible without your friends. They made all of this happen.', 12, 0, 100, 0, 0, 0, 0, 16083, 0, 'thrall hillsbrad SAY_TH_TARETHA_SAFE'),
(17876, 21, 0, 'Then who are these people?', 12, 0, 100, 0, 0, 0, 0, 16084, 0, 'thrall hillsbrad SAY_TH_WHO'),
(18887, 2, 0, 'Thrall, I''ve never met these people before in my life.', 12, 0, 100, 0, 0, 0, 0, 16085, 0, 'taretha SAY_TA_NEVER_MET'),
(18887, 3, 0, 'They call you a monster. But they''re the monsters, not you. Farewell, Thrall.', 12, 0, 100, 0, 0, 0, 0, 16090, 0, 'taretha SAY_TA_FAREWELL'),
(18723, 0, 0, 'I believe I can explain everything to you two if you give me a moment of your time.', 12, 0, 100, 0, 0, 0, 0, 16086, 0, 'erozion SAY_ER_EXPLAIN'),
(18723, 1, 0, 'That spell should wipe their memories of us and what just happened. All they should remember now is what reality would be like without the attempted temporal interference. Well done. Thrall will journey on to find his destiny, and Taretha...', 12, 0, 100, 0, 0, 0, 0, 16087, 0, 'erozion SAY_ER_MEMORIES'),
(18723, 2, 0, 'Her fate is regrettably unavoidable.', 12, 0, 100, 0, 0, 0, 0, 16088, 0, 'erozion SAY_ER_FATE'),
(18094, 0, 0, 'Something riled that horse. Let''s go!', 12, 0, 100, 0, 0, 0, 0, 15969, 0, 'Tarren Mill Lookout SAY_BARN_LOOKOUT'),
(18092, 0, 0, 'I thought I saw something go into the barn.', 12, 0, 100, 0, 0, 0, 0, 15958, 0, 'Tarren Mill Guardsman SAY_BARN_GUARDSMAN'),
(23177, 0, 0, 'Thrall''s trapped himself in the chapel. He can''t escape now.', 12, 0, 100, 0, 0, 0, 0, 15976, 0, 'Tarren Mill Lookout SAY_CHURCH_LOOKOUT'),
(23178, 0, 0, 'He''s here, stop him!', 12, 0, 100, 0, 0, 0, 0, 15986, 0, 'Tarren Mill Lookout SAY_INN_LOOKOUT'),
(18170, 0, 0, 'We have all the time in the world....', 12, 0, 100, 0, 0, 0, 0, 19536, 0, 'Infinite Slayer SAY_AGGRO'),
(18170, 0, 1, 'All that you know... will be undone.', 12, 0, 100, 0, 0, 0, 0, 19537, 0, 'Infinite Slayer SAY_AGGRO'),
(18170, 0, 2, 'You cannot escape us!', 12, 0, 100, 0, 0, 0, 0, 19538, 0, 'Infinite Slayer SAY_AGGRO'),
(18171, 0, 0, 'We have all the time in the world....', 12, 0, 100, 0, 0, 0, 0, 19536, 0, 'Infinite Defiler SAY_AGGRO'),
(18171, 0, 1, 'All that you know... will be undone.', 12, 0, 100, 0, 0, 0, 0, 19537, 0, 'Infinite Defiler SAY_AGGRO'),
(18171, 0, 2, 'You cannot escape us!', 12, 0, 100, 0, 0, 0, 0, 19538, 0, 'Infinite Defiler SAY_AGGRO'),
(18172, 0, 0, 'We have all the time in the world....', 12, 0, 100, 0, 0, 0, 0, 19536, 0, 'Infinite Saboteur SAY_AGGRO'),
(18172, 0, 1, 'All that you know... will be undone.', 12, 0, 100, 0, 0, 0, 0, 19537, 0, 'Infinite Saboteur SAY_AGGRO'),
(18172, 0, 2, 'You cannot escape us!', 12, 0, 100, 0, 0, 0, 0, 19538, 0, 'Infinite Saboteur SAY_AGGRO');

-- The infinite dragonkin of Old Hillsbrad speak at some pulls, the chance is an estimate
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `id`=20 AND `entryorguid` IN (18170, 18171, 18172);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(18170, 0, 20, 0, 4, 0, 35, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Slayer - On Aggro - Say Line 0'),
(18171, 0, 20, 0, 4, 0, 35, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Defiler - On Aggro - Say Line 0'),
(18172, 0, 20, 0, 4, 0, 35, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Saboteur - On Aggro - Say Line 0');

-- The Black Morass: the creatures of the waves walk to Medivh before they attack his shield
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=17835 AND `id` IN (0, 13)) OR (`entryorguid`=17892 AND `id` IN (1, 32)) OR (`entryorguid`=21818 AND `id` IN (0, 2)) OR (`entryorguid`=18995 AND `id` IN (1, 18)));

-- Each creature takes away its own part of the shield
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_black_morass_corrupt_medivh';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(31326, 'spell_black_morass_corrupt_medivh'),
(37853, 'spell_black_morass_corrupt_medivh');

-- The waves have no end and give neither experience nor reputation
UPDATE `creature_template` SET `flags_extra`=`flags_extra` | 64 WHERE `entry` IN (17835, 17892, 18994, 18995, 21818, 20741, 22164, 22165, 22166, 22168, 22169);
DELETE FROM `creature_onkill_reward` WHERE `creature_id` IN (22164, 22165, 22166, 22168);

-- Aeonus: Thrash
UPDATE `creature_template_addon` SET `auras`='8876' WHERE `entry` IN (17881, 20737);

-- The Black Morass: missing lines, and the complete texts of two others
DELETE FROM `creature_text` WHERE (`CreatureID`=15608 AND `GroupID`=1) OR (`CreatureID`=17835 AND `GroupID`=1) OR (`CreatureID`=17839 AND `GroupID`=1) OR (`CreatureID`=17839 AND `GroupID`=2) OR (`CreatureID`=17881 AND `GroupID`=4) OR (`CreatureID`=17892 AND `GroupID`=1) OR (`CreatureID`=17918 AND `GroupID`=1) OR (`CreatureID`=18994 AND `GroupID`=0) OR (`CreatureID`=18994 AND `GroupID`=1) OR (`CreatureID`=18995 AND `GroupID`=0) OR (`CreatureID`=18995 AND `GroupID`=1) OR (`CreatureID`=21104 AND `GroupID`=1) OR (`CreatureID`=21104 AND `GroupID`=2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(15608, 1, 0, 'What is this? Champions... I sense the hand of the Dark One. Truly this sacred event bears his blessing.', 14, 0, 100, 0, 0, 10436, 0, 16789, 0, 'medivh SAY_INTRO'),
(17881, 4, 0, 'We will triumph. It is only a matter... of time.', 14, 0, 100, 0, 0, 10405, 0, 16830, 0, 'aeonus SAY_DEATH'),
(17839, 1, 0, 'The sands of time shall be scattered to the winds!', 14, 0, 100, 0, 0, 0, 0, 15179, 0, 'Rift Lord SAY_ARRIVAL'),
(17839, 1, 1, 'History is about to be rewritten!', 14, 0, 100, 0, 0, 0, 0, 15180, 0, 'Rift Lord SAY_ARRIVAL'),
(17839, 1, 2, 'Let the siege begin!', 14, 0, 100, 0, 0, 0, 0, 15181, 0, 'Rift Lord SAY_ARRIVAL'),
(17839, 2, 0, 'You will never defeat us all!', 14, 0, 100, 0, 0, 0, 0, 15185, 0, 'Rift Lord SAY_DEATH'),
(17839, 2, 1, 'You will accomplish nothing!', 14, 0, 100, 0, 0, 0, 0, 15186, 0, 'Rift Lord SAY_DEATH'),
(17839, 2, 2, 'No! The rift...', 14, 0, 100, 0, 0, 0, 0, 15187, 0, 'Rift Lord SAY_DEATH'),
(21104, 1, 0, 'The sands of time shall be scattered to the winds!', 14, 0, 100, 0, 0, 0, 0, 15179, 0, 'Rift Keeper SAY_ARRIVAL'),
(21104, 1, 1, 'History is about to be rewritten!', 14, 0, 100, 0, 0, 0, 0, 15180, 0, 'Rift Keeper SAY_ARRIVAL'),
(21104, 1, 2, 'Let the siege begin!', 14, 0, 100, 0, 0, 0, 0, 15181, 0, 'Rift Keeper SAY_ARRIVAL'),
(21104, 2, 0, 'You will never defeat us all!', 14, 0, 100, 0, 0, 0, 0, 15185, 0, 'Rift Keeper SAY_DEATH'),
(21104, 2, 1, 'You will accomplish nothing!', 14, 0, 100, 0, 0, 0, 0, 15186, 0, 'Rift Keeper SAY_DEATH'),
(21104, 2, 2, 'No! The rift...', 14, 0, 100, 0, 0, 0, 0, 15187, 0, 'Rift Keeper SAY_DEATH'),
(18994, 0, 0, 'The wizard will fall!', 12, 0, 100, 0, 0, 0, 0, 15164, 0, 'Infinite Executioner SAY_AGGRO'),
(18994, 0, 1, 'We will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 15166, 0, 'Infinite Executioner SAY_AGGRO'),
(18994, 0, 2, 'Your efforts... are in vain.', 12, 0, 100, 0, 0, 0, 0, 15168, 0, 'Infinite Executioner SAY_AGGRO'),
(18995, 0, 0, 'We are not finished!', 12, 0, 100, 0, 0, 0, 0, 15174, 0, 'Infinite Vanquisher SAY_AGGRO'),
(18995, 0, 1, 'Death to the Last Guardian!', 12, 0, 100, 0, 0, 0, 0, 15171, 0, 'Infinite Vanquisher SAY_AGGRO'),
(18995, 0, 2, 'We will not fail!', 12, 0, 100, 0, 0, 0, 0, 15176, 0, 'Infinite Vanquisher SAY_AGGRO'),
(17835, 1, 0, 'We control the timeways now!', 12, 0, 100, 0, 0, 0, 0, 15170, 0, 'Infinite Assassin SAY_SLAY'),
(18994, 1, 0, 'We control the timeways now!', 12, 0, 100, 0, 0, 0, 0, 15170, 0, 'Infinite Executioner SAY_SLAY'),
(17892, 1, 0, 'A minor victory...', 12, 0, 100, 0, 0, 0, 0, 15175, 0, 'Infinite Chronomancer SAY_SLAY'),
(18995, 1, 0, 'A minor victory...', 12, 0, 100, 0, 0, 0, 0, 15175, 0, 'Infinite Vanquisher SAY_SLAY'),
(17918, 1, 0, 'There is no time to waste!', 12, 0, 100, 0, 0, 0, 0, 15190, 0, 'Time Keeper SAY_ARRIVAL'),
(17918, 1, 1, 'We must hurry!', 12, 0, 100, 0, 0, 0, 0, 15191, 0, 'Time Keeper SAY_ARRIVAL'),
(17918, 1, 2, 'We must use this time wisely!', 12, 0, 100, 0, 0, 0, 0, 15192, 0, 'Time Keeper SAY_ARRIVAL');

DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=17835 AND `id` IN (41)) OR (`entryorguid`=17839 AND `id` IN (20, 21)) OR (`entryorguid`=17892 AND `id` IN (41)) OR (`entryorguid`=17918 AND `id` IN (2)) OR (`entryorguid`=18994 AND `id` IN (40, 41)) OR (`entryorguid`=18995 AND `id` IN (40, 41)) OR (`entryorguid`=21104 AND `id` IN (20, 21)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(17835, 0, 41, 0, 5, 0, 100, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Assassin - On Killed Unit - Say Line 1'),
(17839, 0, 20, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rift Lord - On Just Summoned - Say Line 1'),
(17839, 0, 21, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rift Lord - On Just Died - Say Line 2'),
(17892, 0, 41, 0, 5, 0, 100, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Chronomancer - On Killed Unit - Say Line 1'),
(17918, 0, 2, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Time Keeper - On Just Summoned - Say Line 1'),
(18994, 0, 40, 0, 0, 0, 20, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Executioner - In Combat - Say Line 0 (No Repeat) (Dungeon)'),
(18994, 0, 41, 0, 5, 0, 100, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Executioner - On Killed Unit - Say Line 1'),
(18995, 0, 40, 0, 0, 0, 20, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Vanquisher - In Combat - Say Line 0 (No Repeat) (Dungeon)'),
(18995, 0, 41, 0, 5, 0, 100, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Vanquisher - On Killed Unit - Say Line 1'),
(21104, 0, 20, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rift Keeper - On Just Summoned - Say Line 1'),
(21104, 0, 21, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rift Keeper - On Just Died - Say Line 2');

-- The Infinite Chrono-Lord and the Infinite Timereaver replace the bosses that have been killed before and fight like them
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=21698;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=21697 AND `id` IN (4, 5, 6)) OR (`entryorguid`=21698 AND `id` IN (0, 1, 2, 3, 4)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(21697, 0, 4, 0, 0, 0, 100, 2, 11500, 27700, 27700, 30900, 0, 11, 31472, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Infinite Chrono-Lord - In Combat - Cast ''Arcane Discharge'' (Normal Dungeon)'),
(21697, 0, 5, 0, 0, 0, 100, 2, 18800, 18800, 13200, 20600, 0, 11, 31467, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Chrono-Lord - In Combat - Cast ''Time Lapse'' (Normal Dungeon)'),
(21697, 0, 6, 0, 0, 0, 100, 2, 27300, 27300, 30100, 30100, 0, 11, 31457, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Infinite Chrono-Lord - In Combat - Cast ''Arcane Blast'' (Normal Dungeon)'),
(21698, 0, 0, 0, 0, 0, 100, 0, 15000, 23000, 20000, 25000, 0, 11, 31458, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Timereaver - In Combat - Cast ''Hasten'''),
(21698, 0, 1, 0, 0, 0, 100, 0, 8000, 8000, 6000, 6000, 0, 11, 31464, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Infinite Timereaver - In Combat - Cast ''Mortal Wound'''),
(21698, 0, 2, 0, 0, 0, 100, 2, 25000, 35000, 20000, 30000, 0, 11, 31475, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Timereaver - In Combat - Cast ''Wing Buffet'' (Normal Dungeon)'),
(21698, 0, 3, 0, 0, 0, 100, 4, 25000, 35000, 20000, 30000, 0, 11, 38593, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Timereaver - In Combat - Cast ''Wing Buffet'' (Heroic Dungeon)'),
(21698, 0, 4, 0, 0, 0, 100, 4, 13000, 14000, 30000, 30000, 0, 11, 38592, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Infinite Timereaver - In Combat - Cast ''Spell Reflection'' (Heroic Dungeon)');

-- Priestess Delrissa: reputation for her companions
DELETE FROM `creature_onkill_reward` WHERE `creature_id` IN (24553, 24554, 24555, 24556, 24557, 24558, 24559, 24561, 25541, 25550, 25555, 25579, 25556, 25549, 25574, 25578);
INSERT INTO `creature_onkill_reward` (`creature_id`, `RewOnKillRepFaction1`, `RewOnKillRepFaction2`, `MaxStanding1`, `IsTeamAward1`, `RewOnKillRepValue1`, `MaxStanding2`, `IsTeamAward2`, `RewOnKillRepValue2`, `TeamDependent`) VALUES
(24553, 1077, 0, 7, 0, 12, 0, 0, 0, 0),
(24554, 1077, 0, 7, 0, 12, 0, 0, 0, 0),
(24555, 1077, 0, 7, 0, 12, 0, 0, 0, 0),
(24556, 1077, 0, 7, 0, 12, 0, 0, 0, 0),
(24557, 1077, 0, 7, 0, 12, 0, 0, 0, 0),
(24558, 1077, 0, 7, 0, 12, 0, 0, 0, 0),
(24559, 1077, 0, 7, 0, 12, 0, 0, 0, 0),
(24561, 1077, 0, 7, 0, 12, 0, 0, 0, 0),
(25541, 1077, 0, 7, 0, 15, 0, 0, 0, 0),
(25550, 1077, 0, 7, 0, 15, 0, 0, 0, 0),
(25555, 1077, 0, 7, 0, 15, 0, 0, 0, 0),
(25579, 1077, 0, 7, 0, 15, 0, 0, 0, 0),
(25556, 1077, 0, 7, 0, 15, 0, 0, 0, 0),
(25549, 1077, 0, 7, 0, 15, 0, 0, 0, 0),
(25574, 1077, 0, 7, 0, 15, 0, 0, 0, 0),
(25578, 1077, 0, 7, 0, 15, 0, 0, 0, 0);

-- Selin Fireheart: the second line for a killed player belongs to the time of his empowerment
UPDATE `creature_text` SET `GroupID`=6, `ID`=0 WHERE `CreatureID`=24723 AND `BroadcastTextId`=34142;
UPDATE `creature_text` SET `comment`='selin SAY_EXHAUSTED' WHERE `CreatureID`=24723 AND `BroadcastTextId`=25426;

-- The Wretched of the first hall: lines at the pull, the chance of 100 percent is an estimate
DELETE FROM `creature_text` WHERE `CreatureID` IN (24688, 24689, 24690);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(24688, 0, 0, 'Get away from my crystals!', 12, 0, 100, 0, 0, 0, 0, 23847, 0, 'Wretched Skulker SAY_AGGRO'),
(24689, 0, 0, 'You wish to steal the power!  Die!', 12, 0, 100, 0, 0, 0, 0, 23846, 0, 'Wretched Bruiser SAY_AGGRO'),
(24690, 0, 0, 'It''s MINE!', 12, 0, 100, 0, 0, 0, 0, 23845, 0, 'Wretched Husk SAY_AGGRO');

DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=24688 AND `id`=2) OR (`entryorguid`=24689 AND `id`=2) OR (`entryorguid`=24690 AND `id`=3));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(24688, 0, 2, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wretched Skulker - On Aggro - Say Line 0'),
(24689, 0, 2, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wretched Bruiser - On Aggro - Say Line 0'),
(24690, 0, 3, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wretched Husk - On Aggro - Say Line 0');

-- Sunblade Sentinel: Fel Lightning
UPDATE `creature_template_addon` SET `auras`='46478' WHERE `entry` IN (24777, 25571);
UPDATE `creature_addon` SET `auras`='46478' WHERE `guid` IN (96944, 96945, 96946);

-- Kalecgos flies to the Scrying Orb instead of walking
UPDATE `waypoint_data` SET `move_type`=1 WHERE `id`=248440;

-- The quests of the terrace depended on quests that only one of the two factions of Shattrath gives, or on a disabled one
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (11499, 29682, 29684);

-- Old Hillsbrad: the client only asks for a level at the entrance, not for a quest
UPDATE `access_requirement` SET `quest_done_A`=0, `quest_done_H`=0 WHERE `mapId`=560 AND `difficulty`=0;
