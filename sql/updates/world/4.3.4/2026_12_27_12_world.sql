-- Objects of quests that vanish after their use and did not come back while somebody stayed near: objects of this kind keep no respawn time of their own
UPDATE `smart_scripts` SET `action_param2`=180 WHERE `entryorguid`=21262 AND `source_type`=0 AND `id` IN (1, 2, 3, 4) AND `action_type`=41 AND `target_param1` IN (183805, 183806, 183807, 183808); -- equipment of the diggers in the Netherstorm
UPDATE `smart_scripts` SET `action_param2`=30 WHERE `entryorguid`=182935 AND `source_type`=1 AND `id`=0 AND `action_type`=41 AND `target_param1`=184656; -- Rune of Spite, closed
UPDATE `smart_scripts` SET `action_param2`=180 WHERE `entryorguid`=184906 AND `source_type`=1 AND `id`=0 AND `action_type`=41; -- Power Converter
UPDATE `smart_scripts` SET `action_param2`=300 WHERE `entryorguid`=191840 AND `source_type`=1 AND `id`=0 AND `action_type`=41; -- Plagued Proto-Drake Egg

-- 29186 The Hex Lord's Fetish: T'wansi refused it, because 29184 has neither a giver nor an ender
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=29186 AND `PrevQuestID`=29184;
