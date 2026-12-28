-- River Boat (item 55121, reward of Circle the Wagons... er, Boats) and Thal'darah's Hippogryph (item 56168, Save the Children! 25889): both came without a seat, nobody could ride them.
-- The vehicle numbers follow from the order of the creatures in the client data (40835 has 787, the boat with its single driver's seat 788; 41418 has 823, the hippogryph with a second seat for a druid 826).
UPDATE `creature_template` SET `VehicleId` = 788, `ScriptName` = 'npc_thousand_needles_river_boat' WHERE `entry` = 40854;
UPDATE `creature_template` SET `VehicleId` = 826, `ScriptName` = 'npc_stonetalon_thaldarahs_hippogryph' WHERE `entry` = 41529;
