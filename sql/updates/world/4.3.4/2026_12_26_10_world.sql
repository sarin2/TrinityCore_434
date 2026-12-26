-- 3802 Argent Confessor: the 25 criteria (one per memory) share the spell 68206. The instance script decides
-- which memory was suppressed (instance_trial_of_the_champion, CheckAchievementCriteriaMeet), one kill would complete all of them otherwise
DELETE FROM `achievement_criteria_data` WHERE `criteria_id` IN (11863, 11904, 11905, 11906, 11907, 11908, 11909, 11910, 11911, 11912, 11913, 11914, 11915, 11916, 11917, 11918, 11919, 11920, 11921, 11922, 11923, 11924, 11925, 11926, 11927) AND `type` = 18;
INSERT INTO `achievement_criteria_data` (`criteria_id`, `type`, `value1`, `value2`, `ScriptName`) VALUES
(11863, 18, 0, 0, ''), -- Hogger
(11904, 18, 0, 0, ''), -- VanCleef
(11905, 18, 0, 0, ''), -- Mutanus
(11906, 18, 0, 0, ''), -- Herod
(11907, 18, 0, 0, ''), -- Lucifron
(11908, 18, 0, 0, ''), -- Thunderaan
(11909, 18, 0, 0, ''), -- Chromaggus
(11910, 18, 0, 0, ''), -- Hakkar
(11911, 18, 0, 0, ''), -- Vek'nilash
(11912, 18, 0, 0, ''), -- Kalithresh
(11913, 18, 0, 0, ''), -- Malchezaar
(11914, 18, 0, 0, ''), -- Gruul
(11915, 18, 0, 0, ''), -- Vashj
(11916, 18, 0, 0, ''), -- Archimonde
(11917, 18, 0, 0, ''), -- Illidan
(11918, 18, 0, 0, ''), -- Delrissa
(11919, 18, 0, 0, ''), -- M'uru
(11920, 18, 0, 0, ''), -- Ingvar
(11921, 18, 0, 0, ''), -- Cyanigosa
(11922, 18, 0, 0, ''), -- Eck
(11923, 18, 0, 0, ''), -- Onyxia
(11924, 18, 0, 0, ''), -- Heigan
(11925, 18, 0, 0, ''), -- Ignis
(11926, 18, 0, 0, ''), -- Vezax
(11927, 18, 0, 0, ''); -- Algalon

-- Rewards promised by the client text without a row (title 227, items 62900, 62901, 69230 and 77068 of the client data)
-- 5506 Defender of a Shattered World, 4845 Glory of the Cataclysm Hero, 4853 Glory of the Cataclysm Raider, 5828 Glory of the Firelands Raider, 6169 Glory of the Dragon Soul Raider
-- An item is only sent with a sender. The original senders and letters are not known: Alexstrasza sends the mounts as she does for 2136, Malfurion that of the Firelands (estimate).
-- The subject is the title of the achievement (client data), the letter stays empty
DELETE FROM `achievement_reward` WHERE `ID` IN (4845, 4853, 5506, 5828, 6169);
INSERT INTO `achievement_reward` (`ID`, `TitleA`, `TitleH`, `ItemID`, `Sender`, `Subject`, `Text`, `MailTemplateID`) VALUES
(4845, 0, 0, 62900, 26917, 'Glory of the Cataclysm Hero', '', 0),
(4853, 0, 0, 62901, 26917, 'Glory of the Cataclysm Raider', '', 0),
(5506, 227, 227, 0, 0, '', '', 0),
(5828, 0, 0, 69230, 39857, 'Glory of the Firelands Raider', '', 0),
(6169, 0, 0, 77068, 26917, 'Glory of the Dragon Soul Raider', '', 0);

DELETE FROM `achievement_reward_locale` WHERE `ID` IN (4845, 4853, 5828, 6169) AND `Locale` = 'koKR';
INSERT INTO `achievement_reward_locale` (`ID`, `Locale`, `Subject`, `Text`) VALUES
(4845, 'koKR', '영예의 대격변 영웅', ''),
(4853, 'koKR', '영예의 대격변 공격대원', ''),
(5828, 'koKR', '영예의 불의 땅 공격대원', ''),
(6169, 'koKR', '영예의 용의 영혼 공격대원', '');

-- Trial of the Champion was closed to players ("broken instance"). Its events were rebuilt in 2026_12_23, the whole dungeon runs
-- from the first joust to the Black Knight. Open it again, or 3778, 3802, 3803, 3804, 4296, 4297, 4298, 5110 and 5111 stay impossible.
DELETE FROM `disables` WHERE `sourceType`=2 AND `entry`=650;
