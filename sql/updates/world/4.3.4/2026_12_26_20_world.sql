-- ======================================================================================================================
-- Quest stories behind the zone quest achievements of Northrend and Outland
--   40 Icecrown: The Final Goal (A/H)      38 The Summit of Storm Peaks (A/H)
--   1192/1273 Nagrand Slam (A/H)           1191/1272 Terror of Terokkar (A/H)      1271 To Hellfire and Back (H)
-- Creature guid range 471400-471599, gameobject guid range 399950-399999. The file can be run more than once.
-- ======================================================================================================================

-- ----------------------------------------------------------------------------------------------------------------------
-- Icecrown (zone 210), achievement 40
-- ----------------------------------------------------------------------------------------------------------------------
-- Crusader Bridenbrad: the client data links the quests one after the other (13075 -> 13076 -> ... -> 13079 -> 13080), but two of
-- them had no previous quest. He offered 13068, 13076 and 13080 at the same moment. A player who took the last one first ended the
-- phase in which Bridenbrad is visible (spell_area 57745, 13068 to 13082) and could never hand in the rest of the story.
UPDATE `quest_template_addon` SET `PrevQuestID` = 13075 WHERE `ID` = 13076; -- Time Yet Remains needs The Boon of Remulos
UPDATE `quest_template_addon` SET `PrevQuestID` = 13079 WHERE `ID` = 13080; -- Hope Yet Remains needs The Boon of Alexstrasza

-- Darkrider Arly: I'm Smelting... Smelting! and The Runesmiths of Malykriss follow Jagged Shards,
-- He's Gone to Pieces follows Killing Two Scourge With One Skeleton.
UPDATE `quest_template_addon` SET `PrevQuestID` = 13136 WHERE `ID` IN (13138, 13140);
UPDATE `quest_template_addon` SET `PrevQuestID` = 13144 WHERE `ID` = 13212;

-- Killing Two Scourge With One Skeleton (13144) ends the phase in which Crusader Olakin Sainrith stands with Arly. A Visit to the Doctor and
-- By Fire Be Purged only ask for one of his two quests, so the other one was lost for good when 13144 was rewarded first. Both are needed now.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 13144;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 13144, 0, 0, 8, 0, 13138, 0, 0, 0, 0, 0, '', 'Accepting Killing Two Scourge With One Skeleton requires I''m Smelting... Smelting! to be rewarded'),
(19, 0, 13144, 0, 0, 8, 0, 13140, 0, 0, 0, 0, 0, '', 'Accepting Killing Two Scourge With One Skeleton requires The Runesmiths of Malykriss to be rewarded');

-- The areas 4530, 4531 and 4588 change to phase 175 when quest 13144 is rewarded (spell_area 58139). Darkrider Arly and the Spiked
-- Ghouls have the old phase mask 65 (= 1 + 64, both phases), but the conversion left them in phase 169 only. Arly disappeared with
-- the reward and took his remaining quests (13117 to 13136, 13212, 13220, 13221/13229, 13235) with him. Phase group 414 = 169 + 175,
-- the same group is already used by the objects with mask 65.
UPDATE `creature` SET `PhaseId` = 0, `PhaseGroup` = 414 WHERE `phaseMask` = 65 AND `zoneId` = 210 AND `areaId` IN (4530, 4531, 4588) AND `id` IN (30597, 30631);

-- The Shadow Vault, Horde: If He Cannot Be Turned (12897) opened the quest of the Alliance (12898), so Koltira offered 12899 without any previous
-- quest. Baron Sliver, who takes it, is only visible after 12897 (spell_area 30181). 12897 opens 12899 now, as its reward shows it (RewardNextQuest).
UPDATE `quest_template_addon` SET `NextQuestID` = 12899 WHERE `ID` = 12897;

