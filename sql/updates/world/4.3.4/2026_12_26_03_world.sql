-- Burning Steppes: the campaign of John J. Keeshan (Alliance) and Ariok (Horde) against the Blackrock orcs, from Flamestar Post to the
-- assault on Dreadmaul Rock. Needs zone_burning_steppes.cpp.
-- Positions come from quest_poi, spell_target_position and spawns next to them. "estimate" marks what is not in these sources.

-- Phases of the quest givers. The numbers are free "Quest Zone-Specific" phases, the original ones are not known
DELETE FROM `phase_area` WHERE `AreaId`=46 AND `PhaseId` IN (169,183,184,185,186,187,188,189,190,342);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(46,169,'Burning Steppes - Default phase'),
(46,183,'Burning Steppes - John J. Keeshan at Flamestar Post'),
(46,184,'Burning Steppes - Ariok at Flamestar Post'),
(46,185,'Burning Steppes - John J. Keeshan and Colonel Troteman at Chiselgrip'),
(46,186,'Burning Steppes - Eitrigg at Chiselgrip'),
(46,187,'Burning Steppes - Colonel Troteman in Morgan''s Vigil'),
(46,188,'Burning Steppes - John J. Keeshan in Morgan''s Vigil'),
(46,189,'Burning Steppes - Eitrigg at Flame Crest'),
(46,190,'Burning Steppes - Ariok at Flame Crest'),
(46,342,'Burning Steppes - Assault on Dreadmaul Rock');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=46 AND `SourceGroup` IN (183,184,185,186,187,188,189,190,342);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,183,46,0,0,6,0,469,0,0,0,0,0,'','Burning Steppes - phase 183: Alliance'),
(26,183,46,0,0,47,0,28184,1,0,0,0,0,'','Burning Steppes - phase 183: quest 28184 not taken'),
(26,184,46,0,0,6,0,67,0,0,0,0,0,'','Burning Steppes - phase 184: Horde'),
(26,184,46,0,0,47,0,28426,1,0,0,0,0,'','Burning Steppes - phase 184: quest 28426 not taken'),
(26,185,46,0,0,8,0,28184,0,0,0,0,0,'','Burning Steppes - phase 185: quest 28184 rewarded'),
(26,185,46,0,0,8,0,28310,0,0,1,0,0,'','Burning Steppes - phase 185: quest 28310 not rewarded'),
(26,186,46,0,0,8,0,28426,0,0,0,0,0,'','Burning Steppes - phase 186: quest 28426 rewarded'),
(26,186,46,0,0,8,0,28442,0,0,1,0,0,'','Burning Steppes - phase 186: quest 28442 not rewarded'),
(26,187,46,0,0,8,0,28310,0,0,0,0,0,'','Burning Steppes - phase 187: quest 28310 rewarded'),
(26,187,46,0,0,47,0,28321,8,0,1,0,0,'','Burning Steppes - phase 187: quest 28321 not in progress'),
(26,188,46,0,0,8,0,28310,0,0,0,0,0,'','Burning Steppes - phase 188: quest 28310 rewarded'),
(26,188,46,0,0,47,0,28314,1,0,0,0,0,'','Burning Steppes - phase 188: quest 28314 not taken, he is not at the side of the player'),
(26,188,46,0,0,47,0,28315,1,0,0,0,0,'','Burning Steppes - phase 188: quest 28315 not taken, he is not at the side of the player'),
(26,188,46,0,0,47,0,28316,1,0,0,0,0,'','Burning Steppes - phase 188: quest 28316 not taken, he is not at the side of the player'),
(26,188,46,0,1,8,0,28326,0,0,0,0,0,'','Burning Steppes - phase 188: quest 28326 rewarded, he is no longer at the side of the player'),
(26,188,46,0,1,47,0,28321,8,0,1,0,0,'','Burning Steppes - phase 188: quest 28321 not in progress'),
(26,189,46,0,0,8,0,28442,0,0,0,0,0,'','Burning Steppes - phase 189: quest 28442 rewarded'),
(26,189,46,0,0,47,0,28455,8,0,1,0,0,'','Burning Steppes - phase 189: quest 28455 not in progress'),
(26,190,46,0,0,8,0,28442,0,0,0,0,0,'','Burning Steppes - phase 190: quest 28442 rewarded'),
(26,190,46,0,0,47,0,28446,1,0,0,0,0,'','Burning Steppes - phase 190: quest 28446 not taken, he is not at the side of the player'),
(26,190,46,0,0,47,0,28447,1,0,0,0,0,'','Burning Steppes - phase 190: quest 28447 not taken, he is not at the side of the player'),
(26,190,46,0,0,47,0,28448,1,0,0,0,0,'','Burning Steppes - phase 190: quest 28448 not taken, he is not at the side of the player'),
(26,190,46,0,1,8,0,28449,0,0,0,0,0,'','Burning Steppes - phase 190: quest 28449 rewarded, he is no longer at the side of the player'),
(26,190,46,0,1,47,0,28455,8,0,1,0,0,'','Burning Steppes - phase 190: quest 28455 not in progress'),
(26,342,46,0,0,47,0,28320,8,0,0,0,0,'','Burning Steppes - phase 342: quest 28320 in progress'),
(26,342,46,0,1,47,0,28454,8,0,0,0,0,'','Burning Steppes - phase 342: quest 28454 in progress');

-- Scripts and data of the creatures
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_burning_steppes_gorlop' WHERE `entry`=9176;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_burning_steppes_othana' WHERE `entry`=48099;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_burning_steppes_timan' WHERE `entry`=48100;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_burning_steppes_thelaron' WHERE `entry`=48001;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_burning_steppes_war_kodo' WHERE `entry`=48111;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_burning_steppes_assault_director' WHERE `entry`=48373;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_burning_steppes_companion' WHERE `entry` IN (48345,48346,48347,48566,48567,48570);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_burning_steppes_assault_leader' WHERE `entry` IN (48306,48565);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47814,47820,47821,47822,48033,48109,48110,48133,48292,48307,48568,48569);
-- VehicleId 681 is the one of the Battered Red Drake, it has one seat that controls the dragon (estimate)
UPDATE `creature_template` SET `VehicleId`=681,`spell1`=90067,`AIName`='',`ScriptName`='npc_burning_steppes_obsidian_dragon' WHERE `entry`=48434;
-- Flamefly: a critter that can be killed for its fire
UPDATE `creature_template` SET `faction`=188,`lootid`=48671 WHERE `entry`=48671;
-- The flamekin of Latent Demons of the Land drop the quest item, StaticFlags 4 (no loot) prevented that
UPDATE `creature_template` SET `StaticFlags`=`StaticFlags`&~4 WHERE `entry` IN (9776,9778,9779);
UPDATE `gameobject_template` SET `ScriptName`='go_burning_steppes_tailors_table' WHERE `entry`=206947;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (206971,206972,206973,206974,206977);

