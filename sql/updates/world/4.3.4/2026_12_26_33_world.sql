-- End Time, Well of Eternity and Hour of Twilight: texts, scenes and conditions like in the original encounters, the quests Archival Purposes, In Unending Numbers and Documenting the Timeways (belongs to the changes in Kalimdor/CavernsOfTime)

-- Hour of Twilight, entrance: the Frozen Servitors of the two ambushes come out of the ice spikes, they do not stand there from the start
DELETE FROM `creature` WHERE `guid` IN (254331, 254332, 254333, 254335) AND `id`=54555;
DELETE FROM `creature` WHERE `guid`=254334 AND `id`=55559;
DELETE FROM `creature_addon` WHERE `guid` IN (254331, 254332, 254333, 254334, 254335);

-- Arcurion: his voice at the two ambushes, separate line before his attack, emotes for the tomb and for the servitors on the cliff
UPDATE `creature_text` SET `TextRange`=3 WHERE `CreatureID`=54590 AND `GroupID` IN (0, 2);
DELETE FROM `creature_text` WHERE `CreatureID`=54590 AND `GroupID`=5 AND `ID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=54590 AND (`GroupID`, `ID`) IN ((7, 0), (8, 0), (9, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54590, 7, 0, 'You''re a mere mortal. It is time you died like one.', 14, 0, 100, 0, 0, 25804, 0, 54495, 0, 'Arcurion - Intro'),
(54590, 8, 0, 'Arcurion begins to freeze Thrall in a block of ice.', 41, 0, 100, 0, 0, 0, 0, 54199, 0, 'Arcurion - Icy Tomb (emote)'),
(54590, 9, 0, 'Twilight forces begin to appear around the canyon''s edges.', 41, 0, 100, 0, 0, 0, 0, 54176, 0, 'Arcurion - Servitors on the cliff (emote)');

-- Thrall leads the players away from Arcurion after they have talked to him
DELETE FROM `creature_text` WHERE `CreatureID`=55779 AND (`GroupID`, `ID`) IN ((10, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55779, 10, 0, 'We''ve been discovered. I know you''re tired, but we cannot keep the Aspects waiting!', 12, 0, 100, 0, 0, 25882, 0, 54294, 0, 'Thrall - Arcurion dead');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=13183 AND `OptionID`=1;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(13183, 1, 0, 'Lead the way.', 54269, 1, 1, 0, 0, 0, 0, NULL, 0, 15595);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=13183 AND `SourceEntry` IN (0, 1);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 13183, 0, 0, 0, 13, 0, 0, 3, 2, 1, 0, 0, '', 'Thrall - Show gossip option if Arcurion is not defeated'),
(15, 13183, 1, 0, 0, 13, 0, 0, 3, 2, 0, 0, 0, '', 'Thrall - Show gossip option if Arcurion is defeated');

-- Thrall in the canyon: he yells at the approaching enemies and at the start of the fight against Asira Dawnslayer
UPDATE `creature_text` SET `Type`=14 WHERE `CreatureID`=54972 AND `GroupID` IN (1, 2, 3, 4, 8);
DELETE FROM `creature_text` WHERE `CreatureID`=55111 AND (`GroupID`, `ID`) IN ((0, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55111, 0, 0, 'Death to all who oppose us!', 14, 0, 100, 22, 0, 0, 0, 53757, 0, 'Twilight Thug - Attack from the ledge');

-- Asira Dawnslayer: one of three lines with each smoke bomb, the mark and the barrier have none
DELETE FROM `creature_text` WHERE `CreatureID`=54968 AND `GroupID` IN (3, 4, 5);
DELETE FROM `creature_text` WHERE `CreatureID`=54968 AND (`GroupID`, `ID`) IN ((3, 0), (3, 1), (3, 2));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54968, 3, 0, 'Now you see me...', 14, 0, 100, 0, 0, 25826, 0, 54828, 0, 'Asira Dawnslayer - Choking Smoke Bomb'),
(54968, 3, 1, 'Surprise.', 14, 0, 100, 0, 0, 25827, 0, 54827, 0, 'Asira Dawnslayer - Choking Smoke Bomb'),
(54968, 3, 2, 'Bye-bye.', 14, 0, 100, 0, 0, 25825, 0, 54826, 0, 'Asira Dawnslayer - Choking Smoke Bomb');

-- Life Warden: slain by Asira Dawnslayer and revived by Thrall
UPDATE `creature_template` SET `ScriptName`='npc_hour_of_twilight_life_warden_slain' WHERE `entry`=55415;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=103947;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 103947, 0, 0, 31, 0, 3, 55415, 0, 0, 0, 0, '', 'Ancestral Spirit - Target Life Warden');

-- Flight to Wyrmrest Temple: the Life Warden talks to his rider, the Twilight Drakes attack
DELETE FROM `creature_text` WHERE `CreatureID`=55549 AND (`GroupID`, `ID`) IN ((0, 0));
DELETE FROM `creature_text` WHERE `CreatureID`=55636 AND (`GroupID`, `ID`) IN ((0, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55549, 0, 0, 'Look there!  It looks as though the Twilight Cultists have brought the Old Gods and their corruption to Wyrmrest.  Hold on tight!', 15, 0, 100, 0, 0, 0, 0, 54036, 0, 'Life Warden - Flight to Wyrmrest Temple'),
(55636, 0, 0, 'Death to all who oppose us!', 14, 0, 100, 22, 0, 0, 0, 53757, 0, 'Twilight Drake - Attack');

-- Way to Wyrmrest Temple: Thrall waits for the players, an emote announces each group of the faceless ones
DELETE FROM `gossip_menu_option` WHERE `MenuID`=13022 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(13022, 0, 0, 'Yes Thrall, lets do this!', 53067, 1, 1, 0, 0, 0, 0, NULL, 0, 15595);
DELETE FROM `creature_text` WHERE `CreatureID`=54634 AND (`GroupID`, `ID`) IN ((0, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54634, 0, 0, 'Spawn of the Old Gods materialize nearby!', 41, 0, 100, 0, 0, 0, 0, 53085, 0, 'Thrall - Faceless ones emerge (emote)');

-- Archbishop Benedictus: complete dialogue with Thrall, emotes and lines of both phases, slay
UPDATE `creature_text` SET `Type`=12, `TextRange`=3 WHERE `CreatureID`=54938 AND `GroupID` IN (0, 1);
UPDATE `creature_text` SET `comment`='Archbishop Benedictus - Wave of Twilight' WHERE `CreatureID`=54938 AND `GroupID`=3 AND `ID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=54938 AND (`GroupID`, `ID`) IN ((5, 0), (6, 0), (7, 0), (8, 0), (9, 0), (10, 0), (10, 1), (11, 0), (12, 0), (13, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54938, 5, 0, 'I suppose it has to be this way, then. If only you''d seen what I''ve seen. THEN you''d understand.', 12, 0, 100, 396, 0, 21410, 0, 53283, 3, 'Archbishop Benedictus - Dialogue with Thrall'),
(54938, 6, 0, 'There is no good. No evil. No Light. There is only POWER!', 12, 0, 100, 396, 0, 21411, 0, 53278, 3, 'Archbishop Benedictus - Dialogue with Thrall'),
(54938, 7, 0, 'We serve the world''s TRUE masters! When their rule begins, we will share in their glory!', 12, 0, 100, 396, 0, 21412, 0, 54755, 3, 'Archbishop Benedictus - Dialogue with Thrall'),
(54938, 8, 0, 'And YOU! We will FEAST on your ashes! Now, DIE!', 14, 0, 100, 396, 0, 21413, 0, 56544, 0, 'Archbishop Benedictus - Attack'),
(54938, 9, 0, 'Witness my POWER!', 14, 0, 100, 396, 0, 21416, 0, 56541, 0, 'Archbishop Benedictus - Twilight Epiphany'),
(54938, 10, 0, 'Light be with you.', 14, 0, 100, 396, 0, 21414, 0, 56539, 0, 'Archbishop Benedictus - Slay'),
(54938, 10, 1, 'Let your faith guide you.', 14, 0, 100, 396, 0, 21415, 0, 56540, 0, 'Archbishop Benedictus - Slay'),
(54938, 11, 0, '|TInterface\\Icons\\ability_vehicle_sonicshockwave.blp:20|t%s summons a |cFFFF0000|Hspell:103678|h[Wave of Virtue]|h|r!', 41, 0, 100, 396, 0, 0, 0, 53877, 0, 'Archbishop Benedictus - Wave of Virtue (emote)'),
(54938, 12, 0, '|TInterface\\Icons\\spell_shadow_twilight.blp:20|t%s begins to cast |cFF006EFD|Hspell:103754|h[Twilight Epiphany]|h|r!', 41, 0, 100, 396, 0, 0, 0, 53904, 0, 'Archbishop Benedictus - Twilight Epiphany (emote)'),
(54938, 13, 0, '|TInterface\\Icons\\spell_fire_twilightfire.blp:20|t%s summons a |cFFFF0000|Hspell:103780|h[Wave of Twilight]|h|r!', 41, 0, 100, 396, 0, 0, 0, 53896, 0, 'Archbishop Benedictus - Wave of Twilight (emote)');

-- Bloodlust of Thrall: only for himself and the players, Arcurion was in range too
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=103834;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 3, 103834, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Bloodlust - Target players'),
(13, 3, 103834, 0, 1, 31, 0, 3, 55779, 0, 0, 0, 0, '', 'Bloodlust - Target Thrall');

-- Echo of Jaina: second line for the start of the fight
DELETE FROM `creature_text` WHERE `CreatureID`=54445 AND (`GroupID`, `ID`) IN ((1, 1));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54445, 1, 1, 'I hate resorting to violence.', 14, 0, 100, 0, 0, 25918, 0, 56572, 0, 'Echo of Jaina - Aggro');

