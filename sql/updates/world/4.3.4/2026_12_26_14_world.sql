-- 5016 Just Can't Get Enough, 5017 Twilight Zone, 5019 Alone in the Darkness (Guild Editions): the client data of these criteria only asks for the kill of the boss by a guild group.
-- The special conditions of the texts (18 abominations, all three drakes alive, no help by the keepers) are checked by the scripts of the player versions 2184/2185 and 2051/2054
-- and by a new script in boss_yogg_saron.cpp
DELETE FROM `achievement_criteria_data` WHERE `criteria_id` IN (14241, 14242, 14243) AND `type` = 11;
INSERT INTO `achievement_criteria_data` (`criteria_id`, `type`, `value1`, `value2`, `ScriptName`) VALUES
(14241, 11, 0, 0, 'achievement_just_cant_get_enough'),
(14242, 11, 0, 0, 'achievement_twilight_zone'),
(14243, 11, 0, 0, 'achievement_yogg_saron_no_keepers');

-- Guild vendor conditions of all 14 guild vendors
-- 65362 Guild Page (Horde): reward of 5179 Alliance Slayer. 5031 Horde Slayer is an Alliance achievement, no Horde guild could ever buy the item
UPDATE `conditions` SET `ConditionValue1` = 5179 WHERE `SourceTypeOrReferenceId` = 23 AND `SourceEntry` = 65362 AND `ConditionTypeOrReference` = 17 AND `ConditionValue1` = 5031;
-- 65363/65364 Guild Herald, reward of 5201 Profit Sharing: 65363 is the Alliance item and 65364 the Horde item (Flags2 of Item-sparse, same as in guild_rewards), the team conditions were the wrong way round
UPDATE `conditions` SET `ConditionValue1` = 469 WHERE `SourceTypeOrReferenceId` = 23 AND `SourceEntry` = 65363 AND `ConditionTypeOrReference` = 6 AND `ConditionValue1` = 67;
UPDATE `conditions` SET `ConditionValue1` = 67 WHERE `SourceTypeOrReferenceId` = 23 AND `SourceEntry` = 65364 AND `ConditionTypeOrReference` = 6 AND `ConditionValue1` = 469;
-- 63138 Dark Phoenix Hatchling: reward of both United Nations achievements, 5812 (Alliance) and 5892 (Horde)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceEntry` = 63138 AND `ElseGroup` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`)
SELECT DISTINCT 23, `entry`, 63138, 0, 1, 5, 0, 1168, 128, 0, 0, 0, 0, '', 'Guild vendor - Dark Phoenix Hatchling - exalted with the guild' FROM `npc_vendor` WHERE `item` = 63138 AND `type` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`)
SELECT DISTINCT 23, `entry`, 63138, 0, 1, 17, 0, 5892, 0, 0, 0, 0, 0, '', 'Guild vendor - Dark Phoenix Hatchling - guild achievement United Nations (Horde)' FROM `npc_vendor` WHERE `item` = 63138 AND `type` = 1;

-- 65498 Recipe: Big Cauldron of Battle, reward of 5024: guild_rewards and the vendor conditions have it, but none of the 14 guild vendors sold it.
-- Slot 24 is free on all of them: the update 2020_04_21_00_world.sql, which wrote the lists again, left the row out (it was there since 2012, 082_npc_vendor.sql)
DELETE FROM `npc_vendor` WHERE `item` = 65498 AND `type` = 1;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`, `PlayerConditionID`, `VerifiedBuild`)
SELECT DISTINCT `entry`, 24, 65498, 0, 0, 0, 1, 0, 0 FROM `npc_vendor` WHERE `item` = 65435 AND `type` = 1;

-- 5432-5439 Guild Commander ... Guild High Warlord: the client data of the guild criteria asks for the titles with the bits 164-167 and 177-181, that are the titles 205-208 and 218-222.
-- CharTitles has the 28 rated battleground titles of 4.0 as 195-208 (Alliance) and 209-222 (Horde), next to 193/194 and 223/224 of the same system; 1-28 are the old honor ranks with the same names.
-- 2026_12_26_07_world.sql gives 1-28 for 5330-5357 and 5359 (Knight-Champion), with them no guild could get its achievement. Has to run after these rows were added (each title id + 194, same name)
UPDATE `achievement_reward` SET `TitleA` = `TitleA` + 194 WHERE `ID` BETWEEN 5330 AND 5359 AND `TitleA` BETWEEN 1 AND 14;
UPDATE `achievement_reward` SET `TitleH` = `TitleH` + 194 WHERE `ID` BETWEEN 5330 AND 5359 AND `TitleH` BETWEEN 15 AND 28;