-- Quest givers. 48306 and 48307 were hidden behind an invisibility that no spell of the client detects
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry` IN (48306,48307);
UPDATE `creature` SET `PhaseId`=188 WHERE `guid`=288796 AND `id`=48306;
UPDATE `creature` SET `PhaseId`=187 WHERE `guid`=288797 AND `id`=48307;
DELETE FROM `creature` WHERE `guid` BETWEEN 403000 AND 403249;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(403000,47811,0,46,5651,1,183,-8079,-1009,132.95,0.6,120,0,0)/* John J. Keeshan */,
(403001,48559,0,46,5651,1,184,-8069,-1015,132.18,1.2,120,0,0)/* Ariok */,
(403002,48109,0,46,5654,1,185,-7952,-1927,132.35,1.5,120,0,0)/* John J. Keeshan */,
(403003,48110,0,46,5654,1,185,-7951,-1925,132.29,3.4,120,0,0)/* Colonel Troteman */,
(403004,48568,0,46,5654,1,186,-7918,-1869,132.53,4.2,120,0,0)/* Eitrigg */,
(403005,48569,0,46,2421,1,189,-7500,-2189,165.68,2.4,120,0,0)/* Eitrigg */,
(403006,48565,0,46,2421,1,190,-7503,-2184,165.85,5.3,120,0,0)/* Ariok (estimate) */;

-- Blackrock Invaders on Dreadmaul Rock during the assault, next to the ogres and imps that live there (positions and numbers are an estimate)
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(403007,48432,0,46,249,1,342,-7888.9,-2755.1,165.03,0,20,5,1),
(403008,48432,0,46,249,1,342,-7895.9,-2755.1,165.01,2.4,20,5,1),
(403009,48432,0,46,249,1,342,-7986.8,-2734.4,166.35,4.8,20,5,1),
(403010,48432,0,46,249,1,342,-7981.7,-2739.1,165.60,0.92,20,5,1),
(403011,48432,0,46,249,1,342,-7994.3,-2741.2,164.05,3.32,20,5,1),
(403012,48432,0,46,249,1,342,-7995.0,-2734.2,164.76,5.72,20,5,1),
(403013,48432,0,46,249,1,342,-7942.1,-2741.6,159.48,1.84,20,5,1),
(403014,48432,0,46,249,1,342,-7946.4,-2747.2,157.83,4.24,20,5,1),
(403015,48432,0,46,249,1,342,-8012.9,-2734.7,162.74,0.36,20,5,1),
(403016,48432,0,46,249,1,342,-8006.0,-2733.5,163.45,2.76,20,5,1),
(403017,48432,0,46,249,1,342,-8010.5,-2735.1,163.03,5.16,20,5,1),
(403018,48432,0,46,249,1,342,-8016.4,-2731.4,161.91,1.28,20,5,1),
(403019,48432,0,46,249,1,342,-8049.9,-2718.8,152.70,3.68,20,5,1),
(403020,48432,0,46,249,1,342,-8048.1,-2725.5,152.94,6.08,20,5,1),
(403021,48432,0,46,249,1,342,-7828.8,-2762.2,140.79,2.2,20,5,1),
(403022,48432,0,46,249,1,342,-7790.4,-2705.9,173.12,4.6,20,5,1),
(403023,48432,0,46,249,1,342,-7797.0,-2708.3,173.22,0.72,20,5,1),
(403024,48432,0,46,5656,1,342,-7882.0,-2695.7,171.11,3.12,20,5,1),
(403025,48432,0,46,5656,1,342,-7875.5,-2698.3,171.07,5.52,20,5,1),
(403026,48432,0,46,5656,1,342,-7879.3,-2695.0,170.93,1.64,20,5,1),
(403027,48432,0,46,5656,1,342,-7882.2,-2688.7,171.68,4.04,20,5,1),
(403028,48432,0,46,5656,1,342,-7916.9,-2712.9,164.61,0.16,20,5,1),
(403029,48432,0,46,5656,1,342,-7919.0,-2719.6,166.69,2.56,20,5,1),
(403030,48432,0,46,5656,1,342,-7924.6,-2684.1,160.52,4.96,20,5,1),
(403031,48432,0,46,5656,1,342,-7918.5,-2680.6,160.42,1.08,20,5,1),
(403032,48432,0,46,5656,1,342,-7968.7,-2681.2,157.21,3.48,20,5,1),
(403033,48432,0,46,5656,1,342,-7975.5,-2679.6,156.89,5.88,20,5,1),
(403034,48432,0,46,5656,1,342,-7964.1,-2698.0,158.48,2,20,5,1),
(403035,48432,0,46,5656,1,342,-7960.1,-2703.7,160.79,4.4,20,5,1),
(403036,48432,0,46,249,1,342,-8103.5,-2690.7,133.63,0.52,20,5,1),
(403037,48432,0,46,249,1,342,-8102.6,-2683.7,133.92,2.92,20,5,1),
(403038,48432,0,46,249,1,342,-8111.3,-2612.3,133.79,5.32,20,5,1),
(403039,48432,0,46,249,1,342,-8116.7,-2616.8,133.57,1.44,20,5,1),
(403040,48432,0,46,249,1,342,-8081.8,-2633.8,134.15,3.84,20,5,1),
(403041,48432,0,46,249,1,342,-8074.8,-2634.1,135.35,6.24,20,5,1),
(403042,48432,0,46,249,1,342,-8039.9,-2633.7,145.46,2.36,20,5,1),
(403043,48432,0,46,5656,1,342,-7970.8,-2660.3,169.10,4.76,20,5,1),
(403044,48432,0,46,5656,1,342,-7976.9,-2640.0,170.88,0.88,20,5,1),
(403045,48432,0,46,5656,1,342,-7972.4,-2634.6,172.26,3.28,20,5,1),
(403046,48432,0,46,5656,1,342,-7967.7,-2619.9,175.29,5.68,20,5,1),
(403047,48432,0,46,5656,1,342,-7974.7,-2620.8,174.83,1.8,20,5,1),
(403048,48432,0,46,5656,1,342,-7925.3,-2624.1,176.76,4.2,20,5,1),
(403049,48432,0,46,5656,1,342,-7919.5,-2628.2,177.90,0.32,20,5,1),
(403050,48432,0,46,249,1,342,-7971.1,-2631.4,195.59,2.72,20,5,1),
(403051,48432,0,46,249,1,342,-7972.6,-2624.6,195.20,5.12,20,5,1),
(403052,48432,0,46,249,1,342,-7935.8,-2584.4,213.57,1.24,20,5,1),
(403053,48432,0,46,249,1,342,-7939.3,-2590.5,213.57,3.64,20,5,1),
(403054,48432,0,46,249,1,342,-7950.4,-2634.3,218.31,6.04,20,5,1),
(403055,48432,0,46,249,1,342,-7943.7,-2632.2,218.31,2.16,20,5,1),
(403056,48432,0,46,249,1,342,-7944.7,-2625.7,218.31,4.56,20,5,1),
(403057,48432,0,46,249,1,342,-7951.1,-2622.8,218.23,0.68,20,5,1),
(403058,48432,0,46,5656,1,342,-7930.7,-2655.5,160.10,3.08,20,5,1),
(403059,48432,0,46,5656,1,342,-7928.0,-2662.0,159.44,5.48,20,5,1),
(403060,48432,0,46,249,1,342,-7929.4,-2633.0,220.36,1.6,20,5,1),
(403061,48432,0,46,249,1,342,-7927.0,-2626.4,220.73,4,20,5,1),
(403062,48432,0,46,249,1,342,-7941.3,-2627.4,218.31,0.12,20,5,1),
(403063,48432,0,46,249,1,342,-7947.5,-2630.6,218.31,2.52,20,5,1),
(403064,48432,0,46,5656,1,342,-7932.2,-2671.8,158.42,4.92,20,5,1),
(403065,48432,0,46,5656,1,342,-7935.9,-2665.9,159.18,1.04,20,5,1),
(403066,48432,0,46,5656,1,342,-7939.5,-2666.4,159.71,3.44,20,5,1),
(403067,48432,0,46,5656,1,342,-7940.8,-2673.3,159.17,5.84,20,5,1),
(403068,48432,0,46,249,1,342,-7920.4,-2611.4,222.13,1.96,20,5,1),
(403069,48432,0,46,249,1,342,-7914.9,-2607.2,221.44,4.36,20,5,1),
(403070,48432,0,46,249,1,342,-7909.7,-2600.1,221.25,0.48,20,5,1),
(403071,48432,0,46,249,1,342,-7939.7,-2561.9,221.60,2.88,20,5,1),
(403072,48432,0,46,249,1,342,-7916.7,-2599.5,221.41,5.28,20,5,1),
(403073,48432,0,46,5656,1,342,-7914.3,-2620.2,177.18,1.4,20,5,1),
(403074,48432,0,46,5656,1,342,-7909.6,-2625.3,177.97,3.8,20,5,1),
(403075,48432,0,46,5655,1,342,-7909.0,-2588.3,123.69,6.2,20,5,1),
(403076,48432,0,46,5655,1,342,-7909.0,-2581.3,124.35,2.32,20,5,1),
(403077,48432,0,46,5656,1,342,-7891.1,-2649.5,167.85,4.72,20,5,1),
(403078,48432,0,46,5656,1,342,-7895.8,-2654.7,169.29,0.84,20,5,1),
(403079,48432,0,46,5656,1,342,-7884.2,-2654.8,168.06,3.24,20,5,1),
(403080,48432,0,46,5656,1,342,-7877.2,-2654.1,168.59,5.64,20,5,1),
(403081,48432,0,46,249,1,342,-7886.6,-2601.7,221.27,1.76,20,5,1),
(403082,48432,0,46,249,1,342,-7892.2,-2597.4,221.27,4.16,20,5,1),
(403083,48432,0,46,249,1,342,-7874.3,-2608.0,220.99,0.28,20,5,1),
(403084,48432,0,46,249,1,342,-7873.1,-2614.9,221.27,2.68,20,5,1),
(403085,48432,0,46,5656,1,342,-7901.6,-2600.0,176.70,5.08,20,5,1),
(403086,48432,0,46,5656,1,342,-7897.9,-2594.1,176.90,1.2,20,5,1),
(403087,48432,0,46,5655,1,342,-7887.5,-2578.7,123.05,3.6,20,5,1),
(403088,48432,0,46,5655,1,342,-7894.3,-2580.5,122.55,6,20,5,1),
(403089,48432,0,46,5656,1,342,-7856.4,-2664.4,173.33,2.12,20,5,1),
(403090,48432,0,46,5656,1,342,-7850.2,-2667.6,172.97,4.52,20,5,1),
(403091,48432,0,46,249,1,342,-7842.6,-2659.1,221.27,0.64,20,5,1),
(403092,48432,0,46,249,1,342,-7845.0,-2652.5,221.27,3.04,20,5,1),
(403093,48432,0,46,5655,1,342,-7874.2,-2582.1,123.37,5.44,20,5,1),
(403094,48432,0,46,5655,1,342,-7876.9,-2588.6,123.49,1.56,20,5,1),
(403095,48432,0,46,249,1,342,-7861.7,-2626.7,221.27,3.96,20,5,1),
(403096,48432,0,46,249,1,342,-7855.3,-2623.7,221.27,0.08,20,5,1),
(403097,48432,0,46,5656,1,342,-7878.0,-2592.6,175.43,2.48,20,5,1),
(403098,48432,0,46,5656,1,342,-7884.7,-2590.5,176.23,4.88,20,5,1),
(403099,48432,0,46,5656,1,342,-7869.0,-2623.0,173.45,1,20,5,1),
(403100,48432,0,46,5656,1,342,-7865.5,-2629.0,172.57,3.4,20,5,1),
(403101,48432,0,46,5655,1,342,-7847.6,-2635.1,120.87,5.8,20,5,1),
(403102,48432,0,46,5655,1,342,-7846.0,-2628.3,121.00,1.92,20,5,1),
(403103,48432,0,46,5656,1,342,-7801.1,-2669.9,174.33,4.32,20,5,1),
(403104,48432,0,46,5656,1,342,-7806.9,-2673.9,172.78,0.44,20,5,1),
(403105,48432,0,46,5656,1,342,-7840.0,-2655.3,171.34,2.84,20,5,1),
(403106,48432,0,46,5656,1,342,-7833.1,-2656.2,171.47,5.24,20,5,1),
(403107,48432,0,46,5655,1,342,-7851.9,-2616.9,120.54,1.36,20,5,1),
(403108,48432,0,46,5655,1,342,-7856.4,-2611.5,120.12,3.76,20,5,1),
(403109,48432,0,46,5656,1,342,-7863.6,-2606.3,174.91,6.16,20,5,1),
(403110,48432,0,46,5656,1,342,-7863.9,-2613.3,174.15,2.28,20,5,1),
(403111,48432,0,46,249,1,342,-7725.3,-2638.9,140.21,4.68,20,5,1),
(403112,48432,0,46,249,1,342,-7720.3,-2634.0,140.21,0.8,20,5,1),
(403113,48432,0,46,249,1,342,-7700.6,-2629.9,139.70,3.2,20,5,1),
(403114,48432,0,46,249,1,342,-7707.6,-2630.1,140.21,5.6,20,5,1),
(403115,48432,0,46,5656,1,342,-7803.2,-2651.8,172.93,1.72,20,5,1),
(403116,48432,0,46,5656,1,342,-7797.8,-2656.3,174.54,4.12,20,5,1),
(403117,48432,0,46,5656,1,342,-7800.1,-2656.6,174.30,0.24,20,5,1),
(403118,48432,0,46,5656,1,342,-7801.0,-2649.7,172.75,2.64,20,5,1),
(403119,48432,0,46,249,1,342,-7733.2,-2607.8,164.78,5.04,20,5,1),
(403120,48432,0,46,249,1,342,-7737.3,-2613.5,165.70,1.16,20,5,1),
(403121,48432,0,46,249,1,342,-7748.1,-2679.6,174.01,3.56,20,5,1),
(403122,48432,0,46,249,1,342,-7741.3,-2678.1,173.99,5.96,20,5,1),
(403123,48432,0,46,249,1,342,-7681.0,-2625.8,135.14,2.08,20,5,1),
(403124,48432,0,46,249,1,342,-7687.1,-2622.3,134.41,4.48,20,5,1),
(403125,48432,0,46,249,1,342,-7657.4,-2617.5,133.54,0.6,20,5,1),
(403126,48432,0,46,249,1,342,-7655.3,-2624.2,134.45,3,20,5,1),
(403127,48432,0,46,249,1,342,-7893.1,-2574.4,219.07,5.4,20,5,1),
(403128,48432,0,46,249,1,342,-7890.2,-2568.1,217.04,1.52,20,5,1),
(403129,48432,0,46,5655,1,342,-7911.5,-2561.0,124.15,3.92,20,5,1),
(403130,48432,0,46,5655,1,342,-7917.9,-2563.7,124.48,0.04,20,5,1),
(403131,48432,0,46,249,1,342,-7797.8,-2553.3,175.92,2.44,20,5,1),
(403132,48432,0,46,249,1,342,-7791.2,-2555.7,173.62,4.84,20,5,1),
(403133,48432,0,46,249,1,342,-7845.4,-2596.9,210.90,0.96,20,5,1),
(403134,48432,0,46,249,1,342,-7848.6,-2590.8,211.63,3.36,20,5,1),
(403135,48432,0,46,5655,1,342,-7881.0,-2556.1,127.34,5.76,20,5,1),
(403136,48432,0,46,5655,1,342,-7882.8,-2562.9,125.70,1.88,20,5,1),
(403137,48432,0,46,249,1,342,-7714.3,-2564.0,153.60,4.28,20,5,1),
(403138,48432,0,46,249,1,342,-7708.4,-2560.3,150.84,0.4,20,5,1),
(403139,48432,0,46,249,1,342,-7705.8,-2559.4,150.50,2.8,20,5,1),
(403140,48432,0,46,249,1,342,-7712.7,-2558.2,151.82,5.2,20,5,1),
(403141,48432,0,46,249,1,342,-7718.8,-2571.2,157.01,1.32,20,5,1),
(403142,48432,0,46,249,1,342,-7714.5,-2576.8,157.96,3.72,20,5,1),
(403143,48432,0,46,249,1,342,-7751.6,-2572.1,140.21,6.12,20,5,1),
(403144,48432,0,46,249,1,342,-7751.0,-2565.2,140.21,2.24,20,5,1),
(403145,48432,0,46,249,1,342,-7647.9,-2610.9,133.75,4.64,20,5,1),
(403146,48432,0,46,249,1,342,-7653.1,-2615.6,133.54,0.76,20,5,1),
(403147,48432,0,46,249,1,342,-7823.7,-2559.1,189.08,3.16,20,5,1),
(403148,48432,0,46,249,1,342,-7816.7,-2559.1,186.24,5.56,20,5,1),
(403149,48432,0,46,5655,1,342,-7846.2,-2547.3,130.44,1.68,20,5,1),
(403150,48432,0,46,5655,1,342,-7851.4,-2542.6,130.62,4.08,20,5,1),
(403151,48432,0,46,249,1,342,-7779.3,-2557.2,170.61,0.2,20,5,1),
(403152,48432,0,46,249,1,342,-7778.6,-2564.2,169.82,2.6,20,5,1),
(403153,48432,0,46,5655,1,342,-7915.8,-2533.1,128.80,5,20,5,1),
(403154,48432,0,46,5655,1,342,-7911.5,-2527.5,129.04,1.12,20,5,1),
(403155,48432,0,46,5655,1,342,-7880.3,-2524.1,129.24,3.52,20,5,1),
(403156,48432,0,46,5655,1,342,-7887.2,-2525.4,127.87,5.92,20,5,1),
(403157,48432,0,46,5655,1,342,-7954.8,-2532.6,131.88,2.04,20,5,1),
(403158,48432,0,46,5655,1,342,-7948.9,-2536.3,129.73,4.44,20,5,1),
(403159,48432,0,46,249,1,342,-8054.3,-2523.2,136.08,0.56,20,5,1),
(403160,48432,0,46,249,1,342,-8056.1,-2516.4,134.94,2.96,20,5,1),
(403161,48432,0,46,249,1,342,-8029.4,-2542.1,144.26,5.36,20,5,1),
(403162,48432,0,46,249,1,342,-8032.7,-2548.3,144.16,1.48,20,5,1),
(403163,48432,0,46,249,1,342,-8026.1,-2549.4,148.56,3.88,20,5,1),
(403164,48432,0,46,249,1,342,-8019.6,-2547.0,150.58,6.28,20,5,1),
(403165,48432,0,46,249,1,342,-7611.4,-2564.4,132.97,2.4,20,5,1),
(403166,48432,0,46,249,1,342,-7617.8,-2561.8,132.97,4.8,20,5,1),
(403167,48432,0,46,249,1,342,-7613.0,-2583.5,132.63,0.92,20,5,1),
(403168,48432,0,46,249,1,342,-7610.1,-2589.9,134.03,3.32,20,5,1),
(403169,48432,0,46,249,1,342,-7566.3,-2593.3,138.68,5.72,20,5,1),
(403170,48432,0,46,249,1,342,-7593.8,-2511.0,133.43,1.84,20,5,1),
(403171,48432,0,46,249,1,342,-7599.8,-2514.5,133.43,4.24,20,5,1),
(403172,48432,0,46,249,1,342,-7559.9,-2523.2,136.06,0.36,20,5,1),
(403173,48432,0,46,249,1,342,-7553.1,-2524.8,136.29,2.76,20,5,1),
(403174,48432,0,46,249,1,342,-7554.7,-2521.0,136.13,5.16,20,5,1),
(403175,48432,0,46,249,1,342,-7558.7,-2515.2,136.11,1.28,20,5,1),
(403176,48432,0,46,249,1,342,-7586.7,-2486.3,136.02,3.68,20,5,1),
(403177,48432,0,46,249,1,342,-7587.6,-2493.2,136.46,6.08,20,5,1),
(403178,48432,0,46,249,1,342,-7589.5,-2538.7,133.43,2.2,20,5,1),
(403179,48432,0,46,249,1,342,-7584.1,-2534.2,133.43,4.6,20,5,1),
(403180,48432,0,46,249,1,342,-7677.7,-2507.6,138.64,0.72,20,5,1),
(403181,48432,0,46,249,1,342,-7684.7,-2507.3,140.01,3.12,20,5,1),
(403182,48432,0,46,249,1,342,-7667.7,-2541.5,137.77,5.52,20,5,1),
(403183,48432,0,46,249,1,342,-7662.8,-2546.4,137.19,1.64,20,5,1),
(403184,48432,0,46,249,1,342,-7789.1,-2449.6,143.89,4.04,20,5,1),
(403185,48432,0,46,249,1,342,-7789.4,-2442.6,142.69,0.16,20,5,1),
(403186,48432,0,46,249,1,342,-7794.5,-2518.0,140.56,2.56,20,5,1),
(403187,48432,0,46,249,1,342,-7799.0,-2523.4,139.94,4.96,20,5,1),
(403188,48432,0,46,249,1,342,-7781.9,-2480.7,154.52,1.08,20,5,1),
(403189,48432,0,46,249,1,342,-7775.0,-2479.8,156.20,3.48,20,5,1),
(403190,48432,0,46,249,1,342,-7847.8,-2504.5,140.56,5.88,20,5,1),
(403191,48432,0,46,249,1,342,-7853.5,-2500.5,142.05,2,20,5,1),
(403192,48432,0,46,249,1,342,-7856.1,-2499.1,143.98,4.4,20,5,1),
(403193,48432,0,46,249,1,342,-7854.6,-2505.9,143.71,0.52,20,5,1),
(403194,48432,0,46,249,1,342,-7849.6,-2455.6,136.51,2.92,20,5,1),
(403195,48432,0,46,249,1,342,-7846.1,-2449.5,136.56,5.32,20,5,1),
(403196,48432,0,46,249,1,342,-7909.1,-2449.9,134.91,1.44,20,5,1),
(403197,48432,0,46,249,1,342,-7915.7,-2452.0,135.58,3.84,20,5,1),
(403198,48432,0,46,249,1,342,-7897.1,-2483.3,137.07,6.24,20,5,1),
(403199,48432,0,46,249,1,342,-7890.8,-2486.3,137.04,2.36,20,5,1),
(403200,48432,0,46,249,1,342,-7979.1,-2457.2,132.93,4.76,20,5,1),
(403201,48432,0,46,249,1,342,-7981.8,-2450.8,132.07,0.88,20,5,1),
(403202,48432,0,46,249,1,342,-8019.0,-2476.8,133.80,3.28,20,5,1),
(403203,48432,0,46,249,1,342,-8021.4,-2483.4,132.72,5.68,20,5,1),
(403204,48432,0,46,249,1,342,-7726.9,-2443.9,149.81,1.8,20,5,1),
(403205,48432,0,46,249,1,342,-7720.7,-2440.6,149.02,4.2,20,5,1),
(403206,48432,0,46,249,1,342,-7648.4,-2469.5,138.17,0.32,20,5,1);

-- Crate of Left Over Supplies for the Horde at Flame Crest
DELETE FROM `gameobject` WHERE `guid`=242900;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(242900,207125,0,46,2421,1,169,-7498,-2192,165.69,0,0,1,120,255,1);

-- The victims of Strategic Cuts are needed by everybody (estimate)
UPDATE `creature` SET `spawntimesecs`=60 WHERE `id` IN (9176,48099,48100) AND `map`=0;

-- Order of the quests. A positive ExclusiveGroup allowed only one quest of a group that the next quest needs completely
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28177 WHERE `ID` IN (28177,28178,28179);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28181 WHERE `ID` IN (28181,28182);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28225 WHERE `ID` IN (28225,28226);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28246 WHERE `ID` IN (28246,28252);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28419 WHERE `ID` IN (28419,28420,28421);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28423 WHERE `ID` IN (28423,28424);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28434 WHERE `ID` IN (28434,28435);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=28174 WHERE `ID` IN (28174,28416);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (28172,28417,28418);
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28172 WHERE `ID` IN (28514);
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28417 WHERE `ID` IN (28515);
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28418 WHERE `ID` IN (28667);
UPDATE `quest_template_addon` SET `PrevQuestID`=28418 WHERE `ID` IN (28419,28420,28421);
UPDATE `quest_template_addon` SET `PrevQuestID`=28184 WHERE `ID` IN (28254);
UPDATE `quest_template_addon` SET `PrevQuestID`=28426 WHERE `ID` IN (28427);
UPDATE `quest_template_addon` SET `PrevQuestID`=28254 WHERE `ID` IN (28202,28203,28204,28205);
UPDATE `quest_template_addon` SET `PrevQuestID`=28427 WHERE `ID` IN (28428,28429,28430,28431);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (28246,28434);
UPDATE `quest_template_addon` SET `PrevQuestID`=28310 WHERE `ID` IN (28311,28312,28313);
UPDATE `quest_template_addon` SET `PrevQuestID`=28442 WHERE `ID` IN (28443,28444,28445);
UPDATE `quest_template_addon` SET `PrevQuestID`=28326 WHERE `ID` IN (28317,28318,28319);
UPDATE `quest_template_addon` SET `PrevQuestID`=28449 WHERE `ID` IN (28450,28451,28452);
UPDATE `quest_template_addon` SET `PrevQuestID`=28327 WHERE `ID` IN (28320);
UPDATE `quest_template_addon` SET `PrevQuestID`=28453 WHERE `ID` IN (28454);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (28177,28178,28179,28416,28225,28226,28246,28434,28279,28440,28286,28441,28314,28315,28316,28446,28447,28448,28326,28449,28327,28453);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,28177,0,0,8,0,28174,0,0,0,0,0,'','Burning Steppes - quest 28177: quest 28174 rewarded'),
(19,0,28178,0,0,8,0,28174,0,0,0,0,0,'','Burning Steppes - quest 28178: quest 28174 rewarded'),
(19,0,28179,0,0,8,0,28174,0,0,0,0,0,'','Burning Steppes - quest 28179: quest 28174 rewarded'),
(19,0,28177,0,1,8,0,28416,0,0,0,0,0,'','Burning Steppes - quest 28177: or quest 28416 rewarded'),
(19,0,28178,0,1,8,0,28416,0,0,0,0,0,'','Burning Steppes - quest 28178: or quest 28416 rewarded'),
(19,0,28179,0,1,8,0,28416,0,0,0,0,0,'','Burning Steppes - quest 28179: or quest 28416 rewarded'),
(19,0,28416,0,0,8,0,28666,0,0,1,0,0,'','Burning Steppes - quest 28416: without the breadcrumb 28666, which leads to 28174'),
(19,0,28225,0,0,8,0,28184,0,0,0,0,0,'','Burning Steppes - quest 28225: quest 28184 rewarded'),
(19,0,28226,0,0,8,0,28184,0,0,0,0,0,'','Burning Steppes - quest 28226: quest 28184 rewarded'),
(19,0,28225,0,1,8,0,28426,0,0,0,0,0,'','Burning Steppes - quest 28225: or quest 28426 rewarded'),
(19,0,28226,0,1,8,0,28426,0,0,0,0,0,'','Burning Steppes - quest 28226: or quest 28426 rewarded'),
(19,0,28246,0,0,47,0,28245,74,0,0,0,0,'','Burning Steppes - quest 28246: quest 28245 taken or rewarded'),
(19,0,28434,0,0,47,0,28433,74,0,0,0,0,'','Burning Steppes - quest 28434: quest 28433 taken or rewarded'),
(19,0,28279,0,0,47,0,28278,74,0,0,0,0,'','Burning Steppes - quest 28279: quest 28278 taken or rewarded'),
(19,0,28440,0,0,47,0,28439,74,0,0,0,0,'','Burning Steppes - quest 28440: quest 28439 taken or rewarded'),
(19,0,28286,0,0,8,0,28278,0,0,0,0,0,'','Burning Steppes - quest 28286: quest 28278 rewarded'),
(19,0,28441,0,0,8,0,28439,0,0,0,0,0,'','Burning Steppes - quest 28441: quest 28439 rewarded'),
(19,0,28314,0,0,8,0,28311,0,0,0,0,0,'','Burning Steppes - quest 28314: quest 28311 rewarded'),
(19,0,28315,0,0,8,0,28311,0,0,0,0,0,'','Burning Steppes - quest 28315: quest 28311 rewarded'),
(19,0,28316,0,0,8,0,28311,0,0,0,0,0,'','Burning Steppes - quest 28316: quest 28311 rewarded'),
(19,0,28314,0,0,8,0,28312,0,0,0,0,0,'','Burning Steppes - quest 28314: quest 28312 rewarded'),
(19,0,28315,0,0,8,0,28312,0,0,0,0,0,'','Burning Steppes - quest 28315: quest 28312 rewarded'),
(19,0,28316,0,0,8,0,28312,0,0,0,0,0,'','Burning Steppes - quest 28316: quest 28312 rewarded'),
(19,0,28314,0,0,8,0,28313,0,0,0,0,0,'','Burning Steppes - quest 28314: quest 28313 rewarded'),
(19,0,28315,0,0,8,0,28313,0,0,0,0,0,'','Burning Steppes - quest 28315: quest 28313 rewarded'),
(19,0,28316,0,0,8,0,28313,0,0,0,0,0,'','Burning Steppes - quest 28316: quest 28313 rewarded'),
(19,0,28446,0,0,8,0,28443,0,0,0,0,0,'','Burning Steppes - quest 28446: quest 28443 rewarded'),
(19,0,28447,0,0,8,0,28443,0,0,0,0,0,'','Burning Steppes - quest 28447: quest 28443 rewarded'),
(19,0,28448,0,0,8,0,28443,0,0,0,0,0,'','Burning Steppes - quest 28448: quest 28443 rewarded'),
(19,0,28446,0,0,8,0,28444,0,0,0,0,0,'','Burning Steppes - quest 28446: quest 28444 rewarded'),
(19,0,28447,0,0,8,0,28444,0,0,0,0,0,'','Burning Steppes - quest 28447: quest 28444 rewarded'),
(19,0,28448,0,0,8,0,28444,0,0,0,0,0,'','Burning Steppes - quest 28448: quest 28444 rewarded'),
(19,0,28446,0,0,8,0,28445,0,0,0,0,0,'','Burning Steppes - quest 28446: quest 28445 rewarded'),
(19,0,28447,0,0,8,0,28445,0,0,0,0,0,'','Burning Steppes - quest 28447: quest 28445 rewarded'),
(19,0,28448,0,0,8,0,28445,0,0,0,0,0,'','Burning Steppes - quest 28448: quest 28445 rewarded'),
(19,0,28326,0,0,8,0,28314,0,0,0,0,0,'','Burning Steppes - quest 28326: quest 28314 rewarded'),
(19,0,28326,0,0,8,0,28315,0,0,0,0,0,'','Burning Steppes - quest 28326: quest 28315 rewarded'),
(19,0,28326,0,0,8,0,28316,0,0,0,0,0,'','Burning Steppes - quest 28326: quest 28316 rewarded'),
(19,0,28449,0,0,8,0,28446,0,0,0,0,0,'','Burning Steppes - quest 28449: quest 28446 rewarded'),
(19,0,28449,0,0,8,0,28447,0,0,0,0,0,'','Burning Steppes - quest 28449: quest 28447 rewarded'),
(19,0,28449,0,0,8,0,28448,0,0,0,0,0,'','Burning Steppes - quest 28449: quest 28448 rewarded'),
(19,0,28327,0,0,8,0,28317,0,0,0,0,0,'','Burning Steppes - quest 28327: quest 28317 rewarded'),
(19,0,28327,0,0,8,0,28318,0,0,0,0,0,'','Burning Steppes - quest 28327: quest 28318 rewarded'),
(19,0,28327,0,0,8,0,28319,0,0,0,0,0,'','Burning Steppes - quest 28327: quest 28319 rewarded'),
(19,0,28453,0,0,8,0,28450,0,0,0,0,0,'','Burning Steppes - quest 28453: quest 28450 rewarded'),
(19,0,28453,0,0,8,0,28451,0,0,0,0,0,'','Burning Steppes - quest 28453: quest 28451 rewarded'),
(19,0,28453,0,0,8,0,28452,0,0,0,0,0,'','Burning Steppes - quest 28453: quest 28452 rewarded');

-- Starters: the victims of Strategic Cuts do not give the quest, and who has missed a call on the radio finds the quest with the officers
DELETE FROM `creature_queststarter` WHERE (`quest`=28434 AND `id` IN (9176,48099,48100)) OR (`quest` IN (28326,28327) AND `id`=48307) OR (`quest` IN (28449,28453) AND `id`=48569);
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES
(48307,28326),
(48307,28327),
(48569,28449),
(48569,28453);
UPDATE `creature_template` SET `npcflag`=`npcflag`&~2 WHERE `entry` IN (9176,48099,48100);

-- A Perfect Costume: the table of Thelaron
UPDATE `gossip_menu_option` SET `ActionMenuID`=12373 WHERE `MenuID`=12372 AND `OptionID`=3;
UPDATE `gossip_menu_option` SET `ActionMenuID`=12375 WHERE `MenuID`=12374 AND `OptionID`=3;

-- Trial by Magma: the menu of General Thorg'izog, who calls his magma lord into the ring
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry`=48133;
DELETE FROM `creature_template_gossip` WHERE `CreatureID`=48133;
INSERT INTO `creature_template_gossip` (`CreatureID`,`MenuID`,`VerifiedBuild`) VALUES (48133,12397,0);