-- Echo of Tyrande: calm lines are said, the emotes of the pools of moonlight and of her spells
UPDATE `creature_text` SET `Type`=12 WHERE `CreatureID`=54544 AND `GroupID` IN (0, 1, 2, 3, 4, 5, 11, 12);
UPDATE `creature_text` SET `TextRange`=3 WHERE `CreatureID`=54544 AND `GroupID` IN (0, 1, 2, 3, 4);
DELETE FROM `creature_text` WHERE `CreatureID`=54544 AND (`GroupID`, `ID`) IN ((13, 0), (14, 0), (15, 0), (16, 0), (17, 0), (18, 0), (19, 0), (20, 0), (21, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54544, 13, 0, 'A pool of moonlight appears!', 41, 0, 100, 0, 0, 0, 0, 53097, 3, 'Echo of Tyrande - First pool of moonlight (emote)'),
(54544, 14, 0, 'A pool of moonlight appears to the west!', 41, 0, 100, 0, 0, 0, 0, 53098, 3, 'Echo of Tyrande - Second pool of moonlight (emote)'),
(54544, 15, 0, 'A pool of moonlight appears to the south!', 41, 0, 100, 0, 0, 0, 0, 53099, 3, 'Echo of Tyrande - Third pool of moonlight (emote)'),
(54544, 16, 0, 'A pool of moonlight appears to the east!', 41, 0, 100, 0, 0, 0, 0, 53101, 3, 'Echo of Tyrande - Fourth pool of moonlight (emote)'),
(54544, 17, 0, 'A pool of moonlight appears to the north!', 41, 0, 100, 0, 0, 0, 0, 53100, 3, 'Echo of Tyrande - Fifth pool of moonlight (emote)'),
(54544, 18, 0, 'The moonlight fades into darkness!', 41, 0, 100, 0, 0, 0, 0, 53102, 3, 'Echo of Tyrande - Moonlight fades (emote)'),
(54544, 19, 0, 'A pool of dark moonlight appears nearby!', 41, 0, 100, 0, 0, 0, 0, 53110, 3, 'Echo of Tyrande - Dark moonlight (emote)'),
(54544, 20, 0, '|TInterface\\Icons\\ability_druid_lunarguidance.blp:20|t Tyrande gains |cFFFF0000|Hspell:102472|h[Lunar Guidance]|h|r!', 41, 0, 100, 0, 0, 0, 0, 53167, 0, 'Echo of Tyrande - Lunar Guidance (emote)'),
(54544, 21, 0, '|TInterface\\Icons\\ability_druid_starfall.blp:20|t |cFFFF0000|Hspell:102241|h[Tears of Elune]|h|r begin to rain from the sky!', 41, 0, 100, 0, 0, 0, 0, 53160, 0, 'Echo of Tyrande - Tears of Elune (emote)');

-- Well of Eternity: scripts for the burning giant and the riders of the Highguard
UPDATE `creature_template` SET `ScriptName`='npc_well_of_eternity_abyssal_doombringer' WHERE `entry`=55510;
UPDATE `creature_template` SET `ScriptName`='npc_well_of_eternity_highguard_shadowbat' WHERE `entry`=57117;

-- Mannoroth: the demons of the portal cannot crit
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|0x20000 WHERE `entry` IN (56001, 56002, 55739, 57410);

-- Mannoroth: the two Dreadlord Debilitators only appear during the encounter
DELETE FROM `creature` WHERE `guid` IN (358981, 358982) AND `id`=55762;
DELETE FROM `creature_addon` WHERE `guid` IN (358981, 358982);

-- Mannoroth: target of Nether Tear
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=105041;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 105041, 0, 0, 31, 0, 3, 56087, 0, 0, 0, 0, '', 'Nether Tear - Target Portal to the Twisting Nether');