-- ----------------------------------------------------------------------------------------------------------------------
-- The Storm Peaks (zone 67), achievement 38
-- ----------------------------------------------------------------------------------------------------------------------
-- Forging an Alliance comes after A Spark of Hope: Thorim sends the player with the Refined Gleaming Ore of that quest (both have the
-- same start item 41557) to Dun Niffelem. Without a previous quest it was offered at the first visit; taking it changes Brunnhildar
-- (area 4437) to phase 171, in which Brijana (29592) is not visible, and the chain of the Hyldnir (12972, 12851, 12856, ...) stopped.
UPDATE `quest_template_addon` SET `PrevQuestID` = 12956 WHERE `ID` = 12924;

-- The Last of Her Kind uses the harness of Making a Harness ("Take this harness to the Hibernal Cave"). Astrid offered it to everybody with the
-- disguise. A player who began with it reached Thorim and Forging an Alliance without the quests of Brijana, who is hidden from then on.
UPDATE `quest_template_addon` SET `PrevQuestID` = 12900 WHERE `ID` = 12983;

-- The Brothers Bronzebeard (Alliance) comes after The Master Explorer: Brann waits in the Engine of the Makers for the core of that quest.
-- Without a previous quest he offered it to everybody who found him; taking it changes Snowdrift Plains (area 4432) to phase 170, in which
-- Creteus (30052 and 30082) is not visible, and the chain 12877, 12986, 12878, 12879, 12880 could not be continued.
UPDATE `quest_template_addon` SET `PrevQuestID` = 12880 WHERE `ID` = 12973;

-- ----------------------------------------------------------------------------------------------------------------------
-- Nagrand (zone 3518), achievement 1273
-- ----------------------------------------------------------------------------------------------------------------------
-- Seer Nakha in Garadar, the Horde counterpart of Seer Jovar in Telaar, starts A Strange Vision (11037) and had no spawn.
-- Estimated position: the free fourth corner of the square of the farseers 18066, 18067 and 18068 (The Lightning Sons).
DELETE FROM `creature` WHERE `guid` = 471400;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(471400, 23265, 530, 3518, 3613, 1, 0, 1, 169, 0, -1, 0, 1, -1413.46, 7284.41, 25.52, 3.94, 300, 0, 0, 5060, 0, 0, NULL, NULL, NULL, '', 0);

-- ----------------------------------------------------------------------------------------------------------------------
-- Terokkar Forest (zone 3519), achievements 1191 and 1272
-- ----------------------------------------------------------------------------------------------------------------------
-- By Any Means Necessary (9978): Empoor gives up at 1% health and calls the action list 1848201, which was deleted together with other
-- scripts by the update 2023_07_11_00 (it held a credit for a quest without an event objective). He never got the quest giver flag, so
-- the quest and its followers 9979, 10112 and 9990 could not be done. The original list is back without the credit.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1848201 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1848201, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Empoor - On Script - Set Faction 35'),
(1848201, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Empoor - On Script - Stop Combat'),
(1848201, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 45, 2, 2, 0, 0, 0, 0, 19, 18483, 0, 0, 0, 0, 0, 0, 'Empoor - On Script - Set Data 2 to Empoor''s Bodyguard'),
(1848201, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 82, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Empoor - On Script - Add Npc Flag Questgiver'),
(1848201, 9, 4, 0, 0, 0, 100, 0, 120000, 120000, 0, 0, 83, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Empoor - On Script - Remove Npc Flag Questgiver'),
(1848201, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Empoor - On Script - Say Line 1');

-- ----------------------------------------------------------------------------------------------------------------------
-- Hellfire Peninsula (zone 3483), achievement 1271 (also 1189)
-- ----------------------------------------------------------------------------------------------------------------------
-- Natural Remedies (10351): Earthbinder Galandria Nightbreeze loses her flags when The Earthbinder (10349) is handed in and gets them back
-- when the Lured Colossus is dead. A player of level 85 kills him while her first action list is still running, the second list was then
-- ignored and she stayed without quests until the next restart. The second list may now replace the first one (allowOverride).
UPDATE `smart_scripts` SET `action_param3` = 1 WHERE `entryorguid` = 19294 AND `source_type` = 0 AND `id` = 3 AND `action_type` = 80 AND `action_param1` = 1929401;
