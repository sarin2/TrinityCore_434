-- ----------------------------------------------------------------------------
-- Dragonwrath, Tarecgosa's Rest: corrections of the involved creatures
-- ----------------------------------------------------------------------------
-- Ziradormi was spawned twice at the same position, the removed spawn stood inside the floor
DELETE FROM `creature` WHERE `guid`= 396671 AND `id`= 52382;
DELETE FROM `creature_addon` WHERE `guid`= 396671;

-- Hallegosa stood inside of an obstacle in Orgrimmar
UPDATE `creature` SET `position_x`= 1597, `position_y`= -4373, `position_z`= 21.05 WHERE `guid`= 397011 AND `id`= 53371;
