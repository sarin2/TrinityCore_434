-- ---------------------------------------------------------------------------
-- Twilight Highlands (zone 4922): quests of the zone achievements 4873 (Alliance) and 5501 (Horde).
-- Quest objectives that nobody could ever fulfil: missing credits, spell focus objects, gossip options, persons and phases.
-- Several of these quests were scripted events; the scenes here are simple stand-ins with the original persons, texts and spells.
-- ---------------------------------------------------------------------------

-- Characters and objects with a script
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45171,45184,45524,45527,45644,45748,45862,45863,45864,45865,45877,45881,45904,45942,45947,46076,46112,46113,46114,46117,46118,46119,46137,46163,46243,46321,46416,46452,46456,46671,47186,47274,47380,47422,47427,47566,47826,47905,47929,48010,48116,48175,48499,48758,48759,49020,49144,49212,49380,49381,49451,49910);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (205590,206195);
-- The salvageable shredder (27622) can be clicked, the Eye of Twilight (28244, 27955) and the Vermillion Vanguard (28758) can be used
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=46100;
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (48116,47274,49910);
-- The gryphons and wind riders of the drop squads (27490, 27491) had no seats for their riders (estimate: the two seats of the Wintergarde Gryphon)
UPDATE `creature_template` SET `VehicleId`=61 WHERE `entry` IN (45881,45942) AND `VehicleId`=0;
-- 28591 Off The Wall: the turrets of the Skyshredder could not be clicked
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=49135;
-- and as persons immune to creatures they could not hit the soldiers of Highbank either
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~512 WHERE `entry`=49135;
-- and their shells hit everybody near, the zeppelin and its own turrets included: only the defenders of Highbank that the quest asks for
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (91571,91574);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,91571,0,0,31,0,3,49124,0,0,0,0,'','Skyshredder Turret - shells hit Highbank Marksman'),
(13,1,91571,0,1,31,0,3,49025,0,0,0,0,'','Skyshredder Turret - shells hit Highbank Cannoneer'),
(13,1,91571,0,2,31,0,3,49060,0,0,0,0,'','Skyshredder Turret - shells hit Highbank Cannon'),
(13,7,91574,0,0,31,0,3,49124,0,0,0,0,'','Skyshredder Turret - shells hit Highbank Marksman'),
(13,7,91574,0,1,31,0,3,49025,0,0,0,0,'','Skyshredder Turret - shells hit Highbank Cannoneer'),
(13,7,91574,0,2,31,0,3,49060,0,0,0,0,'','Skyshredder Turret - shells hit Highbank Cannon');
-- Gossip options that were never shown
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `OptionID`=0 AND `MenuID` IN (12042,12059,12067,12083,12090,12133,12343,12459);
-- 27341/27610 Scouting the Shore: the beach head
DELETE FROM `areatrigger_involvedrelation` WHERE `id` IN (6245,6304);
INSERT INTO `areatrigger_involvedrelation` (`id`,`quest`) VALUES (6245,27341),(6304,27610);
-- 28170 Night Terrors: the three shrines in The Gullet
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6654,6655,6656);
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES (6654,'SmartTrigger'),(6655,'SmartTrigger'),(6656,'SmartTrigger');

