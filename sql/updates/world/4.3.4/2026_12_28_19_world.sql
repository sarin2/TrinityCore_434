-- Black Temple: repairs of the repair stage (map 564)

-- Shade of Akama: Akama can be killed by the Shade, the fight is lost with him (StaticFlags 0x8 kept him at 1 health)
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` = 23191;

-- Shade of Akama: the adds which come without limit give no reputation
DELETE FROM `creature_onkill_reward` WHERE `creature_id` IN (23216, 23524);

-- Shade of Akama: the Ashtongue Spiritbinders may also heal the Shade
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` IN (42317, 42318) AND `SourceId` = 0 AND `ElseGroup` = 13;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 42317, 0, 13, 31, 0, 3, 22841, 0, 0, 0, 0, '', 'Spirit Heal - Target Shade of Akama'),
(13, 1, 42318, 0, 13, 31, 0, 3, 22841, 0, 0, 0, 0, '', 'Spirit Heal - Target Shade of Akama');

-- Reliquary of Souls: "%s seethes in anger!" of the Essence of Anger is a boss emote, not a yell
UPDATE `creature_text` SET `Type` = 41 WHERE `CreatureID` = 23420 AND `GroupID` = 3 AND `ID` = 0;

-- Akama says a second line after the death of the Illidari Council
DELETE FROM `creature_text` WHERE `CreatureID` = 23089 AND `GroupID` = 9;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(23089, 9, 0, 'Those who''ve defiled this temple have all been defeated.  All but one!', 12, 0, 100, 0, 0, 0, 0, 21518, 0, 'SAY_AKAMA_DEFEATED');

