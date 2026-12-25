-- Tol Barad: make the three spires damageable
-- 204588 West Spire, 204589 East Spire, 204590 South Spire
-- Data0 (hits until damaged) and Data5 (hits until destroyed) were 0, so no hit could ever count
-- Estimate: neither the 15595 data nor the current TrinityCore table destructible_hitpoint (record 34 = 0, 0) know the real numbers.
-- 50000 + 50000 are the numbers of the Wintergrasp fortress walls. A siege engine deals 1500 every 3 seconds (85167, 85125):
-- one needs 3:20 minutes for a spire, two need 1:40
UPDATE `gameobject_template` SET `Data0`=50000, `Data5`=50000 WHERE `entry` IN (204588, 204589, 204590) AND `type`=33;

-- Siege Cannon: the target is now picked in 85122, the script on 85123 did not match the effect and never ran, all shells missed
DELETE FROM `spell_script_names` WHERE `spell_id` IN (85122, 85123, 85125) AND `ScriptName` IN ('spell_siege_cannon', 'spell_tb_siege_cannon', 'spell_tb_siege_cannon_damage');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(85122, 'spell_tb_siege_cannon'),
(85125, 'spell_tb_siege_cannon_damage');

-- Tower Range Finder (45492) of the East Spire: a siege engine can only be deployed close to one, the West and the South Spire have theirs
-- Estimate: foot of the spire, as for the other two
DELETE FROM `creature` WHERE `guid`=396890 AND `id`=45492;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(396890, 45492, 732, 5095, 5403, 1, 169, -1013.28, 529.538, 149.4, 0, 300, 0, 0);

-- DEBUG Announcer (43679): warnings for damaged and destroyed spires, texts from broadcast_text, type and range as in Wintergrasp (15214)
DELETE FROM `creature_text` WHERE `CreatureID`=43679 AND `GroupID` BETWEEN 1 AND 6;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(43679, 1, 0, 'The East Spire has been heavily damaged!', 41, 0, 100, 0, 0, 0, 45453, 2, 'Tol Barad - East Spire damaged'),
(43679, 2, 0, 'The East Spire has been destroyed!', 41, 0, 100, 0, 0, 0, 45454, 2, 'Tol Barad - East Spire destroyed'),
(43679, 3, 0, 'The West Spire has been heavily damaged!', 41, 0, 100, 0, 0, 0, 45457, 2, 'Tol Barad - West Spire damaged'),
(43679, 4, 0, 'The West Spire has been destroyed!', 41, 0, 100, 0, 0, 0, 45456, 2, 'Tol Barad - West Spire destroyed'),
(43679, 5, 0, 'The South Spire has been heavily damaged!', 41, 0, 100, 0, 0, 0, 45458, 2, 'Tol Barad - South Spire damaged'),
(43679, 6, 0, 'The South Spire has been destroyed!', 41, 0, 100, 0, 0, 0, 45459, 2, 'Tol Barad - South Spire destroyed');