-- A lost Blackrock Disguise
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12434 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(12434,0,0,'I lost my Blackrock Disguise, Colonel. May I have another?',48761,1,1,0,0,0,0,'',0,0);
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID` IN (12371,12372,12373,12374,12376,12382,12383,12384,12385,12447);
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (12371,12376,12382,12383,12384,12385,12434,12447)) OR (`SourceTypeOrReferenceId`=14 AND `SourceGroup` IN (12371,12376));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12371,0,0,0,47,0,28202,8,0,0,0,0,'','A Perfect Costume - option of the Alliance, quest 28202 in progress'),
(15,12371,0,0,1,47,0,28203,8,0,0,0,0,'','A Perfect Costume - option of the Alliance, quest 28203 in progress'),
(15,12371,0,0,2,47,0,28204,8,0,0,0,0,'','A Perfect Costume - option of the Alliance, quest 28204 in progress'),
(15,12371,0,0,3,47,0,28205,8,0,0,0,0,'','A Perfect Costume - option of the Alliance, quest 28205 in progress'),
(15,12371,2,0,0,47,0,28428,8,0,0,0,0,'','A Perfect Costume - option of the Horde, quest 28428 in progress'),
(15,12371,2,0,1,47,0,28429,8,0,0,0,0,'','A Perfect Costume - option of the Horde, quest 28429 in progress'),
(15,12371,2,0,2,47,0,28430,8,0,0,0,0,'','A Perfect Costume - option of the Horde, quest 28430 in progress'),
(15,12371,2,0,3,47,0,28431,8,0,0,0,0,'','A Perfect Costume - option of the Horde, quest 28431 in progress'),
(14,12371,17383,0,0,47,0,28202,8,0,0,0,0,'','A Perfect Costume - text while quest 28202 is in progress'),
(14,12371,17382,0,0,47,0,28202,8,0,1,0,0,'','A Perfect Costume - text while quest 28202 is not in progress'),
(14,12371,17383,0,1,47,0,28203,8,0,0,0,0,'','A Perfect Costume - text while quest 28203 is in progress'),
(14,12371,17382,0,0,47,0,28203,8,0,1,0,0,'','A Perfect Costume - text while quest 28203 is not in progress'),
(14,12371,17383,0,2,47,0,28204,8,0,0,0,0,'','A Perfect Costume - text while quest 28204 is in progress'),
(14,12371,17382,0,0,47,0,28204,8,0,1,0,0,'','A Perfect Costume - text while quest 28204 is not in progress'),
(14,12371,17383,0,3,47,0,28205,8,0,0,0,0,'','A Perfect Costume - text while quest 28205 is in progress'),
(14,12371,17382,0,0,47,0,28205,8,0,1,0,0,'','A Perfect Costume - text while quest 28205 is not in progress'),
(14,12371,17383,0,4,47,0,28428,8,0,0,0,0,'','A Perfect Costume - text while quest 28428 is in progress'),
(14,12371,17382,0,0,47,0,28428,8,0,1,0,0,'','A Perfect Costume - text while quest 28428 is not in progress'),
(14,12371,17383,0,5,47,0,28429,8,0,0,0,0,'','A Perfect Costume - text while quest 28429 is in progress'),
(14,12371,17382,0,0,47,0,28429,8,0,1,0,0,'','A Perfect Costume - text while quest 28429 is not in progress'),
(14,12371,17383,0,6,47,0,28430,8,0,0,0,0,'','A Perfect Costume - text while quest 28430 is in progress'),
(14,12371,17382,0,0,47,0,28430,8,0,1,0,0,'','A Perfect Costume - text while quest 28430 is not in progress'),
(14,12371,17383,0,7,47,0,28431,8,0,0,0,0,'','A Perfect Costume - text while quest 28431 is in progress'),
(14,12371,17382,0,0,47,0,28431,8,0,1,0,0,'','A Perfect Costume - text while quest 28431 is not in progress'),
(15,12376,0,0,0,47,0,28202,8,0,0,0,0,'','A Perfect Costume - option of the Alliance, quest 28202 in progress'),
(15,12376,0,0,1,47,0,28203,8,0,0,0,0,'','A Perfect Costume - option of the Alliance, quest 28203 in progress'),
(15,12376,0,0,2,47,0,28204,8,0,0,0,0,'','A Perfect Costume - option of the Alliance, quest 28204 in progress'),
(15,12376,0,0,3,47,0,28205,8,0,0,0,0,'','A Perfect Costume - option of the Alliance, quest 28205 in progress'),
(15,12376,2,0,0,47,0,28428,8,0,0,0,0,'','A Perfect Costume - option of the Horde, quest 28428 in progress'),
(15,12376,2,0,1,47,0,28429,8,0,0,0,0,'','A Perfect Costume - option of the Horde, quest 28429 in progress'),
(15,12376,2,0,2,47,0,28430,8,0,0,0,0,'','A Perfect Costume - option of the Horde, quest 28430 in progress'),
(15,12376,2,0,3,47,0,28431,8,0,0,0,0,'','A Perfect Costume - option of the Horde, quest 28431 in progress'),
(14,12376,17395,0,0,47,0,28202,8,0,0,0,0,'','A Perfect Costume - text while quest 28202 is in progress'),
(14,12376,17394,0,0,47,0,28202,8,0,1,0,0,'','A Perfect Costume - text while quest 28202 is not in progress'),
(14,12376,17395,0,1,47,0,28203,8,0,0,0,0,'','A Perfect Costume - text while quest 28203 is in progress'),
(14,12376,17394,0,0,47,0,28203,8,0,1,0,0,'','A Perfect Costume - text while quest 28203 is not in progress'),
(14,12376,17395,0,2,47,0,28204,8,0,0,0,0,'','A Perfect Costume - text while quest 28204 is in progress'),
(14,12376,17394,0,0,47,0,28204,8,0,1,0,0,'','A Perfect Costume - text while quest 28204 is not in progress'),
(14,12376,17395,0,3,47,0,28205,8,0,0,0,0,'','A Perfect Costume - text while quest 28205 is in progress'),
(14,12376,17394,0,0,47,0,28205,8,0,1,0,0,'','A Perfect Costume - text while quest 28205 is not in progress'),
(14,12376,17395,0,4,47,0,28428,8,0,0,0,0,'','A Perfect Costume - text while quest 28428 is in progress'),
(14,12376,17394,0,0,47,0,28428,8,0,1,0,0,'','A Perfect Costume - text while quest 28428 is not in progress'),
(14,12376,17395,0,5,47,0,28429,8,0,0,0,0,'','A Perfect Costume - text while quest 28429 is in progress'),
(14,12376,17394,0,0,47,0,28429,8,0,1,0,0,'','A Perfect Costume - text while quest 28429 is not in progress'),
(14,12376,17395,0,6,47,0,28430,8,0,0,0,0,'','A Perfect Costume - text while quest 28430 is in progress'),
(14,12376,17394,0,0,47,0,28430,8,0,1,0,0,'','A Perfect Costume - text while quest 28430 is not in progress'),
(14,12376,17395,0,7,47,0,28431,8,0,0,0,0,'','A Perfect Costume - text while quest 28431 is in progress'),
(14,12376,17394,0,0,47,0,28431,8,0,1,0,0,'','A Perfect Costume - text while quest 28431 is not in progress'),
(15,12382,0,0,0,47,0,28226,8,0,0,0,0,'','War Reaver Parts - quest 28226 in progress'),
(15,12382,1,0,0,47,0,28226,8,0,0,0,0,'','War Reaver Parts - quest 28226 in progress'),
(15,12383,0,0,0,47,0,28226,8,0,0,0,0,'','War Reaver Parts - quest 28226 in progress'),
(15,12383,1,0,0,47,0,28226,8,0,0,0,0,'','War Reaver Parts - quest 28226 in progress'),
(15,12384,0,0,0,47,0,28226,8,0,0,0,0,'','War Reaver Parts - quest 28226 in progress'),
(15,12384,1,0,0,47,0,28226,8,0,0,0,0,'','War Reaver Parts - quest 28226 in progress'),
(15,12385,0,0,0,47,0,28226,8,0,0,0,0,'','War Reaver Parts - quest 28226 in progress'),
(15,12385,1,0,0,47,0,28226,8,0,0,0,0,'','War Reaver Parts - quest 28226 in progress'),
(15,12434,0,0,0,2,0,63357,1,1,1,0,0,'','Blackrock Disguise - the player has none'),
(15,12434,0,0,0,47,0,28239,74,0,0,0,0,'','Blackrock Disguise - from quest 28239 on'),
(15,12434,0,0,0,8,0,28286,0,0,1,0,0,'','Blackrock Disguise - until quest 28286 is rewarded'),
(15,12434,0,0,1,2,0,63357,1,1,1,0,0,'','Blackrock Disguise - the player has none'),
(15,12434,0,0,1,47,0,28326,64,0,0,0,0,'','Blackrock Disguise - from quest 28326 on'),
(15,12434,0,0,1,8,0,28327,0,0,1,0,0,'','Blackrock Disguise - until quest 28327 is rewarded'),
(15,12447,0,0,0,2,0,63357,1,1,1,0,0,'','Blackrock Disguise - the player has none'),
(15,12447,0,0,0,47,0,28432,74,0,0,0,0,'','Blackrock Disguise - from quest 28432 on'),
(15,12447,0,0,0,8,0,28441,0,0,1,0,0,'','Blackrock Disguise - until quest 28441 is rewarded'),
(15,12447,0,0,1,2,0,63357,1,1,1,0,0,'','Blackrock Disguise - the player has none'),
(15,12447,0,0,1,47,0,28449,64,0,0,0,0,'','Blackrock Disguise - from quest 28449 on'),
(15,12447,0,0,1,8,0,28453,0,0,1,0,0,'','Blackrock Disguise - until quest 28453 is rewarded');

-- Spells
DELETE FROM `spell_script_names` WHERE `spell_id` IN (89261,89596,89562,89447,89477,89776,89947,89868,89869,89871,90482,90483,90485);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(89261,'spell_burning_steppes_blackrock_disguise'),
(89596,'spell_burning_steppes_unmask'),
(89562,'spell_burning_steppes_discipline_cudgel'),
(89447,'spell_burning_steppes_scorpid_barb'),
(89477,'spell_burning_steppes_kodocallers_horn'),
(89776,'spell_burning_steppes_worgsaw'),
(89947,'spell_burning_steppes_assault_cinematic'),
(89868,'spell_burning_steppes_personal_guardian'),
(89869,'spell_burning_steppes_personal_guardian'),
(89871,'spell_burning_steppes_personal_guardian'),
(90482,'spell_burning_steppes_personal_guardian'),
(90483,'spell_burning_steppes_personal_guardian'),
(90485,'spell_burning_steppes_personal_guardian');

-- Keeshan, Troteman, Ariok and Eitrigg follow the player
DELETE FROM `spell_area` WHERE `area`=46 AND `spell` IN (89868,89869,89871,90482,90483,90485);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(89868,46,28184,0,0,0,2,3,10,0),
(89868,46,28321,0,0,0,2,3,8,0),
(89871,46,28321,0,0,0,2,3,8,0),
(89869,46,28314,28326,0,0,2,3,74,11),
(89869,46,28315,28326,0,0,2,3,74,11),
(89869,46,28316,28326,0,0,2,3,74,11),
(90482,46,28426,0,0,0,2,3,10,0),
(90482,46,28455,0,0,0,2,3,8,0),
(90485,46,28455,0,0,0,2,3,8,0),
(90483,46,28446,28449,0,0,2,3,74,11),
(90483,46,28447,28449,0,0,2,3,74,11),
(90483,46,28448,28449,0,0,2,3,74,11);

-- Targets of the spells and conditions of the clicks
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId`=17 AND `SourceEntry`=89776) OR (`SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (13488,90068)) OR (`SourceTypeOrReferenceId`=18 AND `SourceGroup` IN (47814,47820,47821,47822) AND `SourceEntry`=90102);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,89776,0,0,31,1,3,9697,0,0,0,0,'','Worgsaw - target is a Giant Ember Worg'),
(17,0,89776,0,0,36,1,0,0,0,1,0,0,'','Worgsaw - target is dead'),
(13,1,90068,0,0,31,0,3,48432,0,0,0,0,'','Fiery Breath - only hits the Blackrock Invaders'),
(13,3,13488,0,0,31,0,3,7033,0,0,0,0,'','Firegut Storm - only frightens and confuses the Firegut Ogre, not the people in Morgan''s Vigil'),
(13,3,13488,0,1,31,0,3,7034,0,0,0,0,'','Firegut Storm - only frightens and confuses the Firegut Ogre Mage, not the people in Morgan''s Vigil'),
(13,3,13488,0,2,31,0,3,7035,0,0,0,0,'','Firegut Storm - only frightens and confuses the Firegut Brute, not the people in Morgan''s Vigil'),
(18,47814,90102,0,0,47,0,28172,8,0,0,0,0,'','Fettered Red Whelpling - quest 28172 in progress'),
(18,47814,90102,0,0,2,0,63114,1,1,1,0,0,'','Fettered Red Whelpling - not freed yet'),
(18,47814,90102,0,1,47,0,28417,8,0,0,0,0,'','Fettered Red Whelpling - quest 28417 in progress'),
(18,47814,90102,0,1,2,0,63114,1,1,1,0,0,'','Fettered Red Whelpling - not freed yet'),
(18,47820,90102,0,0,47,0,28172,8,0,0,0,0,'','Fettered Green Whelpling - quest 28172 in progress'),
(18,47820,90102,0,0,2,0,63116,1,1,1,0,0,'','Fettered Green Whelpling - not freed yet'),
(18,47820,90102,0,1,47,0,28417,8,0,0,0,0,'','Fettered Green Whelpling - quest 28417 in progress'),
(18,47820,90102,0,1,2,0,63116,1,1,1,0,0,'','Fettered Green Whelpling - not freed yet'),
(18,47821,90102,0,0,47,0,28172,8,0,0,0,0,'','Fettered Blue Whelpling - quest 28172 in progress'),
(18,47821,90102,0,0,2,0,63117,1,1,1,0,0,'','Fettered Blue Whelpling - not freed yet'),
(18,47821,90102,0,1,47,0,28417,8,0,0,0,0,'','Fettered Blue Whelpling - quest 28417 in progress'),
(18,47821,90102,0,1,2,0,63117,1,1,1,0,0,'','Fettered Blue Whelpling - not freed yet'),
(18,47822,90102,0,0,47,0,28172,8,0,0,0,0,'','Fettered Bronze Whelpling - quest 28172 in progress'),
(18,47822,90102,0,0,2,0,63119,1,1,1,0,0,'','Fettered Bronze Whelpling - not freed yet'),
(18,47822,90102,0,1,47,0,28417,8,0,0,0,0,'','Fettered Bronze Whelpling - quest 28417 in progress'),
(18,47822,90102,0,1,2,0,63119,1,1,1,0,0,'','Fettered Bronze Whelpling - not freed yet');

-- Quest items (the chances are an estimate)
DELETE FROM `creature_loot_template` WHERE (`Entry`=9691 AND `Item`=63135) OR (`Entry`=9690 AND `Item`=63136) OR (`Entry`=9697 AND `Item`=63136) OR (`Entry`=7028 AND `Item`=63134) OR (`Entry`=7032 AND `Item`=63421) OR (`Entry`=9776 AND `Item`=63423) OR (`Entry`=9778 AND `Item`=63423) OR (`Entry`=9779 AND `Item`=63423) OR (`Entry`=48671 AND `Item`=64409);
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(9691,63135,0,60,1,0,1,0,1,1,'Venomtip Scorpid - Burning Steppes quest item'),
(9690,63136,0,75,1,0,1,0,1,1,'Ember Worg - Burning Steppes quest item'),
(9697,63136,0,75,1,0,1,0,1,1,'Giant Ember Worg - Burning Steppes quest item'),
(7028,63134,0,35,1,0,1,0,1,1,'Blackrock Warlock - Burning Steppes quest item'),
(7032,63421,0,75,1,0,1,0,1,1,'Greater Obsidian Elemental - Burning Steppes quest item'),
(9776,63423,0,75,1,0,1,0,1,1,'Flamekin Spitter - Burning Steppes quest item'),
(9778,63423,0,75,1,0,1,0,1,1,'Flamekin Torcher - Burning Steppes quest item'),
(9779,63423,0,75,1,0,1,0,1,1,'Flamekin Rager - Burning Steppes quest item'),
(48671,64409,0,100,1,0,1,0,1,1,'Flamefly - Burning Steppes quest item');

-- Texts
DELETE FROM `creature_text` WHERE `CreatureID` IN (48033,48109,48292,48312,48314,48316,48568);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(48109,0,0,'Don''t forget to put on that disguise!',12,0,100,5,0,0,48439,0,'John J. Keeshan - On accept Into the Black Tooth Hovel'),
(48568,0,0,'Don''t forget that disguise!',12,0,100,5,0,0,48782,0,'Eitrigg - On accept Into the Black Tooth Hovel'),
(48033,0,0,'Ye''ve made yer way to Chiselgrip, $g lad: lass;.  Best make yerself useful.',12,0,100,0,0,0,48746,0,'Stebben Oreknuckle - On reward Chiselgrip, the Heart of the Steppes'),
(48316,0,0,'Come on boys, let''s eat!  My favorite soldier brought enough worg for everyone!',14,0,100,22,0,0,48784,0,'General Thorg''izog - On reward A Delivery for Thorg''izog'),
(48314,0,0,'I guess I''ll just... leave the sleeping imps right over here?  Are these even... imps?  Gah!',12,0,100,1,0,0,48785,0,'Dragon-Lord Neeralak - On reward A Delivery for Neeralak'),
(48312,0,0,'You know, I''m going to be using this orb to perform a powerful ritual in just a few minutes.  Don''t tell anyone this... but I''ll be summoning a pit lord.  Redridge will bow to the Blackrock!',12,0,100,1,0,0,48786,0,'High Warlock Xi''lun - On reward A Delivery for Xi''lun'),
(48292,0,0,'Your conspirator has informed me of your plan.  I shall see you on the battlefield... painted with the ashes of the elementals.',12,0,100,1,0,0,48783,0,'Acride - On reward A Deal With a Dragon');

-- SmartAI
-- Now in the C++ scripts: Gorlop, Voodooist Timan and Blackrock War Kodo
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (9176,48100,48111,47814,47820,47821,47822,48033,48109,48110,48133,48292,48307,48568,48569);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=7039 AND `id` BETWEEN 1 AND 5) OR (`entryorguid` IN (48312,48314,48316) AND `id` IN (10,11)));
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND `entryorguid` IN (206971,206972,206973,206974,206977);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47814,0,0,1,73,0,100,0,0,0,0,0,0,56,63114,1,0,0,0,0,7,0,0,0,0,0,0,0,'Fettered Red Whelpling - On Spellclick - Add Freed Red Whelpling'),
(47814,0,1,2,61,0,100,0,0,0,0,0,0,11,90368,2,0,0,0,0,1,0,0,0,0,0,0,0,'Fettered Red Whelpling - Linked - Cast Free Whelpling'),
(47814,0,2,0,61,0,100,0,0,0,0,0,0,41,1000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Fettered Red Whelpling - Linked - Despawn'),
(47820,0,0,1,73,0,100,0,0,0,0,0,0,56,63116,1,0,0,0,0,7,0,0,0,0,0,0,0,'Fettered Green Whelpling - On Spellclick - Add Freed Green Whelpling'),
(47820,0,1,2,61,0,100,0,0,0,0,0,0,11,90369,2,0,0,0,0,1,0,0,0,0,0,0,0,'Fettered Green Whelpling - Linked - Cast Free Whelpling'),
(47820,0,2,0,61,0,100,0,0,0,0,0,0,41,1000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Fettered Green Whelpling - Linked - Despawn'),
(47821,0,0,1,73,0,100,0,0,0,0,0,0,56,63117,1,0,0,0,0,7,0,0,0,0,0,0,0,'Fettered Blue Whelpling - On Spellclick - Add Freed Blue Whelpling'),
(47821,0,1,2,61,0,100,0,0,0,0,0,0,11,90370,2,0,0,0,0,1,0,0,0,0,0,0,0,'Fettered Blue Whelpling - Linked - Cast Free Whelpling'),
(47821,0,2,0,61,0,100,0,0,0,0,0,0,41,1000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Fettered Blue Whelpling - Linked - Despawn'),
(47822,0,0,1,73,0,100,0,0,0,0,0,0,56,63119,1,0,0,0,0,7,0,0,0,0,0,0,0,'Fettered Bronze Whelpling - On Spellclick - Add Freed Bronze Whelpling'),
(47822,0,1,2,61,0,100,0,0,0,0,0,0,11,90371,2,0,0,0,0,1,0,0,0,0,0,0,0,'Fettered Bronze Whelpling - Linked - Cast Free Whelpling'),
(47822,0,2,0,61,0,100,0,0,0,0,0,0,41,1000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Fettered Bronze Whelpling - Linked - Despawn'),
(7039,0,1,0,4,0,100,0,0,0,0,0,0,30,1,2,3,4,0,0,1,0,0,0,0,0,0,0,'War Reaver - On Aggro - Random Phase 1-4'),
(7039,0,2,0,6,1,100,0,0,0,0,0,0,11,89413,2,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver - On Death - Cast Summon War Reaver Parts (Phase 1)'),
(7039,0,3,0,6,2,100,0,0,0,0,0,0,11,89416,2,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver - On Death - Cast Summon War Reaver Parts (Phase 2)'),
(7039,0,4,0,6,4,100,0,0,0,0,0,0,11,89417,2,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver - On Death - Cast Summon War Reaver Parts (Phase 3)'),
(7039,0,5,0,6,8,100,0,0,0,0,0,0,11,89418,2,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver - On Death - Cast Summon War Reaver Parts (Phase 4)'),
(206971,1,0,1,62,0,100,0,12382,0,0,0,0,56,63336,1,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - On Gossip Option 0 Selected - Add Item'),
(206971,1,1,2,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Close Gossip'),
(206971,1,2,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Despawn'),
(206971,1,3,4,62,0,100,0,12382,1,0,0,0,56,63333,1,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - On Gossip Option 1 Selected - Add Item'),
(206971,1,4,5,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Close Gossip'),
(206971,1,5,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Despawn'),
(206972,1,0,1,62,0,100,0,12383,0,0,0,0,56,63336,1,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - On Gossip Option 0 Selected - Add Item'),
(206972,1,1,2,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Close Gossip'),
(206972,1,2,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Despawn'),
(206972,1,3,4,62,0,100,0,12383,1,0,0,0,56,63335,1,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - On Gossip Option 1 Selected - Add Item'),
(206972,1,4,5,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Close Gossip'),
(206972,1,5,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Despawn'),
(206973,1,0,1,62,0,100,0,12384,0,0,0,0,56,63336,1,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - On Gossip Option 0 Selected - Add Item'),
(206973,1,1,2,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Close Gossip'),
(206973,1,2,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Despawn'),
(206973,1,3,4,62,0,100,0,12384,1,0,0,0,56,63334,1,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - On Gossip Option 1 Selected - Add Item'),
(206973,1,4,5,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Close Gossip'),
(206973,1,5,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Despawn'),
(206974,1,0,1,62,0,100,0,12385,0,0,0,0,56,63333,1,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - On Gossip Option 0 Selected - Add Item'),
(206974,1,1,2,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Close Gossip'),
(206974,1,2,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Despawn'),
(206974,1,3,4,62,0,100,0,12385,1,0,0,0,56,63335,1,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - On Gossip Option 1 Selected - Add Item'),
(206974,1,4,5,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Close Gossip'),
(206974,1,5,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'War Reaver Parts - Linked - Despawn'),
(206977,1,0,0,64,0,50,0,0,0,0,0,0,134,89466,2,0,0,0,0,7,0,0,0,0,0,0,0,'Blackrock Boots - On Use - Invoker Casts Summon Boot Spider (50% Chance)'),
(48109,0,10,0,19,0,100,0,28239,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'John J. Keeshan - On Quest 28239 Accepted - Say Line 0'),
(48568,0,10,0,19,0,100,0,28432,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eitrigg - On Quest 28432 Accepted - Say Line 0'),
(48033,0,10,0,20,0,100,0,28184,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stebben Oreknuckle - On Quest 28184 Rewarded - Say Line 0'),
(48033,0,11,0,20,0,100,0,28426,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stebben Oreknuckle - On Quest 28426 Rewarded - Say Line 0'),
(48316,0,10,0,20,0,100,0,28317,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'General Thorg''izog - On Quest 28317 Rewarded - Say Line 0'),
(48316,0,11,0,20,0,100,0,28450,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'General Thorg''izog - On Quest 28450 Rewarded - Say Line 0'),
(48314,0,10,0,20,0,100,0,28318,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dragon-Lord Neeralak - On Quest 28318 Rewarded - Say Line 0'),
(48314,0,11,0,20,0,100,0,28451,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dragon-Lord Neeralak - On Quest 28451 Rewarded - Say Line 0'),
(48312,0,10,0,20,0,100,0,28319,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'High Warlock Xi''lun - On Quest 28319 Rewarded - Say Line 0'),
(48312,0,11,0,20,0,100,0,28452,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'High Warlock Xi''lun - On Quest 28452 Rewarded - Say Line 0'),
(48292,0,10,0,20,0,100,0,28316,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Acride - On Quest 28316 Rewarded - Say Line 0'),
(48292,0,11,0,20,0,100,0,28448,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Acride - On Quest 28448 Rewarded - Say Line 0'),
(48110,0,0,1,62,0,100,0,12434,0,0,0,0,56,63357,1,0,0,0,0,7,0,0,0,0,0,0,0,'Colonel Troteman - On Gossip Option 0 Selected - Add Blackrock Disguise'),
(48110,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Colonel Troteman - Linked - Close Gossip'),
(48307,0,0,1,62,0,100,0,12434,0,0,0,0,56,63357,1,0,0,0,0,7,0,0,0,0,0,0,0,'Colonel Troteman - On Gossip Option 0 Selected - Add Blackrock Disguise'),
(48307,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Colonel Troteman - Linked - Close Gossip'),
(48568,0,0,1,62,0,100,0,12447,0,0,0,0,56,63357,1,0,0,0,0,7,0,0,0,0,0,0,0,'Eitrigg - On Gossip Option 0 Selected - Add Blackrock Disguise'),
(48568,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eitrigg - Linked - Close Gossip'),
(48569,0,0,1,62,0,100,0,12447,0,0,0,0,56,63357,1,0,0,0,0,7,0,0,0,0,0,0,0,'Eitrigg - On Gossip Option 0 Selected - Add Blackrock Disguise'),
(48569,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eitrigg - Linked - Close Gossip'),
(48133,0,0,1,62,0,100,0,12397,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'General Thorg''izog - On Gossip Option 0 Selected - Close Gossip'),
(48133,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,48156,60,0,0,0,0,0,'General Thorg''izog - Linked - Set Data 1 1 (Magma Lord Kolob)');