-- Mannoroth: the call of the Debilitators is not a slay line, emotes of the encounter
DELETE FROM `creature_text` WHERE `CreatureID`=54969 AND `GroupID`=5 AND `ID`=3;
DELETE FROM `creature_text` WHERE `CreatureID`=54969 AND (`GroupID`, `ID`) IN ((8, 0), (9, 0), (10, 0), (11, 0), (12, 0), (13, 0), (14, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54969, 8, 0, '[Demonic] Amanare maev il azgalada zila ashj ashj zila enkil!', 14, 0, 100, 0, 0, 26488, 0, 56644, 0, 'Mannoroth - Dreadlord Debilitators'),
(54969, 9, 0, 'Varo''then''s magical sword falls to the ground!', 41, 0, 100, 0, 0, 0, 0, 54255, 0, 'Mannoroth - The sword of Varo''then falls (emote)'),
(54969, 10, 0, 'A massive demonic portal opens nearby!', 41, 0, 100, 0, 0, 0, 0, 54260, 0, 'Mannoroth - The portal opens (emote)'),
(54969, 11, 0, 'Felguard pour forth from the demon portal!', 41, 0, 100, 0, 0, 0, 0, 54606, 0, 'Mannoroth - Felguard (emote)'),
(54969, 12, 0, 'Doomguard pour forth from the demon portal!', 41, 0, 100, 0, 0, 0, 0, 54607, 0, 'Mannoroth - Doomguard (emote)'),
(54969, 13, 0, 'Infernals rain from the sky!', 41, 0, 100, 0, 0, 0, 0, 54608, 0, 'Mannoroth - Infernals (emote)'),
(54969, 14, 0, '|TInterface\\Icons\\spell_fire_felrainoffire.blp:20|t%s begins to cast |cFFFF0000|Hspell:88972|h[Fel Firestorm]|h|r!', 41, 0, 100, 0, 0, 0, 0, 48107, 0, 'Mannoroth - Fel Firestorm (emote)');

-- Illidan Stormrage at the Well: the line in front of the giant is no random line, missing lines and emotes
DELETE FROM `creature_text` WHERE `CreatureID`=55532 AND `GroupID`=3 AND `ID`=2;
DELETE FROM `creature_text` WHERE `CreatureID`=55532 AND (`GroupID`, `ID`) IN ((15, 0), (16, 0), (17, 0), (18, 0), (19, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55532, 15, 0, 'Oh this will be fun...', 12, 0, 100, 0, 0, 26089, 0, 54112, 0, 'Illidan Stormrage - In front of the Abyssal Doombringer'),
(55532, 16, 0, '[Demonic] Revos ill ok mordanas archim maz naztheros! Archim xi ante maz-re mishun te nagas!', 14, 0, 100, 0, 0, 26097, 0, 54266, 0, 'Illidan Stormrage - Gift of Sargeras 3'),
(55532, 17, 0, '|TInterface\\Icons\\ability_mage_conjurewater11.blp:20|t Illidan douses himself with the |cFFFF0000|Hspell:103952|h[Waters of Eternity]|h|r!', 41, 0, 100, 0, 0, 0, 0, 54155, 0, 'Illidan Stormrage - Waters of Eternity (emote)'),
(55532, 18, 0, 'They are not where they appear to be!  Strike in an area, it is the only way to uncover the real one!', 12, 0, 100, 0, 0, 26093, 0, 54121, 3, 'Illidan Stormrage - Highguard Elites'),
(55532, 19, 0, 'The artifact!', 14, 0, 100, 0, 0, 26059, 0, 56630, 0, 'Illidan Stormrage - The artifact');

-- Tyrande Whisperwind at the Well: two different lines during the Gift of Sargeras, missing line and emotes
DELETE FROM `creature_text` WHERE `CreatureID`=55524 AND `GroupID`=7 AND `ID`=1;
DELETE FROM `creature_text` WHERE `CreatureID`=55524 AND (`GroupID`, `ID`) IN ((13, 0), (14, 0), (15, 0), (16, 0), (17, 0), (18, 0), (19, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55524, 13, 0, 'No! Illidan!', 12, 0, 100, 0, 0, 26002, 0, 54265, 3, 'Tyrande Whisperwind - Gift of Sargeras 2'),
(55524, 14, 0, '|TInterface\\Icons\\spell_nature_moonglow.blp:20|t Tyrande gains the |cFFFF0000|Hspell:103917|h[Blessing of Elune]|h|r!', 41, 0, 100, 0, 0, 0, 0, 54153, 0, 'Tyrande Whisperwind - Blessing of Elune (emote)'),
(55524, 15, 0, 'Tyrande is overwhelmed! Use the Blessing of Elune to drive the demons back!', 41, 0, 100, 0, 0, 0, 0, 54233, 0, 'Tyrande Whisperwind - Overwhelmed (emote)'),
(55524, 16, 0, 'Tyrande can hold her own once again!', 41, 0, 100, 0, 0, 0, 0, 54236, 0, 'Tyrande Whisperwind - Recovered (emote)'),
(55524, 17, 0, 'Tyrande is imbued with the shining light of the Moon Goddess!', 41, 0, 100, 0, 0, 0, 0, 54268, 0, 'Tyrande Whisperwind - Hand of Elune (emote)'),
(55524, 18, 0, 'Tyrande collapses!  The Light of Elune winks out!', 41, 0, 100, 0, 0, 0, 0, 54263, 0, 'Tyrande Whisperwind - Collapses (emote)'),
(55524, 19, 0, 'I cannot strike them!  What is this demon magic?', 12, 0, 100, 0, 0, 25996, 0, 54120, 3, 'Tyrande Whisperwind - Highguard Elites');

-- Chromie at the Well
DELETE FROM `creature_text` WHERE `CreatureID`=57913 AND (`GroupID`, `ID`) IN ((0, 0), (1, 0), (2, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(57913, 0, 0, 'Did I miss anything? Oh WOW!', 12, 0, 100, 0, 0, 0, 0, 56599, 0, 'Chromie - Arrival'),
(57913, 1, 0, 'We''ve gathered up some items from this time period. I hope this helps!', 12, 0, 100, 0, 0, 0, 0, 56645, 0, 'Chromie - Minor Cache of the Aspects'),
(57913, 2, 0, 'The Dragon Soul''s link to the portal has been broken!  The Soul plummets downwards towards the Well!', 41, 0, 100, 0, 0, 0, 0, 54273, 0, 'Chromie - The link of the Dragon Soul is broken (emote)');

-- Well of Eternity: the demons that march from the palace to the portals
UPDATE `creature_template` SET `ScriptName`='npc_well_of_eternity_marching_demon' WHERE `entry`=54500;
DELETE FROM `spell_script_names` WHERE `spell_id`=110121;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (110121, 'spell_well_of_eternity_disperse_demons');

-- Targets of the Shadow Barrier of Illidan: the stalkers on the way of the demons, the smoke hits the demons
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (104400, 110121);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 104400, 0, 0, 31, 0, 3, 54506, 0, 0, 0, 0, '', 'Shadow Barrier - Target Well of Eternity Stalker'),
(13, 1, 110121, 0, 0, 31, 0, 3, 54500, 0, 0, 0, 0, '', 'Disperse Demons - Target Legion Demon');

-- Peroth'arn speaks, he does not yell; missing lines and emotes
UPDATE `creature_text` SET `Type`=12 WHERE `CreatureID`=55085 AND `GroupID` IN (0, 1, 2, 3, 4, 5, 6, 7, 10, 11, 13);
DELETE FROM `creature_text` WHERE `CreatureID`=55085 AND `GroupID`=12 AND `ID`=1;
DELETE FROM `creature_text` WHERE `CreatureID`=55085 AND (`GroupID`, `ID`) IN ((8, 0), (9, 0), (12, 0), (14, 0), (15, 0), (16, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55085, 8, 0, 'The shadows serve ME, now...', 12, 0, 100, 0, 0, 26133, 0, 54816, 0, 'Peroth''arn - The hunt begins'),
(55085, 9, 0, 'The Eyes of Peroth''arn are looking for you.', 41, 0, 100, 0, 0, 0, 0, 55984, 0, 'Peroth''arn - Eyes of Peroth''arn (emote)'),
(55085, 12, 0, 'You dare deny me?!', 12, 0, 100, 0, 0, 26116, 0, 54777, 0, 'Peroth''arn - Nobody found'),
(55085, 14, 0, 'ENOUGH! It is time to end this game!', 12, 0, 100, 0, 0, 26117, 0, 54812, 0, 'Peroth''arn - Endless Frenzy'),
(55085, 15, 0, '%s vanishes into the shadows!', 41, 0, 100, 0, 0, 0, 0, 55983, 0, 'Peroth''arn - Vanishes (emote)'),
(55085, 16, 0, '%s ambushes his helpless prey!', 41, 0, 100, 0, 0, 0, 0, 56047, 0, 'Peroth''arn - Ambush (emote)');

-- Illidan Stormrage in the courtyard
UPDATE `creature_text` SET `Type`=12 WHERE `CreatureID`=55500 AND `GroupID`=12;
DELETE FROM `creature_text` WHERE `CreatureID`=55500 AND (`GroupID`, `ID`) IN ((0, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55500, 0, 0, 'Over here, in the shadows.', 12, 0, 100, 0, 0, 26076, 0, 54274, 0, 'Illidan Stormrage - Greeting');
DELETE FROM `creature_text` WHERE `CreatureID`=55500 AND `GroupID`=16;
DELETE FROM `creature_text` WHERE `CreatureID`=55500 AND (`GroupID`, `ID`) IN ((3, 1), (13, 0), (17, 0), (18, 0), (19, 0), (20, 0), (20, 1), (21, 0), (22, 0), (23, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55500, 3, 1, 'So many demons, not enough time.', 12, 0, 100, 0, 0, 26066, 0, 54288, 0, 'Illidan Stormrage - On the stairs'),
(55500, 13, 0, 'My strength returns.', 12, 0, 100, 0, 0, 26102, 0, 54832, 0, 'Illidan Stormrage - After the ambush'),
(55500, 17, 0, 'Come with me if you''d like to live long enough to see me save this world!', 12, 0, 100, 0, 0, 26065, 0, 54284, 0, 'Illidan Stormrage - Start 3'),
(55500, 18, 0, 'I will hold them back so we can get past. Be ready.', 12, 0, 100, 0, 0, 26063, 0, 54297, 0, 'Illidan Stormrage - Shadow Barrier'),
(55500, 19, 0, 'My magic is fading. I''m going through!', 12, 0, 100, 0, 0, 26064, 0, 54299, 0, 'Illidan Stormrage - Shadow Barrier fades'),
(55500, 20, 0, 'They will get what they deserve, in due time.', 12, 0, 100, 0, 0, 26067, 0, 54292, 0, 'Illidan Stormrage - After the first portal'),
(55500, 20, 1, 'They come endlessly from the palace.', 12, 0, 100, 0, 0, 26069, 0, 54510, 0, 'Illidan Stormrage - After the first portal'),
(55500, 21, 0, 'The stench of sulfur and brimstone... These portals are as foul as the demons themselves.', 12, 0, 100, 0, 0, 26070, 0, 54512, 0, 'Illidan Stormrage - After the second portal'),
(55500, 22, 0, 'The demons are no longer pouring from the palace. We can move ahead.', 12, 0, 100, 0, 0, 26074, 0, 54572, 0, 'Illidan Stormrage - The way to the palace is clear'),
(55500, 23, 0, 'Return to the shadows!', 12, 0, 100, 0, 0, 26048, 0, 54831, 0, 'Illidan Stormrage - Peroth''arn vanishes');

-- Guardian Demon
DELETE FROM `creature_text` WHERE `CreatureID`=54927 AND (`GroupID`, `ID`) IN ((0, 0), (1, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54927, 0, 0, 'There! Go! GO!!!', 14, 0, 100, 0, 0, 26038, 0, 53405, 0, 'Guardian Demon - Crystal destroyed'),
(54927, 1, 0, 'The portal is closing! Hurry!', 14, 0, 100, 0, 0, 26037, 0, 53406, 0, 'Guardian Demon - Portal closing');

-- Queen Azshara: the greeting belongs to the pull, the line of the imperfect is a slay line
DELETE FROM `creature_text` WHERE `CreatureID`=54853 AND `GroupID`=1;
DELETE FROM `creature_text` WHERE `CreatureID`=54853 AND (`GroupID`, `ID`) IN ((8, 3));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54853, 8, 3, 'To prepare for a world of perfection, the imperfect must be swept away.', 14, 0, 100, 0, 0, 26020, 0, 53304, 0, 'Queen Azshara - Slay');
UPDATE `creature_text` SET `Type`=12 WHERE `CreatureID`=54853 AND `GroupID`=11;
DELETE FROM `creature_text` WHERE `CreatureID`=54853 AND (`GroupID`, `ID`) IN ((12, 0));
DELETE FROM `creature_text` WHERE `CreatureID`=57117 AND (`GroupID`, `ID`) IN ((0, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54853, 12, 0, '%s begins to transform everybody into puppets! You must interrupt her!', 41, 0, 100, 0, 0, 0, 0, 54845, 0, 'Queen Azshara - Total Obedience (emote)'),
(57117, 0, 0, 'At your side, my queen!', 14, 0, 100, 0, 0, 26136, 0, 55912, 0, 'Shadowbat - Azshara leaves');

-- Well of Eternity: the bronze drakes carry the players past the Dragon Soul to the Well
UPDATE `creature_template` SET `ScriptName`='npc_well_of_eternity_bronze_drake' WHERE `entry`=57107;
UPDATE `creature_template` SET `ScriptName`='npc_well_of_eternity_dragon_soul' WHERE `entry`=55078;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=57107;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES (57107, 46598, 1, 0);
-- A second click would throw the passenger off
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=57107 AND `SourceEntry`=46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 57107, 46598, 0, 0, 1, 1, 46598, 0, 0, 1, 0, 0, '', 'Bronze Drake - Only without a passenger');
DELETE FROM `creature_text` WHERE `CreatureID`=55078 AND (`GroupID`, `ID`) IN ((0, 0));
DELETE FROM `creature_text` WHERE `CreatureID`=55393 AND (`GroupID`, `ID`) IN ((0, 0), (1, 0));
DELETE FROM `creature_text` WHERE `CreatureID`=55394 AND (`GroupID`, `ID`) IN ((0, 0), (1, 0), (2, 0));
DELETE FROM `creature_text` WHERE `CreatureID`=55400 AND (`GroupID`, `ID`) IN ((0, 0), (1, 0), (2, 0));
DELETE FROM `creature_text` WHERE `CreatureID`=57107 AND (`GroupID`, `ID`) IN ((0, 0), (1, 0), (2, 0), (3, 0), (4, 0), (5, 0));
DELETE FROM `creature_text` WHERE `CreatureID`=57201 AND (`GroupID`, `ID`) IN ((0, 0), (1, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(57107, 0, 0, 'It is them!', 14, 0, 100, 0, 0, 26030, 0, 55913, 0, 'Bronze Drake - Arrival 1'),
(57107, 1, 0, 'Heroes! We have been sent by Nozdormu! Quickly, on our backs, we must get you to the Dragon Soul!', 14, 0, 100, 0, 0, 26032, 0, 55914, 0, 'Bronze Drake - Arrival 2'),
(57107, 2, 0, 'Sister, look! The artifact is surrounded by an aura of darkness!', 14, 0, 100, 0, 0, 26031, 0, 55915, 0, 'Bronze Drake - Flight 1'),
(57107, 3, 0, 'The aspects!', 14, 0, 100, 0, 0, 26033, 0, 55916, 0, 'Bronze Drake - Flight 2'),
(57107, 4, 0, 'The Old Gods protect the Soul!', 14, 0, 100, 0, 0, 26035, 0, 55917, 0, 'Bronze Drake - Flight 3'),
(57107, 5, 0, 'The link to the portal must be broken! Quickly, to Stormrage!', 14, 0, 100, 0, 0, 26036, 0, 55918, 0, 'Bronze Drake - Flight 4'),
(55078, 0, 0, 'A dark force from within the Dragon Soul reacts violently to the cleansing!', 41, 0, 100, 0, 0, 0, 0, 56001, 0, 'The Dragon Soul - Cleansing (emote)'),
(55394, 0, 0, 'Come sister, it is time to end this. We will cleanse the Dragon Soul of the Old Gods'' dark influence!', 14, 0, 100, 0, 0, 26508, 0, 55966, 0, 'Alexstrasza - Cleansing'),
(55394, 1, 0, 'Neltharion! What have you done? You have doomed us all to the madness of the Old Gods!', 14, 0, 100, 0, 0, 26509, 0, 55969, 0, 'Alexstrasza - Neltharion'),
(55394, 2, 0, 'The power of the Soul is tearing him apart!', 14, 0, 100, 0, 0, 26510, 0, 55972, 0, 'Alexstrasza - The power of the Soul'),
(55393, 0, 0, 'It is too powerful!', 14, 0, 100, 0, 0, 26150, 0, 55967, 0, 'Ysera - Cleansing'),
(55393, 1, 0, 'He is lost to us, sister. He is Neltharion no longer.', 14, 0, 100, 0, 0, 26151, 0, 55971, 0, 'Ysera - Neltharion'),
(55400, 0, 0, 'How DARE you touch my creation?! It is mine...mine...MINE!', 14, 0, 100, 0, 0, 26107, 0, 55968, 0, 'Neltharion - Arrival'),
(55400, 1, 0, 'IT IS MINE!!', 14, 0, 100, 0, 0, 26108, 0, 55970, 0, 'Neltharion - Mine'),
(55400, 2, 0, 'I WILL NOT BE DENIED!', 14, 0, 100, 0, 0, 26109, 0, 55974, 0, 'Neltharion - Denied'),
(57201, 0, 0, 'Nooooo...away...', 14, 0, 100, 0, 0, 26110, 0, 55973, 0, 'An Unknown Evil - No'),
(57201, 1, 0, 'AWAY!', 14, 0, 100, 0, 0, 26111, 0, 55975, 0, 'An Unknown Evil - Away');

-- Well of Eternity: Nozdormu calls the players to the time portal once the Dragon Soul is safe
DELETE FROM `creature_text` WHERE `CreatureID`=56102 AND (`GroupID`, `ID`) IN ((4, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56102, 4, 0, 'The Dragon Soul is safe once again. Quickly, into the time portal, before this world sunders!', 14, 0, 100, 0, 0, 25960, 0, 54272, 3, 'Nozdormu - Well of Eternity - The Dragon Soul is safe');

-- Well of Eternity: Illidan absorbs the fel energy of Peroth'arn when he interrupts Drain Essence
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (105543, 105546);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 3, 105543, 0, 0, 31, 0, 3, 55085, 0, 0, 0, 0, '', 'Absorb Fel Energy - Target Peroth''arn'),
(13, 1, 105546, 0, 0, 31, 0, 3, 55085, 0, 0, 0, 0, '', 'Shadow Bolt (Absorb Fel Energy) - Target Peroth''arn');

-- Well of Eternity: these lines are says, not yells (and the other way round), as the chat windows of three recordings show
UPDATE `creature_text` SET `Type`=14 WHERE `CreatureID`=54853 AND `GroupID`=0;
UPDATE `creature_text` SET `Type`=12, `TextRange`=3 WHERE `CreatureID`=55419 AND `GroupID` IN (2, 3);
UPDATE `creature_text` SET `Type`=12, `TextRange`=3 WHERE `CreatureID`=55524 AND `GroupID` IN (3, 6, 7, 8);
UPDATE `creature_text` SET `Type`=12, `TextRange`=3 WHERE `CreatureID`=55532 AND `GroupID` IN (6, 7);
UPDATE `creature_text` SET `Type`=14 WHERE `CreatureID`=55570 AND `GroupID` IN (3, 5);

-- Illidan Stormrage in the courtyard: the line about his magic belongs to the interruption of Drain Essence, the other one to the start of the fight; two attack lines were missing
DELETE FROM `creature_text` WHERE `CreatureID`=55500 AND (`GroupID`, `ID`) IN ((5, 3), (5, 4), (24, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55500, 5, 3, 'Cut this one down from the shadows.', 12, 0, 100, 0, 0, 26071, 0, 54514, 0, 'Illidan Stormrage - Attack 4'),
(55500, 5, 4, 'Explain your presence.', 12, 0, 100, 0, 0, 26080, 0, 54835, 0, 'Illidan Stormrage - Attack 5'),
(55500, 24, 0, 'Your magic is pathetic. Let me show you mine.', 12, 0, 100, 0, 0, 26053, 0, 54775, 3, 'Illidan Stormrage - Interrupts Drain Essence');
UPDATE `creature_text` SET `TextRange`=3, `comment`='Illidan Stormrage - Fight against Peroth''arn' WHERE `CreatureID`=55500 AND `GroupID`=12;

-- Quests 30097 (Archival Purposes) and 30104 (Documenting the Timeways): Alurmi's Vessel archives the information of the fallen on its own
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_q30097_q30104_archive';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(109265, 'spell_q30097_q30104_archive'),
(109270, 'spell_q30097_q30104_archive'),
(109273, 'spell_q30097_q30104_archive'),
(109277, 'spell_q30097_q30104_archive'),
(109283, 'spell_q30097_q30104_archive'),
(109287, 'spell_q30097_q30104_archive'),
(109291, 'spell_q30097_q30104_archive');

-- Alurmi waits beside Nozdormu at the entrance of the Well of Eternity
DELETE FROM `creature` WHERE `guid`=409550;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(409550, 57864, 939, 5788, 5993, 2, 169, 0, 0, 3234.9, -4988.4, 194.177, 5.063, 7200, 0, 0, 1, 0, 0);

-- She offers each of her quests only in the dungeon it belongs to
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (30097, 30104);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 30097, 0, 0, 22, 0, 938, 0, 0, 0, 0, 0, '', 'Quest Archival Purposes - only in the End Time'),
(19, 0, 30104, 0, 0, 22, 0, 939, 0, 0, 0, 0, 0, '', 'Quest Documenting the Timeways - only in the Well of Eternity');