-- Ashtongue Deathsworn: 250 reputation for every member of the Illidari Council, 500 for Illidan Stormrage
DELETE FROM `creature_onkill_reward` WHERE `creature_id` IN (22917, 22949, 22950, 22951, 22952);
INSERT INTO `creature_onkill_reward` (`creature_id`, `RewOnKillRepFaction1`, `RewOnKillRepFaction2`, `MaxStanding1`, `IsTeamAward1`, `RewOnKillRepValue1`, `MaxStanding2`, `IsTeamAward2`, `RewOnKillRepValue2`, `TeamDependent`, `CurrencyId1`, `CurrencyId2`, `CurrencyId3`, `CurrencyCount1`, `CurrencyCount2`, `CurrencyCount3`) VALUES
(22917, 1012, 0, 7, 0, 500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(22949, 1012, 0, 7, 0, 250, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(22950, 1012, 0, 7, 0, 250, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(22951, 1012, 0, 7, 0, 250, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(22952, 1012, 0, 7, 0, 250, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

-- Trash without a script: abilities of the Ashtongue Primalist, Storm Fury, Enslaved Servant, Ashtongue Stalker and Hungering Soul Fragment
-- and the charge of the Ashtongue Feral Spirit. All times are ESTIMATES. Storm Blink (39581) is left out, its effect is not known.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (22847, 22848, 22965, 23374, 23401) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND (`entryorguid` IN (22847, 22848, 22965, 23374, 23401) OR (`entryorguid` = 22849 AND `id` = 1));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(22847, 0, 0, 0, 9, 0, 100, 0, 5, 30, 2300, 3900, 0, 11, 41188, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ashtongue Primalist - Within 5-30 Range - Cast Shoot'),
(22847, 0, 1, 0, 0, 0, 100, 0, 5000, 8000, 12000, 16000, 0, 11, 41187, 0, 0, 0, 0, 0, 5, 30, 1, 0, 0, 0, 0, 0, 'Ashtongue Primalist - In Combat - Cast Multi-Shot'),
(22847, 0, 2, 0, 0, 0, 100, 0, 8000, 12000, 20000, 28000, 0, 11, 41186, 0, 0, 0, 0, 0, 6, 35, 1, 0, 0, 0, 0, 0, 'Ashtongue Primalist - In Combat - Cast Wyvern Sting'),
(22847, 0, 3, 0, 0, 0, 100, 0, 9000, 13000, 15000, 20000, 0, 11, 39584, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ashtongue Primalist - In Combat - Cast Sweeping Wing Clip'),
(22848, 0, 0, 0, 0, 0, 100, 0, 4000, 8000, 18000, 24000, 0, 11, 39580, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Storm Fury - In Combat - Cast Lightning Cloud'),
(22849, 0, 1, 0, 0, 0, 100, 0, 5000, 10000, 30000, 40000, 0, 11, 39575, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ashtongue Feral Spirit - In Combat - Cast Charge Frenzy'),
(22965, 0, 0, 0, 0, 0, 100, 0, 4000, 7000, 14000, 20000, 0, 11, 41388, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Enslaved Servant - In Combat - Cast Uppercut'),
(22965, 0, 1, 0, 0, 0, 100, 0, 8000, 12000, 18000, 25000, 0, 11, 41389, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Enslaved Servant - In Combat - Cast Kidney Shot'),
(23374, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 6000, 9000, 0, 11, 41189, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ashtongue Stalker - In Combat - Cast Instant Poison'),
(23374, 0, 1, 0, 0, 0, 100, 0, 4000, 7000, 14000, 18000, 0, 11, 41190, 0, 0, 0, 0, 0, 5, 40, 1, 1, 0, 0, 0, 0, 'Ashtongue Stalker - In Combat - Cast Mind-numbing Poison'),
(23374, 0, 2, 0, 0, 0, 100, 0, 9000, 14000, 25000, 35000, 0, 11, 34654, 0, 0, 0, 0, 0, 5, 10, 1, 0, 0, 0, 0, 0, 'Ashtongue Stalker - In Combat - Cast Blind'),
(23401, 0, 0, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 11, 41248, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hungering Soul Fragment - On Reset - Cast Consuming Strikes');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_ashtongue_feral_spirit_charge_frenzy', 'spell_soul_fragment_consuming_strikes');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(39575, 'spell_ashtongue_feral_spirit_charge_frenzy'),
(41248, 'spell_soul_fragment_consuming_strikes');

-- Bonechewer Shield Disciple (Throw Shield) and Bonechewer Behemoth (Fiery Comet): the spells have a minimum range, the tank is always too close
UPDATE `smart_scripts` SET `target_type` = 6, `target_param1` = 45, `target_param2` = 1 WHERE `source_type` = 0 AND `entryorguid` = 23236 AND `id` = 0 AND `action_param1` = 41213;
UPDATE `smart_scripts` SET `target_type` = 6, `target_param1` = 40, `target_param2` = 1 WHERE `source_type` = 0 AND `entryorguid` = 23196 AND `id` = 0 AND `action_param1` = 41277;

-- Dragonmaw Wyrmcaller: order to the scouts (how often is an ESTIMATE)
DELETE FROM `creature_text` WHERE `CreatureID` = 22960 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(22960, 0, 0, 'Scout the area and report anything you see!', 14, 0, 100, 0, 0, 0, 0, 20814, 0, 'Dragonmaw Wyrmcaller');
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 22960 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(22960, 0, 3, 0, 1, 0, 100, 0, 60000, 240000, 300000, 600000, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dragonmaw Wyrmcaller - Out of Combat - Say Line 0');

-- Shadowmoon Weapon Master: he also announces his first two stances
DELETE FROM `creature_text` WHERE `CreatureID` = 23049 AND `GroupID` IN (1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(23049, 1, 0, 'Battle Stance! Prepare for an offensive rush!', 12, 0, 100, 0, 0, 0, 0, 21441, 0, 'Shadowmoon Weapon Master'),
(23049, 2, 0, 'Defensive Stance! Shield yourself against their blows and strike back!', 12, 0, 100, 0, 0, 0, 0, 21444, 0, 'Shadowmoon Weapon Master');
UPDATE `smart_scripts` SET `link` = 11 WHERE `source_type` = 0 AND `entryorguid` = 23049 AND `id` = 3;
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 23049 AND `id` IN (10, 11);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(23049, 0, 10, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadowmoon Weapon Master - On Aggro - Say Line 1'),
(23049, 0, 11, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shadowmoon Weapon Master - Between 0-70% Health - Say Line 2');

-- Dragonmaw Sky Stalker: the height was a copy of the y coordinate, its path is at 182
UPDATE `creature` SET `position_z` = 182.1 WHERE `guid` = 54254 AND `id` = 23030 AND `map` = 564;

-- Dragon Turtle: the same reputation as the other creatures before High Warlord Naj'entus
DELETE FROM `creature_onkill_reward` WHERE `creature_id` = 22885;
INSERT INTO `creature_onkill_reward` (`creature_id`, `RewOnKillRepFaction1`, `RewOnKillRepFaction2`, `MaxStanding1`, `IsTeamAward1`, `RewOnKillRepValue1`, `MaxStanding2`, `IsTeamAward2`, `RewOnKillRepValue2`, `TeamDependent`, `CurrencyId1`, `CurrencyId2`, `CurrencyId3`, `CurrencyCount1`, `CurrencyCount2`, `CurrencyCount3`) VALUES
(22885, 1012, 0, 7, 0, 15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