-- Spawns
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 471800 AND 471949;
DELETE FROM `creature` WHERE `guid` BETWEEN 471800 AND 471949;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) VALUES
(471800,47274,0,4922,5138,1,169,-3660.1,-5247.2,42.2,2.6,120,NULL), -- Eye of Twilight next to Garona (Horde)
(471801,48499,0,4922,5639,1,285,-3269,-4303,159.8,5,120,NULL), -- Fanny Thundermar in the ogre cave
(471802,46416,0,4922,5473,1,327,-4560,-4392,318,1,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471803,46416,0,4922,5473,1,327,-4594,-4388,314.7,2,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471804,46416,0,4922,5473,1,327,-4472,-4316,321.6,3,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471805,46416,0,4922,5473,1,327,-4380,-4312,331.8,4,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471806,46416,0,4922,5473,1,327,-4432,-4296,328.1,5,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471807,46416,0,4922,5473,1,327,-4582,-4309,315.6,6,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471808,46416,0,4922,5473,1,327,-4546,-4272,322.5,1,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471809,46416,0,4922,5473,1,327,-4616,-4294,314.9,2,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471810,46416,0,4922,5473,1,327,-4459,-4199,328.5,3,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471811,46416,0,4922,5473,1,327,-4568,-4192,329.6,4,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471812,46416,0,4922,5473,1,327,-4607,-4166,327.6,5,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471813,46416,0,4922,5473,1,327,-4549,-4160,330.5,6,90,0), -- Twilight Skyterror brought down by Lirastrasza
(471814,49873,0,4922,1037,1,328,-4118,-3640,207.4,1,90,NULL), -- Twilight Shadowdrake on the ground
(471815,49873,0,4922,1037,1,328,-4156,-3650,208.1,2,90,NULL), -- Twilight Shadowdrake on the ground
(471816,49873,0,4922,1037,1,328,-4105,-3668,205.4,3,90,NULL), -- Twilight Shadowdrake on the ground
(471817,49873,0,4922,1037,1,328,-4120,-3690,202.3,4,90,NULL), -- Twilight Shadowdrake on the ground
(471818,49873,0,4922,1037,1,328,-4145,-3688,207.7,5,90,NULL), -- Twilight Shadowdrake on the ground
(471819,49873,0,4922,1037,1,328,-4100,-3700,201.3,6,90,NULL), -- Twilight Shadowdrake on the ground
(471820,49873,0,4922,1037,1,328,-4118,-3724,199.3,1,90,NULL), -- Twilight Shadowdrake on the ground
(471821,49873,0,4922,1037,1,328,-4130,-3708,206.9,2,90,NULL), -- Twilight Shadowdrake on the ground
(471822,49873,0,4922,1037,1,328,-4095,-3655,210.9,3,90,NULL), -- Twilight Shadowdrake on the ground
(471823,49873,0,4922,1037,1,328,-4150,-3665,208.4,4,90,NULL), -- Twilight Shadowdrake on the ground
(471824,49000,0,4922,5140,1,361,-4970,-6764,7,3.2,120,NULL), -- Patch at the eastern tower of Highbank
(471825,49002,0,4922,5140,1,361,-4972,-6768,7.3,3,120,NULL), -- Ticker at the eastern tower of Highbank
(471826,49378,765,0,0,1,361,-5.1,-6.5,-17.6,4.7,120,NULL), -- Patch on the Skyshredder
(471827,49379,765,0,0,1,361,-2.5,-5.5,-17.6,4.7,120,NULL), -- Ticker on the Skyshredder
-- 28090 to 28094: the Horde walks through Dragonmaw Pass and Wyrm's Bend in the phases 318 and 319, where the Twilight's Hammer of phase 327 (Alliance) was missing
(471828,47458,0,4922,5461,1,318,-3483.31,-3759.77,68.4,5.17,300,NULL), -- Twilight Spearwarder
(471829,47458,0,4922,5461,1,318,-3497.88,-3757.94,70.09,2.02,300,NULL), -- Twilight Spearwarder
(471830,47458,0,4922,5461,1,318,-3480.87,-3756.98,68.04,4.88,300,NULL), -- Twilight Spearwarder
(471831,47458,0,4922,5461,1,318,-3492.73,-3790.79,73.82,4.52,300,NULL), -- Twilight Spearwarder
(471832,47490,0,4922,5461,1,318,-3457.55,-3741.74,69.03,0.17,300,NULL), -- Twilight Spearwarder
(471833,47490,0,4922,5461,1,318,-3520.8,-3777.94,82,3.84,300,NULL), -- Twilight Spearwarder
(471834,47490,0,4922,5461,1,318,-3519.96,-3781.49,81.78,2.56,300,NULL), -- Twilight Spearwarder
(471835,47490,0,4922,5461,1,318,-3495.61,-3786.13,73.18,3.87,300,NULL), -- Twilight Spearwarder
(471836,47490,0,4922,5461,1,318,-3483.22,-3785.89,72.9,5.05,300,NULL), -- Twilight Spearwarder
(471837,47490,0,4922,5461,1,318,-3484.02,-3747.23,67.15,3.7,300,NULL), -- Twilight Spearwarder
(471838,47490,0,4922,5461,1,318,-3480.73,-3764.17,68.89,1.44,300,NULL), -- Twilight Spearwarder
(471839,47490,0,4922,5461,1,318,-3473.56,-3799.78,76.65,6.25,300,NULL), -- Twilight Spearwarder
(471840,47490,0,4922,5461,1,318,-3469.09,-3745.22,68.44,5.69,300,NULL), -- Twilight Spearwarder
(471841,47490,0,4922,5461,1,318,-3456.76,-3759.01,72.62,5.85,300,NULL), -- Twilight Spearwarder
(471842,47490,0,4922,5461,1,318,-3488.77,-3821.22,78.66,4.13,300,NULL), -- Twilight Spearwarder
(471843,47490,0,4922,5461,1,318,-3483.82,-3787.07,73.02,5.31,300,NULL), -- Twilight Spearwarder
(471844,47490,0,4922,5461,1,318,-3490.63,-3820.62,78.6,4.68,300,NULL), -- Twilight Spearwarder
(471845,47490,0,4922,5461,1,318,-3496.4,-3753.02,68.54,3.49,300,NULL), -- Twilight Spearwarder
(471846,47490,0,4922,5461,1,318,-3488.22,-3821.66,78.69,3.93,300,NULL), -- Twilight Spearwarder
(471847,47490,0,4922,5461,1,318,-3472.23,-3798.12,76.2,5.72,300,NULL), -- Twilight Spearwarder
(471848,47490,0,4922,5461,1,318,-3469.75,-3746.88,68.75,0.02,300,NULL), -- Twilight Spearwarder
(471849,47490,0,4922,5461,1,318,-3499.23,-3774.31,71.56,3.49,300,NULL), -- Twilight Spearwarder
(471850,47490,0,4922,5461,1,318,-3500.84,-3803.23,77.51,4.28,300,NULL), -- Twilight Spearwarder
(471851,47490,0,4922,5461,1,318,-3462.96,-3762.17,72.11,5.85,300,NULL), -- Twilight Spearwarder
(471852,47490,0,4922,5461,1,318,-3492.05,-3739.5,66.37,3.84,300,NULL), -- Twilight Spearwarder
(471853,47490,0,4922,5461,1,318,-3520.02,-3762.63,79.14,3.42,300,NULL), -- Twilight Spearwarder
(471854,47490,0,4922,5461,1,318,-3476.04,-3809.45,78.79,5.39,300,NULL), -- Twilight Spearwarder
(471855,47539,0,4922,5462,1,319,-3979.05,-3985.97,186.06,2.5,300,NULL), -- Dragonmaw Gate Controller
(471856,47539,0,4922,5462,1,319,-3979.05,-3985.97,191.75,2.5,300,NULL), -- Dragonmaw Gate Controller
(471857,47539,0,4922,5462,1,319,-3979.05,-3985.97,196.46,2.5,300,NULL), -- Dragonmaw Gate Controller
(471858,47539,0,4922,5462,1,319,-3979.05,-3985.97,176.11,2.5,300,NULL), -- Dragonmaw Gate Controller
(471859,47539,0,4922,5462,1,319,-3976.26,-3988.75,175.63,2.5,300,NULL), -- Dragonmaw Gate Controller
(471860,47539,0,4922,5462,1,319,-3979.05,-3985.97,201.58,2.5,300,NULL), -- Dragonmaw Gate Controller
(471861,47539,0,4922,5462,1,319,-3979.05,-3985.97,180.7,2.5,300,NULL), -- Dragonmaw Gate Controller
(471862,47394,0,4922,5462,1,319,-3734.99,-4031.32,137.95,0.84,300,NULL), -- Twilight Guardsman
(471863,47394,0,4922,5462,1,319,-3740.2,-4022.79,138.6,0.03,300,NULL), -- Twilight Guardsman
(471864,47394,0,4922,5462,1,319,-3760.41,-4005.98,144.4,0.2,300,NULL), -- Twilight Guardsman
(471865,47394,0,4922,5462,1,319,-3803.95,-3992.99,156.47,4.03,300,NULL), -- Twilight Guardsman
(471866,47394,0,4922,5462,1,319,-3953.17,-4045.99,173.07,3.24,300,NULL), -- Twilight Guardsman
(471867,47394,0,4922,5462,1,319,-3949.59,-4070.58,175.88,1.93,300,NULL), -- Twilight Guardsman
(471868,47394,0,4922,5462,1,319,-3913.85,-3980.59,172.03,4.05,300,NULL), -- Twilight Guardsman
(471869,47394,0,4922,5462,1,319,-3929.47,-4050.8,170.9,1.99,300,NULL), -- Twilight Guardsman
(471870,47394,0,4922,5462,1,319,-4062.22,-3933.77,182.62,5.13,300,NULL), -- Twilight Guardsman
(471871,47394,0,4922,5462,1,319,-4077.29,-3945.24,183.48,5.81,300,NULL), -- Twilight Guardsman
(471872,47394,0,4922,5462,1,319,-4063.78,-3936.35,182.63,5.22,300,NULL), -- Twilight Guardsman
(471873,47394,0,4922,5462,1,319,-4108.99,-3839.19,189.74,5.62,300,NULL), -- Twilight Guardsman
(471874,47394,0,4922,5462,1,319,-4099.65,-3826.34,190.45,5.52,300,NULL), -- Twilight Guardsman
(471875,47394,0,4922,5462,1,319,-4099.17,-3822.5,190.77,5.39,300,NULL), -- Twilight Guardsman
(471876,47401,0,4922,5462,1,319,-3757.38,-4068.4,147.37,3.68,300,NULL), -- Twilight Stalker
(471877,47401,0,4922,5462,1,319,-3759.01,-4067.58,147.43,4.22,300,NULL), -- Twilight Stalker
(471878,47401,0,4922,5462,1,319,-3763.36,-4004.8,144.8,4.79,300,NULL), -- Twilight Stalker
(471879,47401,0,4922,5462,1,319,-3827.07,-4010.66,157.83,6.11,300,NULL), -- Twilight Stalker
(471880,47401,0,4922,5462,1,319,-3948.99,-4048.44,172.51,3.14,300,NULL), -- Twilight Stalker
(471881,47401,0,4922,5462,1,319,-3912.23,-3975.87,171.73,3.98,300,NULL), -- Twilight Stalker
(471882,47401,0,4922,5462,1,319,-3948.86,-4073.89,176.41,1.79,300,NULL), -- Twilight Stalker
(471883,47401,0,4922,5462,1,319,-3928.73,-4054.11,171.23,2.16,300,NULL), -- Twilight Stalker
(471884,47401,0,4922,5462,1,319,-4009.55,-3899.99,185.91,5.38,300,NULL), -- Twilight Stalker
(471885,47401,0,4922,5462,1,319,-4010.16,-3901.71,185.73,5.92,300,NULL), -- Twilight Stalker
(471886,47401,0,4922,5462,1,319,-4065.08,-3872.08,186.82,5.97,300,NULL), -- Twilight Stalker
(471887,47401,0,4922,5462,1,319,-4087.53,-3808.08,191.94,4.83,300,NULL), -- Twilight Stalker
(471888,47406,0,4922,5462,1,319,-3685.15,-4030.25,143.87,1.13,300,NULL), -- Twilight Sentinel
(471889,47406,0,4922,5462,1,319,-3720.59,-3997.73,142.36,5.34,300,NULL), -- Twilight Sentinel
(471890,47406,0,4922,5462,1,319,-3704.75,-4034.9,144.24,1.24,300,NULL), -- Twilight Sentinel
(471891,47406,0,4922,5462,1,319,-3716.12,-3995.97,142.41,5.27,300,NULL), -- Twilight Sentinel
(471892,47406,0,4922,5462,1,319,-3733.44,-3999.98,144.08,5.71,300,NULL), -- Twilight Sentinel
(471893,47406,0,4922,5462,1,319,-3719.99,-4036.23,144.62,1.15,300,NULL), -- Twilight Sentinel
(471894,47406,0,4922,5462,1,319,-3694.08,-4030.35,143.62,1.34,300,NULL), -- Twilight Sentinel
(471895,47406,0,4922,5462,1,319,-3693.24,-3993.59,142.52,5.1,300,NULL), -- Twilight Sentinel
(471896,47406,0,4922,5462,1,319,-3765.4,-4006.97,145.42,4.3,300,NULL), -- Twilight Sentinel
(471897,47406,0,4922,5462,1,319,-3780.49,-4018.23,151.27,3.4,300,NULL), -- Twilight Sentinel
(471898,47406,0,4922,5462,1,319,-3774.13,-3983.85,150.45,5.53,300,NULL), -- Twilight Sentinel
(471899,47406,0,4922,5462,1,319,-3784.8,-4021.68,151.87,0.91,300,NULL), -- Twilight Sentinel
(471900,47406,0,4922,5462,1,319,-3812.72,-4004.85,156.29,0.85,300,NULL), -- Twilight Sentinel
(471901,47406,0,4922,5462,1,319,-3825.51,-4059.76,159.68,3.9,300,NULL), -- Twilight Sentinel
(471902,47406,0,4922,5462,1,319,-3873.71,-4041.28,168.09,0.23,300,NULL), -- Twilight Sentinel
(471903,47406,0,4922,5462,1,319,-3843.34,-4078.93,171.56,1.19,300,NULL), -- Twilight Sentinel
(471904,47406,0,4922,5462,1,319,-3860.5,-4089.69,183.14,0.89,300,NULL), -- Twilight Sentinel
(471905,47406,0,4922,5462,1,319,-3875.2,-4038.64,168.05,0.28,300,NULL), -- Twilight Sentinel
(471906,47406,0,4922,5462,1,319,-3865.52,-4076.2,172.62,0.56,300,NULL), -- Twilight Sentinel
(471907,47406,0,4922,5462,1,319,-3826.95,-4080.09,173.27,1.26,300,NULL), -- Twilight Sentinel
(471908,47406,0,4922,5462,1,319,-3915.59,-3988.04,173.37,5.38,300,NULL), -- Twilight Sentinel
(471909,47406,0,4922,5462,1,319,-3917.01,-3989.7,173.25,5.39,300,NULL), -- Twilight Sentinel
(471910,47406,0,4922,5462,1,319,-3919.86,-3989.42,173.39,5.22,300,NULL), -- Twilight Sentinel
(471911,47406,0,4922,5462,1,319,-3942.25,-4044.43,173.52,0.1,300,NULL), -- Twilight Sentinel
(471912,47406,0,4922,5462,1,319,-3947.81,-4047.48,172.31,2.75,300,NULL), -- Twilight Sentinel
(471913,47406,0,4922,5462,1,319,-3943.82,-4042.12,173.51,0.19,300,NULL), -- Twilight Sentinel
(471914,47406,0,4922,5462,1,319,-4019.53,-3939.07,188.7,4.97,300,NULL), -- Twilight Sentinel
(471915,47406,0,4922,5462,1,319,-4028.15,-3938.48,186.09,5.22,300,NULL), -- Twilight Sentinel
(471916,47406,0,4922,5462,1,319,-4031.98,-3939.18,186.47,5.01,300,NULL), -- Twilight Sentinel
(471917,47406,0,4922,5462,1,319,-3909.25,-3976.34,172.09,4.35,300,NULL), -- Twilight Sentinel
(471918,47406,0,4922,5462,1,319,-3951.01,-4076,177.04,2.16,300,NULL), -- Twilight Sentinel
(471919,47406,0,4922,5462,1,319,-3901.31,-4004,167.6,2.84,300,NULL), -- Twilight Sentinel
(471920,47406,0,4922,5462,1,319,-3901.38,-4005.68,167.37,2.83,300,NULL), -- Twilight Sentinel
(471921,47406,0,4922,5462,1,319,-3930.89,-4056.22,171.53,1.9,300,NULL), -- Twilight Sentinel
(471922,47406,0,4922,5462,1,319,-3898.78,-4003.26,167.23,3.51,300,NULL), -- Twilight Sentinel
(471923,47406,0,4922,5462,1,319,-3898.44,-4005.07,166.96,3.09,300,NULL), -- Twilight Sentinel
(471924,47406,0,4922,5462,1,319,-4060.82,-3887.77,188.05,4.33,300,NULL), -- Twilight Sentinel
(471925,47406,0,4922,5462,1,319,-4070.52,-3876.26,185.86,6.05,300,NULL), -- Twilight Sentinel
(471926,47406,0,4922,5462,1,319,-4094.53,-3936.55,185.74,5.83,300,NULL), -- Twilight Sentinel
(471927,47406,0,4922,5462,1,319,-4058.29,-3890.51,188.1,4.22,300,NULL), -- Twilight Sentinel
(471928,47406,0,4922,5462,1,319,-4095.64,-3933.74,186.59,5.85,300,NULL), -- Twilight Sentinel
(471929,47406,0,4922,5462,1,319,-4062.49,-3832.1,189.84,4.17,300,NULL), -- Twilight Sentinel
(471930,47406,0,4922,5462,1,319,-4091.88,-3810.99,191.56,4.8,300,NULL), -- Twilight Sentinel
(471931,47406,0,4922,5462,1,319,-4064.95,-3788.97,194.3,4.07,300,NULL), -- Twilight Sentinel
(471932,47406,0,4922,5462,1,319,-4068.85,-3786.29,195.04,4.22,300,NULL), -- Twilight Sentinel
(471933,47407,0,4922,5462,1,319,-3806.65,-4044.93,152.81,6.15,300,NULL), -- Twilight Earthbinder
(471934,47407,0,4922,5462,1,319,-4062.19,-3808.31,191.73,1.5,300,NULL), -- Twilight Earthbinder
(471935,47409,0,4922,5462,1,319,-3760.4,-4070.17,147.62,0.86,300,NULL), -- Twilight Cryomagus
(471936,47409,0,4922,5462,1,319,-3815.27,-4019.97,159.07,5.62,300,NULL), -- Twilight Cryomagus
(471937,47409,0,4922,5462,1,319,-3814.87,-4022.09,159,5.69,300,NULL), -- Twilight Cryomagus
(471938,47409,0,4922,5462,1,319,-3816.76,-4023.05,159.27,5.78,300,NULL), -- Twilight Cryomagus
(471939,47409,0,4922,5462,1,319,-3908.06,-4056.33,169.29,2.09,300,NULL), -- Twilight Cryomagus
(471940,47409,0,4922,5462,1,319,-3906.17,-4055.37,168.86,2.41,300,NULL), -- Twilight Cryomagus
(471941,47409,0,4922,5462,1,319,-3906.57,-4053.25,168.74,2.41,300,NULL), -- Twilight Cryomagus
(471942,47409,0,4922,5462,1,319,-4007.41,-3902.75,185.75,2.55,300,NULL), -- Twilight Cryomagus
(471943,47409,0,4922,5462,1,319,-4044.31,-3815.27,200.94,3.8,300,NULL), -- Twilight Cryomagus
(471944,47409,0,4922,5462,1,319,-4042.79,-3816.83,200.6,3.77,300,NULL); -- Twilight Cryomagus
INSERT INTO `creature_addon` (`guid`,`auras`) VALUES
(471831,'32064'),
(471897,'88679'),
(471899,'88679'),
(471927,'88679'),
(471935,'79865'),
(471936,'79865'),
(471937,'79865'),
(471938,'79865'),
(471939,'79865'),
(471940,'79865'),
(471941,'79865'),
(471942,'79865'),
(471943,'79865'),
(471944,'79865');
-- Patch waits behind the gate for the Horde (end of 28092, start of 28093 and 28094)
UPDATE `creature` SET `PhaseId`=319 WHERE `guid`=470343 AND `id`=47374;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 471700 AND 471759;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(471701,205822,0,4922,5472,1,169,-4575,-4669,212.4,0,0,1,120,255,1), -- Citadel Gates Tower Top
(471702,205822,0,4922,5472,1,169,-4344,-4578,219.6,0,0,1,120,255,1), -- Citadel Gates Tower Top
(471703,206107,0,4922,5473,1,169,-4573.2,-4137.4,330.2,0,0,1,120,255,1), -- Chained Lirastrasza Spell Focus
(471704,206300,0,4922,5473,1,169,-5100.3,-4356.5,297.5,0,0,1,120,255,1), -- Fire Portal (spell focus)
(471705,206887,0,4922,5595,1,169,-4895,-5798,19.9,0,0,1,120,255,1), -- Obsidian Tree Focus
(471709,207296,0,4922,5140,1,361,-4848.2,-6591.8,17.5,0,0,1,120,255,1), -- Skyshredder Bomb Focus (at Flintlocke's cannon)
(471710,207296,0,4922,5140,1,361,-4848.2,-6591.8,9.5,0,0,1,120,255,1), -- Skyshredder Bomb Focus (below Flintlocke's cannon)
(471711,207296,765,0,0,1,361,-3.4,-7.7,-23.8,0,0,1,120,255,1), -- Skyshredder Bomb Focus (lower chamber of the zeppelin)
(471712,207295,0,4922,5140,1,361,-4925.1,-6736.3,5.5,0,0,1,120,255,1), -- Ticker Bomb Focus
(471713,207295,0,4922,5140,1,361,-4876.1,-6643.4,10.9,0,0,1,120,255,1), -- Ticker Bomb Focus
(471714,207295,0,4922,5140,1,361,-4733.2,-6761.2,7.4,0,0,1,120,255,1), -- Ticker Bomb Focus
(471715,207295,0,4922,5140,1,361,-4703.3,-6656.4,7.1,0,0,1,120,255,1), -- Ticker Bomb Focus
(471716,206675,0,4922,5461,1,318,-3489.69,-3783.72,73.7,5.66,0.306575,-0.951847,300,255,1), -- Twilight Caravan Chest (Horde)
(471717,206674,0,4922,5461,1,318,-3486.4,-3736.05,67.31,4.48,0.784316,-0.620362,300,255,1), -- Twilight Caravan Chest (Horde)
(471718,206657,0,4922,5462,1,319,-3987.38,-4002.61,174.96,2.51,0.951056,0.309017,300,255,1), -- Dragonmaw Gate, closed (Horde)
(471719,206657,0,4922,5462,1,319,-3970.16,-3970.2,176.87,5.59,-0.34202,0.939693,300,255,1); -- Dragonmaw Gate, closed (Horde)

-- Phases
-- 27494/27495: the hidden explosives must be there before the attack; 27647: the ale kegs in the cellar are there from the start
UPDATE `gameobject` SET `PhaseId`=283 WHERE `id`=205590 AND `PhaseId`=327;
UPDATE `gameobject` SET `PhaseId`=169 WHERE `id`=206203 AND `PhaseId`=285;
DELETE FROM `phase_area` WHERE (`AreaId`=5472 AND `PhaseId`=169) OR (`AreaId`=5472 AND `PhaseId`=283) OR (`AreaId`=5472 AND `PhaseId`=327) OR (`AreaId`=5472 AND `PhaseId`=285) OR (`AreaId`=5475 AND `PhaseId`=169) OR (`AreaId`=5475 AND `PhaseId`=283) OR (`AreaId`=5473 AND `PhaseId`=169) OR (`AreaId`=5473 AND `PhaseId`=327) OR (`AreaId`=5503 AND `PhaseId`=169) OR (`AreaId`=5503 AND `PhaseId`=327) OR (`AreaId`=5563 AND `PhaseId`=169) OR (`AreaId`=5563 AND `PhaseId`=327) OR (`AreaId`=5667 AND `PhaseId`=169) OR (`AreaId`=5667 AND `PhaseId`=327) OR (`AreaId`=5493 AND `PhaseId`=169) OR (`AreaId`=5493 AND `PhaseId`=285) OR (`AreaId`=1037 AND `PhaseId`=169) OR (`AreaId`=1037 AND `PhaseId`=327) OR (`AreaId`=5462 AND `PhaseId`=328) OR (`AreaId`=1037 AND `PhaseId`=328);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(5472,169,'Twilight Highlands - Twilight Gate - Default phase'),
(5472,283,'Twilight Highlands - Twilight Gate - Phase 283 before the attack'),
(5472,327,'Twilight Highlands - Twilight Gate - Phase 327 during the attack (Alliance)'),
(5472,285,'Twilight Highlands - Twilight Gate - Phase 285 during the attack (Horde)'),
(5475,169,'Twilight Highlands - Den of the Disciples - Default phase'),
(5475,283,'Twilight Highlands - Den of the Disciples - Phase 283 before the attack'),
(5473,169,'Twilight Highlands - Twilight Citadel - Default phase'),
(5473,327,'Twilight Highlands - Twilight Citadel - Phase 327 during Coup de Grace'),
(5503,169,'Twilight Highlands - Twilight Citadel, northern part - Default phase'),
(5503,327,'Twilight Highlands - Twilight Citadel, northern part - Phase 327 during Coup de Grace'),
(5563,169,'Twilight Highlands - Twilight Citadel, eastern part - Default phase'),
(5563,327,'Twilight Highlands - Twilight Citadel, eastern part - Phase 327 during Coup de Grace'),
(5667,169,'Twilight Highlands - Twilight Citadel, western part - Default phase'),
(5667,327,'Twilight Highlands - Twilight Citadel, western part - Phase 327 during Coup de Grace'),
(5493,169,'Twilight Highlands - Firebeard''s Patrol, sky - Default phase'),
(5493,285,'Twilight Highlands - Firebeard''s Patrol, sky - Phase 285 during Dropping the Hammer'),
(1037,169,'Twilight Highlands - Grim Batol - Default phase'),
(1037,327,'Twilight Highlands - Grim Batol - Phase 327 during Battle of Life and Death'),
(5462,328,'Twilight Highlands - Wyrm''s Bend - Phase 328 during Battle of Life and Death'),
(1037,328,'Twilight Highlands - Grim Batol - Phase 328 during Battle of Life and Death');

-- Conditions
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=45171 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12042 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=46100 AND `SourceEntry`=85897 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12059 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12067 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=45877 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=45877 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85478 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85481 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12083 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12090 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=46456 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12133 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=46671 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=206195 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=206195 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=206195 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=48116 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=47274 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=47566 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12343 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=6654 AND `SourceId`=2;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=6655 AND `SourceId`=2;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=6656 AND `SourceId`=2;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=6654 AND `SourceId`=2;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=6655 AND `SourceId`=2;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=6656 AND `SourceId`=2;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=-378641 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=48499 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=48499 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12459 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=92245 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=4 AND `SourceEntry`=91976 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=49020 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=49910 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=283 AND `SourceEntry`=5472 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=283 AND `SourceEntry`=5475 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=327 AND `SourceEntry`=5472 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=285 AND `SourceEntry`=5472 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=327 AND `SourceEntry`=5473 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=327 AND `SourceEntry`=5503 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=327 AND `SourceEntry`=5563 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=327 AND `SourceEntry`=5667 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=285 AND `SourceEntry`=5493 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=327 AND `SourceEntry`=1037 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=328 AND `SourceEntry`=1037 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=328 AND `SourceEntry`=5462 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=327 AND `SourceEntry`=5462 AND `SourceId`=0 AND `ElseGroup` IN (1,2);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=319 AND `SourceEntry`=5462 AND `SourceId`=0 AND `ElseGroup` IN (1,2);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=49135 AND `SourceEntry`=57346;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,45171,0,0,47,0,27200,8,0,0,0,0,'','Restart the scene only while quest 27200 is in progress and Ophelia is not there'),
(22,2,45171,0,0,29,0,45184,80,0,1,0,0,'','Restart the scene only while quest 27200 is in progress and Ophelia is not there'),
(22,2,45171,0,0,29,0,45183,80,0,1,0,0,'','Restart the scene only while quest 27200 is in progress and Ophelia is not there'),
(15,12042,0,0,0,47,0,27468,8,0,0,0,0,'','Show gossip option only while quest 27468 is in progress'),
(18,46100,85897,0,0,47,0,27622,8,0,0,0,0,'','Salvageable Shredder - click only while quest 27622 is in progress'),
(15,12059,0,0,0,47,0,27490,8,0,0,0,0,'','Show gossip option only while quest 27490 is in progress'),
(15,12067,0,0,0,47,0,27491,8,0,0,0,0,'','Show gossip option only while quest 27491 is in progress'),
(22,1,45877,0,0,47,0,27490,8,0,0,0,0,'','SI:7 Drop - only with the squad nearby'),
(22,1,45877,0,0,29,0,45881,120,0,0,0,0,'','SI:7 Drop - only with the squad nearby'),
(22,4,45877,0,0,47,0,27491,8,0,0,0,0,'','Kor''kron Drop - only with the squad nearby'),
(22,4,45877,0,0,29,0,45942,120,0,0,0,0,'','Kor''kron Drop - only with the squad nearby'),
(13,1,85478,0,0,31,0,3,45865,0,0,0,0,'','Spell 85478 - target 45865'),
(13,1,85478,0,1,31,0,3,45864,0,0,0,0,'','Spell 85478 - target 45864'),
(13,1,85478,0,2,31,0,3,45863,0,0,0,0,'','Spell 85478 - target 45863'),
(13,1,85478,0,3,31,0,3,45862,0,0,0,0,'','Spell 85478 - target 45862'),
(13,1,85481,0,0,31,0,3,45865,0,0,0,0,'','Spell 85481 - target 45865'),
(13,1,85481,0,1,31,0,3,45864,0,0,0,0,'','Spell 85481 - target 45864'),
(13,1,85481,0,2,31,0,3,45863,0,0,0,0,'','Spell 85481 - target 45863'),
(13,1,85481,0,3,31,0,3,45862,0,0,0,0,'','Spell 85481 - target 45862'),
(15,12083,0,0,0,47,0,27502,8,0,0,0,0,'','Show gossip option only while quest 27502 is in progress'),
(15,12090,0,0,0,47,0,27503,8,0,0,0,0,'','Show gossip option only while quest 27503 is in progress'),
(22,1,46456,0,0,47,0,27700,8,0,0,0,0,'','Run only while quest 27700/27701 is in progress'),
(22,1,46456,0,1,47,0,27701,8,0,0,0,0,'','Run only while quest 27700/27701 is in progress'),
(15,12133,0,0,0,47,0,27720,8,0,0,0,0,'','Show gossip option only while quest 27720 is in progress'),
(15,12133,0,0,1,47,0,28885,8,0,0,0,0,'','Show gossip option only while quest 28885 is in progress'),
(22,2,46671,0,0,47,0,27744,8,0,0,0,0,'','Run only while quest 27744 is in progress'),
(22,1,206195,1,0,47,0,27752,8,0,0,0,0,'','Run only while quest 27752 is in progress'),
(22,2,206195,1,0,47,0,27747,8,0,0,0,0,'','Run only while quest 27747 is in progress'),
(22,3,206195,1,0,47,0,27752,8,0,0,0,0,'','Run only while quest 27752/27747 is in progress'),
(22,3,206195,1,1,47,0,27747,8,0,0,0,0,'','Run only while quest 27752/27747 is in progress'),
(22,1,48116,0,0,47,0,28244,8,0,0,0,0,'','Run only while quest 28244 is in progress'),
(22,1,47274,0,0,47,0,27955,8,0,0,0,0,'','Run only while quest 27955 is in progress'),
(22,1,47566,0,0,47,0,28093,8,0,0,0,0,'','Run only while quest 28093/28109 is in progress'),
(22,1,47566,0,1,47,0,28109,8,0,0,0,0,'','Run only while quest 28093/28109 is in progress'),
(15,12343,0,0,0,47,0,28170,8,0,0,0,0,'','Show gossip option only while quest 28170 is in progress'),
(22,1,6654,2,0,47,0,28170,8,0,0,0,0,'','Shrine - only in the spirit realm while quest 28170 is in progress'),
(22,1,6654,2,0,1,0,88981,0,0,0,0,0,'','Shrine - only in the spirit realm while quest 28170 is in progress'),
(22,1,6655,2,0,47,0,28170,8,0,0,0,0,'','Shrine - only in the spirit realm while quest 28170 is in progress'),
(22,1,6655,2,0,1,0,88981,0,0,0,0,0,'','Shrine - only in the spirit realm while quest 28170 is in progress'),
(22,1,6656,2,0,47,0,28170,8,0,0,0,0,'','Shrine - only in the spirit realm while quest 28170 is in progress'),
(22,1,6656,2,0,1,0,88981,0,0,0,0,0,'','Shrine - only in the spirit realm while quest 28170 is in progress'),
(22,2,6654,2,0,47,0,28170,2,0,0,0,0,'','Shrine - end of the trance when quest 28170 is complete'),
(22,2,6655,2,0,47,0,28170,2,0,0,0,0,'','Shrine - end of the trance when quest 28170 is complete'),
(22,2,6656,2,0,47,0,28170,2,0,0,0,0,'','Shrine - end of the trance when quest 28170 is complete'),
(22,6,-378641,0,0,47,0,28247,8,0,0,0,0,'','Baleflame - only while quest 28247 is in progress and Obsidia is not there'),
(22,6,-378641,0,0,29,0,47929,150,0,1,0,0,'','Baleflame - only while quest 28247 is in progress and Obsidia is not there'),
(22,1,48499,0,0,47,0,28378,8,0,0,0,0,'','Run only while quest 28378 is in progress'),
(22,2,48499,0,0,47,0,28378,8,0,0,0,0,'','Run only while quest 28378 is in progress'),
(15,12459,0,0,0,47,0,28409,8,0,0,0,0,'','Show gossip option only while quest 28409 is in progress'),
(13,1,92245,0,0,31,0,3,49451,0,0,0,0,'','Spell 92245 - target 49451'),
(13,4,91976,0,0,31,0,3,49381,0,0,0,0,'','Spell 91976 - target 49381'),
(13,4,91976,0,1,31,0,3,49380,0,0,0,0,'','Spell 91976 - target 49380'),
(13,4,91976,0,2,31,0,3,49144,0,0,0,0,'','Spell 91976 - target 49144'),
(22,2,49020,0,0,47,0,28598,8,0,0,0,0,'','Run only while quest 28598 is in progress'),
(22,1,49910,0,0,47,0,28758,8,0,0,0,0,'','Run only while quest 28758 is in progress'),
(26,283,5472,0,0,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,0,47,0,27502,33,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,1,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,1,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,1,47,0,27492,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,2,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,2,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,2,47,0,27490,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,3,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,3,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,3,47,0,27494,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,4,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,4,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,4,47,0,27496,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,5,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,5,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,5,47,0,27588,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,6,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,6,47,0,27503,33,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,7,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,7,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,7,47,0,27493,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,8,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,8,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,8,47,0,27491,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,9,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,9,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,9,47,0,27495,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,10,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,10,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,10,47,0,27497,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,11,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,11,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5472,0,11,47,0,27590,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,0,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,0,47,0,27502,33,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,1,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,1,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,1,47,0,27492,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,2,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,2,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,2,47,0,27490,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,3,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,3,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,3,47,0,27494,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,4,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,4,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,4,47,0,27496,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,5,6,0,469,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,5,47,0,27502,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,5,47,0,27588,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,6,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,6,47,0,27503,33,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,7,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,7,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,7,47,0,27493,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,8,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,8,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,8,47,0,27491,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,9,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,9,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,9,47,0,27495,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,10,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,10,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,10,47,0,27497,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,11,6,0,67,0,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,11,47,0,27503,64,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,283,5475,0,11,47,0,27590,43,0,0,0,0,'','Phase 283 (gate held by the ogres) until Up to the Citadel, and afterwards while a quest at the gate is still open'),
(26,327,5472,0,0,47,0,27502,10,0,0,0,0,'','Phase 327 (attack on the gate, Alliance) during and after quest 27502'),
(26,327,5472,0,1,47,0,27502,64,0,0,0,0,'','Phase 327 (attack on the gate, Alliance) during and after quest 27502'),
(26,327,5472,0,1,47,0,27492,64,0,0,0,0,'','Phase 327 (attack on the gate, Alliance) during and after quest 27502'),
(26,327,5472,0,1,47,0,27490,64,0,0,0,0,'','Phase 327 (attack on the gate, Alliance) during and after quest 27502'),
(26,327,5472,0,1,47,0,27494,64,0,0,0,0,'','Phase 327 (attack on the gate, Alliance) during and after quest 27502'),
(26,327,5472,0,1,47,0,27496,64,0,0,0,0,'','Phase 327 (attack on the gate, Alliance) during and after quest 27502'),
(26,327,5472,0,1,47,0,27588,64,0,0,0,0,'','Phase 327 (attack on the gate, Alliance) during and after quest 27502'),
(26,285,5472,0,0,47,0,27503,10,0,0,0,0,'','Phase 285 (attack on the gate, Horde) during and after quest 27503'),
(26,285,5472,0,1,47,0,27503,64,0,0,0,0,'','Phase 285 (attack on the gate, Horde) during and after quest 27503'),
(26,285,5472,0,1,47,0,27493,64,0,0,0,0,'','Phase 285 (attack on the gate, Horde) during and after quest 27503'),
(26,285,5472,0,1,47,0,27491,64,0,0,0,0,'','Phase 285 (attack on the gate, Horde) during and after quest 27503'),
(26,285,5472,0,1,47,0,27495,64,0,0,0,0,'','Phase 285 (attack on the gate, Horde) during and after quest 27503'),
(26,285,5472,0,1,47,0,27497,64,0,0,0,0,'','Phase 285 (attack on the gate, Horde) during and after quest 27503'),
(26,285,5472,0,1,47,0,27590,64,0,0,0,0,'','Phase 285 (attack on the gate, Horde) during and after quest 27503'),
(26,327,5473,0,0,47,0,27702,10,0,0,0,0,'','Phase 327 while quest 27702 or 27703 is taken'),
(26,327,5473,0,1,47,0,27703,10,0,0,0,0,'','Phase 327 while quest 27702 or 27703 is taken'),
(26,327,5503,0,0,47,0,27702,10,0,0,0,0,'','Phase 327 while quest 27702 or 27703 is taken'),
(26,327,5503,0,1,47,0,27703,10,0,0,0,0,'','Phase 327 while quest 27702 or 27703 is taken'),
(26,327,5563,0,0,47,0,27702,10,0,0,0,0,'','Phase 327 while quest 27702 or 27703 is taken'),
(26,327,5563,0,1,47,0,27703,10,0,0,0,0,'','Phase 327 while quest 27702 or 27703 is taken'),
(26,327,5667,0,0,47,0,27702,10,0,0,0,0,'','Phase 327 while quest 27702 or 27703 is taken'),
(26,327,5667,0,1,47,0,27703,10,0,0,0,0,'','Phase 327 while quest 27702 or 27703 is taken'),
(26,285,5493,0,0,47,0,27817,10,0,0,0,0,'','Phase 285 while quest 27817 is taken'),
(26,327,1037,0,0,47,0,28758,10,0,0,0,0,'','Phase 327 while quest 28758 is taken'),
(26,328,1037,0,0,47,0,28758,10,0,0,0,0,'','Phase 328 while quest 28758 is taken'),
(26,328,5462,0,0,47,0,28758,10,0,0,0,0,'','Phase 328 while quest 28758 is taken'),
(26,327,5462,0,1,47,0,28108,64,0,0,0,0,'','Phase 327 in area 5462 if quest 28108 is rewarded and quest 28109 is not'),
(26,327,5462,0,1,47,0,28109,43,0,0,0,0,'','Phase 327 in area 5462 if quest 28108 is rewarded and quest 28109 is not'),
(26,327,5462,0,2,47,0,28108,64,0,0,0,0,'','Phase 327 in area 5462 if quest 28108 is rewarded and quest 28107 is not'),
(26,327,5462,0,2,47,0,28107,43,0,0,0,0,'','Phase 327 in area 5462 if quest 28108 is rewarded and quest 28107 is not'),
(26,319,5462,0,1,47,0,28092,64,0,0,0,0,'','Phase 319 in area 5462 if quest 28092 is rewarded and quest 28093 is not'),
(26,319,5462,0,1,47,0,28093,43,0,0,0,0,'','Phase 319 in area 5462 if quest 28092 is rewarded and quest 28093 is not'),
(26,319,5462,0,2,47,0,28092,64,0,0,0,0,'','Phase 319 in area 5462 if quest 28092 is rewarded and quest 28094 is not'),
(26,319,5462,0,2,47,0,28094,43,0,0,0,0,'','Phase 319 in area 5462 if quest 28092 is rewarded and quest 28094 is not'),
(18,49135,57346,0,0,47,0,28591,8,0,0,0,0,'','Skyshredder Turret - only while quest 28591 is in progress');

-- 28244 Eye Spy: who died after accepting lost the aura that shows the Eye of Twilight, it comes back in Thundermar while the quest is in progress
DELETE FROM `spell_area` WHERE `spell`=89486 AND `area`=5142 AND `quest_start`=28244;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (89486,5142,28244,0,0,0,2,3,8,0);

-- Scripts
DELETE FROM `smart_scripts` WHERE `entryorguid`=47539 AND `source_type`=0 AND `id` IN (1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45171 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4517100 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45184 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45524 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4552400 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45527 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46112 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4611200 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45904 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45881 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45947 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45942 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45877 AND `source_type`=0 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=205590 AND `source_type`=1 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45644 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45865 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45864 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45863 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45862 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46076 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46114 AND `source_type`=0 AND `id` IN (0,1,2,4,5);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4611400 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46113 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46137 AND `source_type`=0 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46117 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46119 AND `source_type`=0 AND `id` IN (0,1,4,5);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4611900 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46118 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46163 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45748 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46456 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46452 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46416 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46243 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4624300 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46671 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=206195 AND `source_type`=1 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47186 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46321 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48010 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48175 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48116 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47274 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47380 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47427 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47422 AND `source_type`=0 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47566 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47826 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=6654 AND `source_type`=2 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=6655 AND `source_type`=2 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=6656 AND `source_type`=2 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=-378641 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47929 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5,6,7);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48499 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4849900 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48758 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48759 AND `source_type`=0 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=49451 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=49381 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=49380 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=49144 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=49020 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4902000 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49212 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=49910 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45171,0,0,0,19,0,100,0,27200,0,0,0,0,80,4517100,0,2,0,0,0,1,0,0,0,0,0,0,0,'Ephram Hardstone - On quest ''Siren''s Song'' accepted - start the scene'),
(45171,0,1,0,64,0,100,0,0,0,0,0,0,80,4517100,0,2,0,0,0,1,0,0,0,0,0,0,0,'Ephram Hardstone - On talk while the quest is in progress - start the scene again'),
(45171,0,2,0,38,0,100,0,1,1,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ephram Hardstone - On Ophelia dead - say line 6'),
(4517100,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ephram Hardstone - Siren''s Song, step 1'),
(4517100,9,1,0,0,0,100,0,4000,4000,0,0,0,12,45183,3,18000,0,0,0,8,0,0,0,-4991.4,-6455.3,-3.3,0.42,'Ephram Hardstone - Siren''s Song, step 2'),
(4517100,9,2,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ephram Hardstone - Siren''s Song, step 3'),
(4517100,9,3,0,0,0,100,0,4000,4000,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ephram Hardstone - Siren''s Song, step 4'),
(4517100,9,4,0,0,0,100,0,3500,3500,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ephram Hardstone - Siren''s Song, step 5'),
(4517100,9,5,0,0,0,100,0,3500,3500,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ephram Hardstone - Siren''s Song, step 6'),
(4517100,9,6,0,0,0,100,0,5000,5000,0,0,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ephram Hardstone - Siren''s Song, step 7'),
(4517100,9,7,0,0,0,100,0,1000,1000,0,0,0,12,45184,4,60000,0,0,0,8,0,0,0,-4991.4,-6455.3,-3.3,0.42,'Ephram Hardstone - Siren''s Song, step 8'),
(4517100,9,8,0,0,0,100,0,500,500,0,0,0,45,2,2,0,0,0,0,19,45184,80,0,0,0,0,0,'Ephram Hardstone - Siren''s Song, step 9'),
(45184,0,0,0,38,0,100,0,2,2,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Ophelia - On data set - attack the closest player'),
(45184,0,1,2,6,0,100,0,0,0,0,0,0,26,27200,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ophelia - On death - quest 27200 done (1/2)'),
(45184,0,2,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,45171,80,0,0,0,0,0,'Ophelia - On death - quest 27200 done (2/2)'),
(45524,0,0,1,62,0,100,0,12042,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Siege Tank Commander - On gossip option - quest credit 45580 and start the defence (1/4)'),
(45524,0,1,2,61,0,100,0,0,0,0,0,0,33,45580,0,0,0,0,0,7,0,0,0,0,0,0,0,'Siege Tank Commander - On gossip option - quest credit 45580 and start the defence (2/4)'),
(45524,0,2,3,61,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Siege Tank Commander - On gossip option - quest credit 45580 and start the defence (3/4)'),
(45524,0,3,0,61,0,100,0,0,0,0,0,0,80,4552400,0,2,0,0,0,1,0,0,0,0,0,0,0,'Siege Tank Commander - On gossip option - quest credit 45580 and start the defence (4/4)'),
(4552400,9,0,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Siege Tank Commander - Siege Tank Rescue, step 1'),
(4552400,9,1,0,0,0,100,0,500,500,0,0,0,45,1,1,0,0,0,0,19,45527,15,0,0,0,0,0,'Siege Tank Commander - Siege Tank Rescue, step 2'),
(4552400,9,2,0,0,0,100,0,5000,5000,0,0,0,12,45187,4,20000,1,0,0,7,0,0,0,14,9,1.5,0,'Siege Tank Commander - Siege Tank Rescue, step 3'),
(4552400,9,3,0,0,0,100,0,8000,8000,0,0,0,12,45187,4,20000,1,0,0,7,0,0,0,-12,12,1.5,0,'Siege Tank Commander - Siege Tank Rescue, step 4'),
(4552400,9,4,0,0,0,100,0,9000,9000,0,0,0,12,45187,4,20000,1,0,0,7,0,0,0,15,-6,1.5,0,'Siege Tank Commander - Siege Tank Rescue, step 5'),
(4552400,9,5,0,0,0,100,0,9000,9000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Siege Tank Commander - Siege Tank Rescue, step 6'),
(4552400,9,6,0,0,0,100,0,0,0,0,0,0,12,45187,4,20000,1,0,0,7,0,0,0,-10,-13,1.5,0,'Siege Tank Commander - Siege Tank Rescue, step 7'),
(4552400,9,7,0,0,0,100,0,9000,9000,0,0,0,12,45187,4,20000,1,0,0,7,0,0,0,13,10,1.5,0,'Siege Tank Commander - Siege Tank Rescue, step 8'),
(4552400,9,8,0,0,0,100,0,15000,15000,0,0,0,33,45581,0,0,0,0,0,18,50,0,0,0,0,0,0,'Siege Tank Commander - Siege Tank Rescue, step 9'),
(4552400,9,9,0,0,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Siege Tank Commander - Siege Tank Rescue, step 10'),
(4552400,9,10,0,0,0,100,0,500,500,0,0,0,45,2,2,0,0,0,0,19,45527,15,0,0,0,0,0,'Siege Tank Commander - Siege Tank Rescue, step 11'),
(4552400,9,11,0,0,0,100,0,20000,20000,0,0,0,82,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Siege Tank Commander - Siege Tank Rescue, step 12'),
(45527,0,0,0,38,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,21,50,0,0,0,0,0,0,'Siege Tank Controller Bunny - On data 1 set - warning ''Defend the Siege Tank!'''),
(45527,0,1,0,38,0,100,0,2,2,0,0,0,1,1,0,0,0,0,0,21,50,0,0,0,0,0,0,'Siege Tank Controller Bunny - On data 2 set - message ''Success!'''),
(46112,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bilgewater Salvage Expert - On summoned - start the repair (1/3)'),
(46112,0,1,2,61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bilgewater Salvage Expert - On summoned - start the repair (2/3)'),
(46112,0,2,0,61,0,100,0,0,0,0,0,0,80,4611200,0,2,0,0,0,1,0,0,0,0,0,0,0,'Bilgewater Salvage Expert - On summoned - start the repair (3/3)'),
(4611200,9,0,0,0,0,100,0,500,500,0,0,0,17,173,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bilgewater Salvage Expert - Mo'' Better Shredder, step 1'),
(4611200,9,1,0,0,0,100,0,4500,4500,0,0,0,12,45174,4,20000,1,0,0,21,40,0,0,12,8,1.5,0,'Bilgewater Salvage Expert - Mo'' Better Shredder, step 2'),
(4611200,9,2,0,0,0,100,0,18000,18000,0,0,0,12,45174,4,20000,1,0,0,21,40,0,0,-11,10,1.5,0,'Bilgewater Salvage Expert - Mo'' Better Shredder, step 3'),
(4611200,9,3,0,0,0,100,0,18000,18000,0,0,0,12,45174,4,20000,1,0,0,21,40,0,0,9,-12,1.5,0,'Bilgewater Salvage Expert - Mo'' Better Shredder, step 4'),
(4611200,9,4,0,0,0,100,0,17000,17000,0,0,0,33,46109,0,0,0,0,0,18,50,0,0,0,0,0,0,'Bilgewater Salvage Expert - Mo'' Better Shredder, step 5'),
(4611200,9,5,0,0,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bilgewater Salvage Expert - Mo'' Better Shredder, step 6'),
(4611200,9,6,0,0,0,100,0,1000,1000,0,0,0,41,4000,120,0,0,0,0,19,46100,15,0,0,0,0,0,'Bilgewater Salvage Expert - Mo'' Better Shredder, step 7'),
(4611200,9,7,0,0,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bilgewater Salvage Expert - Mo'' Better Shredder, step 8'),
(45904,0,0,1,62,0,100,0,12059,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Angus Stillmountain - On gossip option - quest credit 45902 and the squad arrives (1/4)'),
(45904,0,1,2,61,0,100,0,0,0,0,0,0,33,45902,0,0,0,0,0,7,0,0,0,0,0,0,0,'Angus Stillmountain - On gossip option - quest credit 45902 and the squad arrives (2/4)'),
(45904,0,2,3,61,0,100,0,0,0,0,0,0,12,45881,3,600000,0,0,0,7,0,0,0,6,5,3,0,'Angus Stillmountain - On gossip option - quest credit 45902 and the squad arrives (3/4)'),
(45904,0,3,0,61,0,100,0,0,0,0,0,0,12,45881,3,600000,0,0,0,7,0,0,0,-6,5,3,0,'Angus Stillmountain - On gossip option - quest credit 45902 and the squad arrives (4/4)'),
(45881,0,0,1,54,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Angus Stillmountain squad - On summoned - fly behind the player (1/5)'),
(45881,0,1,2,61,0,100,0,0,0,0,0,0,119,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Angus Stillmountain squad - On summoned - fly behind the player (2/5)'),
(45881,0,2,3,61,0,100,0,0,0,0,0,0,136,1,30,0,0,0,0,1,0,0,0,0,0,0,0,'Angus Stillmountain squad - On summoned - fly behind the player (3/5)'),
(45881,0,3,4,61,0,100,0,0,0,0,0,0,136,6,30,0,0,0,0,1,0,0,0,0,0,0,0,'Angus Stillmountain squad - On summoned - fly behind the player (4/5)'),
(45881,0,4,0,61,0,100,0,0,0,0,0,0,29,7,2,0,0,0,0,21,30,0,0,0,0,0,0,'Angus Stillmountain squad - On summoned - fly behind the player (5/5)'),
(45881,0,5,0,38,0,100,0,1,1,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Angus Stillmountain squad - On drop point reached - leave'),
(45947,0,0,1,62,0,100,0,12067,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Jon-Jon Jellyneck - On gossip option - quest credit 45902 and the squad arrives (1/4)'),
(45947,0,1,2,61,0,100,0,0,0,0,0,0,33,45902,0,0,0,0,0,7,0,0,0,0,0,0,0,'Jon-Jon Jellyneck - On gossip option - quest credit 45902 and the squad arrives (2/4)'),
(45947,0,2,3,61,0,100,0,0,0,0,0,0,12,45942,3,600000,0,0,0,7,0,0,0,6,5,3,0,'Jon-Jon Jellyneck - On gossip option - quest credit 45902 and the squad arrives (3/4)'),
(45947,0,3,0,61,0,100,0,0,0,0,0,0,12,45942,3,600000,0,0,0,7,0,0,0,-6,5,3,0,'Jon-Jon Jellyneck - On gossip option - quest credit 45902 and the squad arrives (4/4)'),
(45942,0,0,1,54,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Jon-Jon Jellyneck squad - On summoned - fly behind the player (1/5)'),
(45942,0,1,2,61,0,100,0,0,0,0,0,0,119,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Jon-Jon Jellyneck squad - On summoned - fly behind the player (2/5)'),
(45942,0,2,3,61,0,100,0,0,0,0,0,0,136,1,30,0,0,0,0,1,0,0,0,0,0,0,0,'Jon-Jon Jellyneck squad - On summoned - fly behind the player (3/5)'),
(45942,0,3,4,61,0,100,0,0,0,0,0,0,136,6,30,0,0,0,0,1,0,0,0,0,0,0,0,'Jon-Jon Jellyneck squad - On summoned - fly behind the player (4/5)'),
(45942,0,4,0,61,0,100,0,0,0,0,0,0,29,7,2,0,0,0,0,21,30,0,0,0,0,0,0,'Jon-Jon Jellyneck squad - On summoned - fly behind the player (5/5)'),
(45942,0,5,0,38,0,100,0,1,1,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Jon-Jon Jellyneck squad - On drop point reached - leave'),
(45877,0,0,1,10,0,100,0,1,45,3000,3000,1,33,45877,0,0,0,0,0,7,0,0,0,0,0,0,0,'Drop point - On player with the Wildhammer squad - quest credit 45877 (1/3)'),
(45877,0,1,2,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,19,45773,120,0,0,0,0,0,'Drop point - On player with the Wildhammer squad - quest credit 45877 (2/3)'),
(45877,0,2,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,45881,120,0,0,0,0,0,'Drop point - On player with the Wildhammer squad - quest credit 45877 (3/3)'),
(45877,0,3,4,10,0,100,0,1,45,3000,3000,1,33,45877,0,0,0,0,0,7,0,0,0,0,0,0,0,'Drop point - On player with the Crushblow squad - quest credit 45877 (1/2)'),
(45877,0,4,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,45942,120,0,0,0,0,0,'Drop point - On player with the Crushblow squad - quest credit 45877 (2/2)'),
(205590,1,0,0,64,0,100,0,1,0,0,0,0,45,1,1,0,0,0,0,19,45644,150,0,0,0,0,0,'Hidden Explosives - On use - Skullcrusher the Mountain is lured away'),
(45644,0,0,1,38,0,100,0,1,1,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skullcrusher the Mountain - On explosives detonated - leave the gate (1/2)'),
(45644,0,1,0,61,0,100,0,0,0,0,0,0,67,1,180000,180000,0,0,100,1,0,0,0,0,0,0,0,'Skullcrusher the Mountain - On explosives detonated - leave the gate (2/2)'),
(45644,0,2,0,59,0,100,0,1,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skullcrusher the Mountain - On timed event 1 - return'),
(45865,0,0,0,8,0,100,0,85478,0,1000,1000,0,33,45865,0,0,0,0,0,7,0,0,0,0,0,0,0,'Artillery target 45865 - On spell 85478 hit - quest credit'),
(45865,0,1,0,8,0,100,0,85481,0,1000,1000,0,33,45865,0,0,0,0,0,7,0,0,0,0,0,0,0,'Artillery target 45865 - On spell 85481 hit - quest credit'),
(45864,0,0,0,8,0,100,0,85478,0,1000,1000,0,33,45864,0,0,0,0,0,7,0,0,0,0,0,0,0,'Artillery target 45864 - On spell 85478 hit - quest credit'),
(45864,0,1,0,8,0,100,0,85481,0,1000,1000,0,33,45864,0,0,0,0,0,7,0,0,0,0,0,0,0,'Artillery target 45864 - On spell 85481 hit - quest credit'),
(45863,0,0,0,8,0,100,0,85478,0,1000,1000,0,33,45863,0,0,0,0,0,7,0,0,0,0,0,0,0,'Artillery target 45863 - On spell 85478 hit - quest credit'),
(45863,0,1,0,8,0,100,0,85481,0,1000,1000,0,33,45863,0,0,0,0,0,7,0,0,0,0,0,0,0,'Artillery target 45863 - On spell 85481 hit - quest credit'),
(45862,0,0,0,8,0,100,0,85478,0,1000,1000,0,33,45862,0,0,0,0,0,7,0,0,0,0,0,0,0,'Artillery target 45862 - On spell 85478 hit - quest credit'),
(45862,0,1,0,8,0,100,0,85481,0,1000,1000,0,33,45862,0,0,0,0,0,7,0,0,0,0,0,0,0,'Artillery target 45862 - On spell 85481 hit - quest credit'),
(46076,0,0,1,62,0,100,0,12083,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'SI:7 Squad Commander - On gossip option - quest credit and the squad moves out (1/7)'),
(46076,0,1,2,61,0,100,0,0,0,0,0,0,33,46076,0,0,0,0,0,7,0,0,0,0,0,0,0,'SI:7 Squad Commander - On gossip option - quest credit and the squad moves out (2/7)'),
(46076,0,2,3,61,0,100,0,0,0,0,0,0,12,46114,3,120000,0,0,0,1,0,0,0,1,-1,0.5,0,'SI:7 Squad Commander - On gossip option - quest credit and the squad moves out (3/7)'),
(46076,0,3,4,61,0,100,0,0,0,0,0,0,12,46113,3,120000,0,0,0,1,0,0,0,-2,1,0.5,0,'SI:7 Squad Commander - On gossip option - quest credit and the squad moves out (4/7)'),
(46076,0,4,5,61,0,100,0,0,0,0,0,0,12,46113,3,120000,0,0,0,1,0,0,0,2,2,0.5,0,'SI:7 Squad Commander - On gossip option - quest credit and the squad moves out (5/7)'),
(46076,0,5,6,61,0,100,0,0,0,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - On gossip option - quest credit and the squad moves out (6/7)'),
(46076,0,6,0,61,0,100,0,0,0,0,0,0,67,1,75000,75000,0,0,100,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - On gossip option - quest credit and the squad moves out (7/7)'),
(46076,0,7,0,59,0,100,0,1,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - On timed event 1 - visible again'),
(46114,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - On summoned - go up the ramp (1/3)'),
(46114,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,21,30,0,0,0,0,0,0,'SI:7 Squad Commander - On summoned - go up the ramp (2/3)'),
(46114,0,2,0,61,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-4398,-4471,217.7,0,'SI:7 Squad Commander - On summoned - go up the ramp (3/3)'),
(46114,0,4,0,34,0,100,0,8,1,0,0,0,69,2,0,0,0,0,0,8,0,0,0,-4420,-4440,284.8,0,'SI:7 Squad Commander - On point 1 reached - go on'),
(46114,0,5,0,34,0,100,0,8,2,0,0,0,80,4611400,0,2,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - On point 2 reached - Cho''gall appears'),
(4611400,9,0,0,0,0,100,0,500,500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - Up to the Citadel, step 1'),
(4611400,9,1,0,0,0,100,0,3000,3000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - Up to the Citadel, step 2'),
(4611400,9,2,0,0,0,100,0,500,500,0,0,0,12,46137,3,20000,0,0,0,8,0,0,0,-4405,-4412,289.1,4.2,'SI:7 Squad Commander - Up to the Citadel, step 3'),
(4611400,9,3,0,0,0,100,0,8000,8000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - Up to the Citadel, step 4'),
(4611400,9,4,0,0,0,100,0,3000,3000,0,0,0,45,1,1,0,0,0,0,11,46113,60,0,0,0,0,0,'SI:7 Squad Commander - Up to the Citadel, step 5'),
(4611400,9,5,0,0,0,100,0,1500,1500,0,0,0,33,46121,0,0,0,0,0,18,80,0,0,0,0,0,0,'SI:7 Squad Commander - Up to the Citadel, step 6'),
(4611400,9,6,0,0,0,100,0,500,500,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - Up to the Citadel, step 7'),
(4611400,9,7,0,0,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Squad Commander - Up to the Citadel, step 8'),
(46113,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Squad member - On summoned - follow the commander (1/2)'),
(46113,0,1,0,61,0,100,0,0,0,0,0,0,29,3,2,0,0,0,0,19,46114,20,0,0,0,0,0,'Squad member - On summoned - follow the commander (2/2)'),
(46113,0,2,3,38,0,100,0,1,1,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Squad member - On killed by Cho''gall - die (1/2)'),
(46113,0,3,0,61,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Squad member - On killed by Cho''gall - die (2/2)'),
(46137,0,0,1,54,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cho''gall - On summoned - appear (1/3)'),
(46137,0,1,2,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cho''gall - On summoned - appear (2/3)'),
(46137,0,2,0,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cho''gall - On summoned - appear (3/3)'),
(46137,0,3,0,60,0,100,0,11000,11000,60000,60000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cho''gall - After 11 s - say line 1'),
(46137,0,4,0,60,0,100,0,15000,15000,60000,60000,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cho''gall - After 15 s - say line 2'),
(46117,0,0,1,62,0,100,0,12090,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Squad Commander - On gossip option - quest credit and the squad moves out (1/7)'),
(46117,0,1,2,61,0,100,0,0,0,0,0,0,33,46117,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Squad Commander - On gossip option - quest credit and the squad moves out (2/7)'),
(46117,0,2,3,61,0,100,0,0,0,0,0,0,12,46119,3,120000,0,0,0,1,0,0,0,1,-1,0.5,0,'Kor''kron Squad Commander - On gossip option - quest credit and the squad moves out (3/7)'),
(46117,0,3,4,61,0,100,0,0,0,0,0,0,12,46118,3,120000,0,0,0,1,0,0,0,-2,1,0.5,0,'Kor''kron Squad Commander - On gossip option - quest credit and the squad moves out (4/7)'),
(46117,0,4,5,61,0,100,0,0,0,0,0,0,12,46118,3,120000,0,0,0,1,0,0,0,2,2,0.5,0,'Kor''kron Squad Commander - On gossip option - quest credit and the squad moves out (5/7)'),
(46117,0,5,6,61,0,100,0,0,0,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Commander - On gossip option - quest credit and the squad moves out (6/7)'),
(46117,0,6,0,61,0,100,0,0,0,0,0,0,67,1,75000,75000,0,0,100,1,0,0,0,0,0,0,0,'Kor''kron Squad Commander - On gossip option - quest credit and the squad moves out (7/7)'),
(46117,0,7,0,59,0,100,0,1,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Commander - On timed event 1 - visible again'),
(46119,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Commander - On summoned - go up the ramp (1/2)'),
(46119,0,1,0,61,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-4398,-4471,217.7,0,'Kor''kron Squad Commander - On summoned - go up the ramp (2/2)'),
(46119,0,4,0,34,0,100,0,8,1,0,0,0,69,2,0,0,0,0,0,8,0,0,0,-4420,-4440,284.8,0,'Kor''kron Squad Commander - On point 1 reached - go on'),
(46119,0,5,0,34,0,100,0,8,2,0,0,0,80,4611900,0,2,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Commander - On point 2 reached - Cho''gall appears'),
(4611900,9,0,0,0,0,100,0,3500,3500,0,0,0,5,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Commander - Up to the Citadel, step 1'),
(4611900,9,1,0,0,0,100,0,500,500,0,0,0,12,46163,3,20000,0,0,0,8,0,0,0,-4405,-4412,289.1,4.2,'Kor''kron Squad Commander - Up to the Citadel, step 2'),
(4611900,9,2,0,0,0,100,0,8000,8000,0,0,0,5,15,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Commander - Up to the Citadel, step 3'),
(4611900,9,3,0,0,0,100,0,3000,3000,0,0,0,45,1,1,0,0,0,0,11,46118,60,0,0,0,0,0,'Kor''kron Squad Commander - Up to the Citadel, step 4'),
(4611900,9,4,0,0,0,100,0,1500,1500,0,0,0,33,46121,0,0,0,0,0,18,80,0,0,0,0,0,0,'Kor''kron Squad Commander - Up to the Citadel, step 5'),
(4611900,9,5,0,0,0,100,0,500,500,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Commander - Up to the Citadel, step 6'),
(4611900,9,6,0,0,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Commander - Up to the Citadel, step 7'),
(46118,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Squad member - On summoned - follow the commander (1/2)'),
(46118,0,1,0,61,0,100,0,0,0,0,0,0,29,3,2,0,0,0,0,19,46119,20,0,0,0,0,0,'Squad member - On summoned - follow the commander (2/2)'),
(46118,0,2,3,38,0,100,0,1,1,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Squad member - On killed by Cho''gall - die (1/2)'),
(46118,0,3,0,61,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Squad member - On killed by Cho''gall - die (2/2)'),
(46163,0,0,1,54,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cho''gall - On summoned - appear (1/2)'),
(46163,0,1,0,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cho''gall - On summoned - appear (2/2)'),
(45748,0,0,0,6,0,100,0,0,0,0,0,0,33,45746,0,0,0,0,0,27,0,0,0,0,0,0,0,'Twilight Wyrmkiller - On death - quest credit 45746 (a mender is safe)'),
(46456,0,0,0,10,0,100,0,1,30,20000,20000,1,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lirastrasza - On player within 30 yd - say line 0'),
(46456,0,1,2,38,0,100,0,1,1,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lirastrasza - On chains broken - hidden while the freed dragon is there (1/2)'),
(46456,0,2,0,61,0,100,0,0,0,0,0,0,67,1,30000,30000,0,0,100,1,0,0,0,0,0,0,0,'Lirastrasza - On chains broken - hidden while the freed dragon is there (2/2)'),
(46456,0,3,0,59,0,100,0,1,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lirastrasza - On timed event 1 - visible again'),
(46452,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lirastrasza - On freed - thank the player (1/6)'),
(46452,0,1,2,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,46456,40,0,0,0,0,0,'Lirastrasza - On freed - thank the player (2/6)'),
(46452,0,2,3,61,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lirastrasza - On freed - thank the player (3/6)'),
(46452,0,3,4,61,0,100,0,0,0,0,0,0,119,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lirastrasza - On freed - thank the player (4/6)'),
(46452,0,4,5,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,21,40,0,0,0,0,0,0,'Lirastrasza - On freed - thank the player (5/6)'),
(46452,0,5,0,61,0,100,0,0,0,0,0,0,67,1,6000,6000,0,0,100,1,0,0,0,0,0,0,0,'Lirastrasza - On freed - thank the player (6/6)'),
(46452,0,6,7,59,0,100,0,1,0,0,0,0,69,1,0,1,0,0,0,8,0,0,0,-4560,-4240,420,0,'Lirastrasza - On timed event 1 - fly away (1/2)'),
(46452,0,7,0,61,0,100,0,0,0,0,0,0,41,9000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lirastrasza - On timed event 1 - fly away (2/2)'),
(46416,0,0,1,2,0,100,1,0,60,0,0,0,33,46416,0,0,0,0,0,27,0,0,0,0,0,0,0,'Twilight Skyterror (brought down) - At 60% health - coup de grace, quest credit (1/2)'),
(46416,0,1,0,61,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Skyterror (brought down) - At 60% health - coup de grace, quest credit (2/2)'),
(46243,0,0,1,62,0,100,0,12133,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Initiate Goldmine - On gossip option - quest credit 46472 and start of the ride (1/3)'),
(46243,0,1,2,61,0,100,0,0,0,0,0,0,33,46472,0,0,0,0,0,7,0,0,0,0,0,0,0,'Initiate Goldmine - On gossip option - quest credit 46472 and start of the ride (2/3)'),
(46243,0,2,0,61,0,100,0,0,0,0,0,0,80,4624300,0,2,0,0,0,1,0,0,0,0,0,0,0,'Initiate Goldmine - On gossip option - quest credit 46472 and start of the ride (3/3)'),
(4624300,9,0,0,0,0,100,0,500,500,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Initiate Goldmine - Mr. Goldmine''s Wild Ride, step 1'),
(4624300,9,1,0,0,0,100,0,0,0,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Initiate Goldmine - Mr. Goldmine''s Wild Ride, step 2'),
(4624300,9,2,0,0,0,100,0,0,0,0,0,0,12,46472,3,11000,0,0,0,1,0,0,0,0,0,0,0,'Initiate Goldmine - Mr. Goldmine''s Wild Ride, step 3'),
(4624300,9,3,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,19,46472,10,0,0,0,0,0,'Initiate Goldmine - Mr. Goldmine''s Wild Ride, step 4'),
(4624300,9,4,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,19,46472,10,0,0,0,0,0,'Initiate Goldmine - Mr. Goldmine''s Wild Ride, step 5'),
(4624300,9,5,0,0,0,100,0,4000,4000,0,0,0,33,46459,0,0,0,0,0,7,0,0,0,0,0,0,0,'Initiate Goldmine - Mr. Goldmine''s Wild Ride, step 6'),
(4624300,9,6,0,0,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,-5440,-4433,304.6,3.9,'Initiate Goldmine - Mr. Goldmine''s Wild Ride, step 7'),
(4624300,9,7,0,0,0,100,0,3000,3000,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Initiate Goldmine - Mr. Goldmine''s Wild Ride, step 8'),
(4624300,9,8,0,0,0,100,0,500,500,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Initiate Goldmine - Mr. Goldmine''s Wild Ride, step 9'),
(46671,0,0,0,19,0,100,0,27744,0,0,0,0,33,46671,0,0,0,0,0,7,0,0,0,0,0,0,0,'Twilight Rune of Earth - On quest ''Rune Ruination'' accepted - quest credit (rune destroyed)'),
(46671,0,1,0,64,0,100,0,0,0,0,0,0,33,46671,0,0,0,0,0,7,0,0,0,0,0,0,0,'Twilight Rune of Earth - On talk while the quest is in progress - quest credit'),
(206195,1,0,0,64,0,100,0,1,0,0,0,0,56,62330,1,0,0,0,0,7,0,0,0,0,0,0,0,'Thundermar Ale Keg - On use - item 62330'),
(206195,1,1,0,64,0,100,0,1,0,0,0,0,33,46551,0,0,0,0,0,7,0,0,0,0,0,0,0,'Thundermar Ale Keg - On use - quest credit 46551'),
(206195,1,2,0,64,0,100,0,1,0,0,0,0,41,500,90,0,0,0,0,1,0,0,0,0,0,0,0,'Thundermar Ale Keg - On use - gone for a while'),
(47186,0,0,1,8,0,100,0,87937,0,5000,5000,0,41,1,0,0,0,0,0,29,0,0,0,0,0,0,0,'Thundermar War Gryphon - On hooked - the rider falls and fights (1/4)'),
(47186,0,1,2,61,0,100,0,0,0,0,0,0,12,46321,4,60000,1,0,0,7,0,0,0,4,3,1,0,'Thundermar War Gryphon - On hooked - the rider falls and fights (2/4)'),
(47186,0,2,3,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,46321,60,0,0,0,0,0,'Thundermar War Gryphon - On hooked - the rider falls and fights (3/4)'),
(47186,0,3,0,61,0,100,0,0,0,0,0,0,41,1500,60,0,0,0,0,1,0,0,0,0,0,0,0,'Thundermar War Gryphon - On hooked - the rider falls and fights (4/4)'),
(46321,0,0,0,4,0,100,0,0,0,0,0,0,19,33554432,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thundermar Gryphon Rider - On aggro - can be attacked'),
(46321,0,1,0,38,0,100,0,1,1,0,0,0,19,33554432,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thundermar Gryphon Rider - On fallen from the gryphon - can be attacked'),
(48010,0,0,0,19,0,100,0,28244,0,0,0,0,134,89486,2,0,0,0,0,7,0,0,0,0,0,0,0,'Low Shaman Blundy - On quest ''Eye Spy'' accepted - the player can see the Eye'),
(48175,0,0,0,19,0,100,0,28244,0,0,0,0,134,89486,2,0,0,0,0,7,0,0,0,0,0,0,0,'Low Shaman Blundy - On quest ''Eye Spy'' accepted - the player can see the Eye'),
(48116,0,0,1,64,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eye of Twilight - On use - quest credit 47252 and the voice of Cho''gall (1/3)'),
(48116,0,1,2,61,0,100,0,0,0,0,0,0,33,47252,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eye of Twilight - On use - quest credit 47252 and the voice of Cho''gall (2/3)'),
(48116,0,2,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,47380,15,0,0,0,0,0,'Eye of Twilight - On use - quest credit 47252 and the voice of Cho''gall (3/3)'),
(47274,0,0,1,64,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eye of Twilight - On use - quest credit 47252 and the voice of Cho''gall (1/3)'),
(47274,0,1,2,61,0,100,0,0,0,0,0,0,33,47252,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eye of Twilight - On use - quest credit 47252 and the voice of Cho''gall (2/3)'),
(47274,0,2,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,47380,15,0,0,0,0,0,'Eye of Twilight - On use - quest credit 47252 and the voice of Cho''gall (3/3)'),
(47380,0,0,0,38,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,21,15,0,0,0,0,0,0,'Voice of Cho''gall - On data set - whisper line 0'),
(47427,0,0,0,54,0,100,0,0,0,0,0,0,67,1,4000,4000,0,0,100,1,0,0,0,0,0,0,0,'Grisly Gryphon Guts - On placed - wait for a drake'),
(47427,0,1,0,59,0,100,0,1,0,0,0,0,12,47422,4,60000,1,0,0,23,0,0,0,16,10,2,0,'Grisly Gryphon Guts - On timed event 1 - a black drake comes'),
(47422,0,0,1,2,0,100,1,0,25,0,0,0,33,47416,0,0,0,0,0,27,0,0,0,0,0,0,0,'Baited Black Drake - At 25% health - it gives in, quest credit 47416 (1/5)'),
(47422,0,1,2,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baited Black Drake - At 25% health - it gives in, quest credit 47416 (2/5)'),
(47422,0,2,3,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baited Black Drake - At 25% health - it gives in, quest credit 47416 (3/5)'),
(47422,0,3,4,61,0,100,0,0,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baited Black Drake - At 25% health - it gives in, quest credit 47416 (4/5)'),
(47422,0,4,0,61,0,100,0,0,0,0,0,0,41,10000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baited Black Drake - At 25% health - it gives in, quest credit 47416 (5/5)'),
(47566,0,0,0,10,0,100,0,1,30,2000,2000,1,33,47566,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grim Batol entrance - On player within 30 yd - quest credit 47566'),
(47826,0,0,1,62,0,100,0,12343,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Uchek - On gossip option - put the player into the spirit realm (1/2)'),
(47826,0,1,0,61,0,100,0,0,0,0,0,0,11,88981,2,0,0,0,0,7,0,0,0,0,0,0,0,'Uchek - On gossip option - put the player into the spirit realm (2/2)'),
(6654,2,0,0,46,0,100,0,0,0,0,0,0,33,47838,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shrine 1 in The Gullet - On area trigger - quest credit 47838'),
(6655,2,0,0,46,0,100,0,0,0,0,0,0,33,47839,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shrine 2 in The Gullet - On area trigger - quest credit 47839'),
(6656,2,0,0,46,0,100,0,0,0,0,0,0,33,47840,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shrine 3 in The Gullet - On area trigger - quest credit 47840'),
(6654,2,1,0,46,0,100,0,0,0,0,0,0,28,88981,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shrine in The Gullet - On area trigger - all shrines cleansed, leave the spirit realm'),
(6655,2,1,0,46,0,100,0,0,0,0,0,0,28,88981,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shrine in The Gullet - On area trigger - all shrines cleansed, leave the spirit realm'),
(6656,2,1,0,46,0,100,0,0,0,0,0,0,28,88981,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shrine in The Gullet - On area trigger - all shrines cleansed, leave the spirit realm'),
(-378641,0,0,1,19,0,100,0,28247,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baleflame - On quest ''Last of Her Kind'' accepted - Obsidia attacks (1/5)'),
(-378641,0,1,2,61,0,100,0,0,0,0,0,0,19,512,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baleflame - On quest ''Last of Her Kind'' accepted - Obsidia attacks (2/5)'),
(-378641,0,2,3,61,0,100,0,0,0,0,0,0,2,2330,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baleflame - On quest ''Last of Her Kind'' accepted - Obsidia attacks (3/5)'),
(-378641,0,3,4,61,0,100,0,0,0,0,0,0,12,47929,4,60000,0,0,0,8,0,0,0,-5343,-4767,37.5,4.5,'Baleflame - On quest ''Last of Her Kind'' accepted - Obsidia attacks (4/5)'),
(-378641,0,4,0,61,0,100,0,0,0,0,0,0,67,1,150000,150000,0,0,100,1,0,0,0,0,0,0,0,'Baleflame - On quest ''Last of Her Kind'' accepted - Obsidia attacks (5/5)'),
(-378641,0,5,6,64,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baleflame - On talk while the quest is in progress - Obsidia attacks again (1/5)'),
(-378641,0,6,7,61,0,100,0,0,0,0,0,0,19,512,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baleflame - On talk while the quest is in progress - Obsidia attacks again (2/5)'),
(-378641,0,7,8,61,0,100,0,0,0,0,0,0,2,2330,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baleflame - On talk while the quest is in progress - Obsidia attacks again (3/5)'),
(-378641,0,8,9,61,0,100,0,0,0,0,0,0,12,47929,4,60000,0,0,0,8,0,0,0,-5343,-4767,37.5,4.5,'Baleflame - On talk while the quest is in progress - Obsidia attacks again (4/5)'),
(-378641,0,9,0,61,0,100,0,0,0,0,0,0,67,1,150000,150000,0,0,100,1,0,0,0,0,0,0,0,'Baleflame - On talk while the quest is in progress - Obsidia attacks again (5/5)'),
(-378641,0,10,11,59,0,100,0,1,0,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baleflame - On timed event 1 - can be talked to again (1/3)'),
(-378641,0,11,12,61,0,100,0,0,0,0,0,0,18,512,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baleflame - On timed event 1 - can be talked to again (2/3)'),
(-378641,0,12,0,61,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baleflame - On timed event 1 - can be talked to again (3/3)'),
(-378641,0,13,0,38,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Baleflame - On Obsidia dead - say line 0'),
(47929,0,0,1,54,0,100,0,0,0,0,0,0,19,33554688,0,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidia - On summoned - attack Baleflame (1/3)'),
(47929,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidia - On summoned - attack Baleflame (2/3)'),
(47929,0,2,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,47905,80,0,0,0,0,0,'Obsidia - On summoned - attack Baleflame (3/3)'),
(47929,0,3,0,2,0,100,1,0,60,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidia - At 60% health - say line 1'),
(47929,0,4,5,6,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidia - On death - quest 28247 done (1/3)'),
(47929,0,5,6,61,0,100,0,0,0,0,0,0,26,28247,0,0,0,0,0,27,0,0,0,0,0,0,0,'Obsidia - On death - quest 28247 done (2/3)'),
(47929,0,6,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,47905,80,0,0,0,0,0,'Obsidia - On death - quest 28247 done (3/3)'),
(47929,0,7,0,7,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidia - On evade - leave'),
(48499,0,0,0,10,0,100,0,1,20,90000,90000,1,80,4849900,0,2,0,0,0,1,0,0,0,0,0,0,0,'Fanny Thundermar - On player within 20 yd - she is found'),
(48499,0,1,0,64,0,100,0,0,0,0,0,0,80,4849900,0,2,0,0,0,1,0,0,0,0,0,0,0,'Fanny Thundermar - On talk while the quest is in progress - she is found'),
(4849900,9,0,0,0,0,100,0,500,500,0,0,0,12,48500,3,30000,0,0,0,1,0,0,0,-5,2.5,1,0,'Fanny Thundermar - Find Fanny, step 1'),
(4849900,9,1,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fanny Thundermar - Find Fanny, step 2'),
(4849900,9,2,0,0,0,100,0,4000,4000,0,0,0,1,0,0,0,0,0,0,19,48500,20,0,0,0,0,0,'Fanny Thundermar - Find Fanny, step 3'),
(4849900,9,3,0,0,0,100,0,3500,3500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fanny Thundermar - Find Fanny, step 4'),
(4849900,9,4,0,0,0,100,0,3500,3500,0,0,0,1,1,0,0,0,0,0,19,48500,20,0,0,0,0,0,'Fanny Thundermar - Find Fanny, step 5'),
(4849900,9,5,0,0,0,100,0,3500,3500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fanny Thundermar - Find Fanny, step 6'),
(4849900,9,6,0,0,0,100,0,4000,4000,0,0,0,1,2,0,0,0,0,0,19,48500,20,0,0,0,0,0,'Fanny Thundermar - Find Fanny, step 7'),
(4849900,9,7,0,0,0,100,0,500,500,0,0,0,33,48489,0,0,0,0,0,18,40,0,0,0,0,0,0,'Fanny Thundermar - Find Fanny, step 8'),
(48758,0,0,1,62,0,100,0,12459,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Hammelhand - On gossip option - the couriers set out (1/4)'),
(48758,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Hammelhand - On gossip option - the couriers set out (2/4)'),
(48758,0,2,3,61,0,100,0,0,0,0,0,0,12,48759,3,900000,0,0,0,1,0,0,0,-3,2,0.5,0,'Hammelhand - On gossip option - the couriers set out (3/4)'),
(48758,0,3,0,61,0,100,0,0,0,0,0,0,12,48759,3,900000,0,0,0,1,0,0,0,-5,0,0.5,0,'Hammelhand - On gossip option - the couriers set out (4/4)'),
(48759,0,0,1,54,0,100,0,0,0,0,0,0,136,1,16,0,0,0,0,1,0,0,0,0,0,0,0,'Kirthaven Courier - On summoned - follow the player (1/2)'),
(48759,0,1,0,61,0,100,0,0,0,0,0,0,29,4,3,0,0,0,0,21,20,0,0,0,0,0,0,'Kirthaven Courier - On summoned - follow the player (2/2)'),
(48759,0,2,0,60,0,60,0,25000,45000,60000,80000,0,12,48799,4,20000,1,0,0,21,40,0,0,18,14,2,0,'Kirthaven Courier - On the road - Dragonmaw ambush'),
(48759,0,3,4,75,0,100,0,0,48367,30,5000,0,33,48762,0,0,0,0,0,18,50,0,0,0,0,0,0,'Kirthaven Courier - On Lachlan MacGraff reached - quest credit 48762 (1/2)'),
(48759,0,4,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kirthaven Courier - On Lachlan MacGraff reached - quest credit 48762 (2/2)'),
(49451,0,0,1,8,0,100,0,92245,0,5000,5000,0,33,49451,0,0,0,0,0,7,0,0,0,0,0,0,0,'Oil Leak Bunny - On spell 92245 hit - quest credit 49451, sealed (1/2)'),
(49451,0,1,0,61,0,100,0,0,0,0,0,0,41,500,60,0,0,0,0,1,0,0,0,0,0,0,0,'Oil Leak Bunny - On spell 92245 hit - quest credit 49451, sealed (2/2)'),
(49381,0,0,0,8,0,100,0,91976,0,5000,5000,0,33,49381,0,0,0,0,0,7,0,0,0,0,0,0,0,'Highbank bomb target - On spell 91976 hit - quest credit 49381'),
(49380,0,0,0,8,0,100,0,91976,0,5000,5000,0,33,49380,0,0,0,0,0,7,0,0,0,0,0,0,0,'Highbank bomb target - On spell 91976 hit - quest credit 49380'),
(49144,0,0,0,8,0,100,0,91976,0,5000,5000,0,33,49144,0,0,0,0,0,7,0,0,0,0,0,0,0,'Highbank bomb target - On spell 91976 hit - quest credit 49144'),
(49020,0,0,0,19,0,100,0,28598,0,0,0,0,80,4902000,0,2,0,0,0,1,0,0,0,0,0,0,0,'Fargo Flintlocke - On quest ''Aiming High'' accepted - wait for the zeppelin'),
(49020,0,1,0,64,0,100,0,0,0,0,0,0,80,4902000,0,2,0,0,0,1,0,0,0,0,0,0,0,'Fargo Flintlocke - On talk while the quest is in progress - wait for the zeppelin'),
(4902000,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fargo Flintlocke - Aiming High, step 1'),
(4902000,9,1,0,0,0,100,0,8000,8000,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fargo Flintlocke - Aiming High, step 2'),
(4902000,9,2,0,0,0,100,0,6000,6000,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fargo Flintlocke - Aiming High, step 3'),
(4902000,9,3,0,0,0,100,0,12000,12000,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fargo Flintlocke - Aiming High, step 4'),
(4902000,9,4,0,0,0,100,0,6000,6000,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fargo Flintlocke - Aiming High, step 5'),
(4902000,9,5,0,0,0,100,0,3000,3000,0,0,0,62,0,0,0,0,0,0,7,0,0,0,-4848.24,-6591.82,17.48,1.22,'Fargo Flintlocke - Aiming High, step 6'),
(4902000,9,6,0,0,0,100,0,500,500,0,0,0,33,49180,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fargo Flintlocke - Aiming High, step 7'),
(49212,0,0,0,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skyshredder Bomb Controller Bunny - On explosives set - warning'),
(49212,0,1,2,60,0,100,0,8000,8000,60000,60000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skyshredder Bomb Controller Bunny - After 8 s - explosion, quest credit 49212 (1/2)'),
(49212,0,2,0,61,0,100,0,0,0,0,0,0,33,49212,0,0,0,0,0,23,0,0,0,0,0,0,0,'Skyshredder Bomb Controller Bunny - After 8 s - explosion, quest credit 49212 (2/2)'),
(49910,0,0,1,64,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Vermillion Vanguard - On talk while the quest is in progress - ride to Grim Batol (1/2)'),
(49910,0,1,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,-4150,-3597,214.8,4.9,'Vermillion Vanguard - On talk while the quest is in progress - ride to Grim Batol (2/2)'),
(47539,0,1,2,10,0,100,0,1,20,61000,61000,1,118,0,0,0,0,0,0,15,206657,60,0,0,0,0,0,'Dragonmaw Gate Controller - On player within 20 yd - the closed gate opens (1/2)'),
(47539,0,2,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,100,1,0,0,0,0,0,0,0,'Dragonmaw Gate Controller - On player within 20 yd - the closed gate opens (2/2)'),
(47539,0,3,0,59,0,100,0,1,0,0,0,0,118,1,0,0,0,0,0,15,206657,60,0,0,0,0,0,'Dragonmaw Gate Controller - After 60 s - the gate closes');
