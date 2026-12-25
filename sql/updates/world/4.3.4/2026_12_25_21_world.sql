-- Vashj'ir, Kelp'thar Forest: phases, missing quest givers and objectives of both factions, and the quests of
-- Damplight Cavern, Silver Tide Hollow and the Ruins of Thelserai Temple.
-- Positions: (P) quest_poi or spell_target_position, (W) map pins of a public web database, (E) estimate.

DELETE FROM `phase_area` WHERE `AreaId`=4815;
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(4815,169,'Kelp''thar Forest - Default phase'),
(4815,179,'Kelp''thar Forest - Captain Taylor in the Briny Cutter'),
(4815,180,'Kelp''thar Forest - Captain Taylor outside the Briny Cutter'),
(4815,181,'Kelp''thar Forest - Defense of the Briny Cutter'),
(4815,182,'Kelp''thar Forest - Shallow''s End, Moanah and Rendel'),
(4815,183,'Kelp''thar Forest - Shallow''s End, Erunak'),
(4815,184,'Kelp''thar Forest - Nazgrim in the Immortal Coil'),
(4815,185,'Kelp''thar Forest - Nazgrim outside the Immortal Coil'),
(4815,186,'Kelp''thar Forest - Defense of the Immortal Coil'),
(4815,187,'Kelp''thar Forest - Captain Samir in Smuggler''s Scar'),
(4815,188,'Kelp''thar Forest - Budd at Budd''s Dig'),
(4815,189,'Kelp''thar Forest - Budd after the Pewter Prophet'),
(4815,190,'Kelp''thar Forest - Private Pollard found'),
(4815,191,'Kelp''thar Forest - Gurrok found'),
(4815,192,'Kelp''thar Forest - Private Pollard rescued'),
(4815,193,'Kelp''thar Forest - Deepmist Grotto camp'),
(4815,194,'Kelp''thar Forest - Gurrok rescued'),
(4815,195,'Kelp''thar Forest - Briny Cutter not lost yet'),
(4815,196,'Kelp''thar Forest - Immortal Coil not lost yet');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=4815;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,179,4815,0,0,47,0,25281,64,0,0,0,0,'','Kelp''thar Forest - phase 179: quest 25281 rewarded'),
(26,179,4815,0,0,47,0,25547,64,0,1,0,0,'','Kelp''thar Forest - phase 179: quest 25547 not rewarded'),
(26,180,4815,0,0,47,0,25547,74,0,0,0,0,'','Kelp''thar Forest - phase 180: quest 25547 complete/in progress/rewarded'),
(26,180,4815,0,0,47,0,25558,1,0,0,0,0,'','Kelp''thar Forest - phase 180: quest 25558 not taken'),
(26,181,4815,0,0,47,0,25558,8,0,0,0,0,'','Kelp''thar Forest - phase 181: quest 25558 in progress'),
(26,184,4815,0,0,47,0,25936,64,0,0,0,0,'','Kelp''thar Forest - phase 184: quest 25936 rewarded'),
(26,184,4815,0,0,47,0,25948,64,0,1,0,0,'','Kelp''thar Forest - phase 184: quest 25948 not rewarded'),
(26,185,4815,0,0,47,0,25948,74,0,0,0,0,'','Kelp''thar Forest - phase 185: quest 25948 complete/in progress/rewarded'),
(26,185,4815,0,0,47,0,25949,1,0,0,0,0,'','Kelp''thar Forest - phase 185: quest 25949 not taken'),
(26,186,4815,0,0,47,0,25949,8,0,0,0,0,'','Kelp''thar Forest - phase 186: quest 25949 in progress'),
(26,182,4815,0,0,47,0,25558,66,0,0,0,0,'','Kelp''thar Forest - phase 182: quest 25558 complete/rewarded'),
(26,182,4815,0,0,47,0,25371,64,0,1,0,0,'','Kelp''thar Forest - phase 182: quest 25371 not rewarded'),
(26,182,4815,0,1,47,0,25558,66,0,0,0,0,'','Kelp''thar Forest - phase 182: quest 25558 complete/rewarded'),
(26,182,4815,0,1,47,0,27685,64,0,1,0,0,'','Kelp''thar Forest - phase 182: quest 27685 not rewarded'),
(26,182,4815,0,2,47,0,25558,66,0,0,0,0,'','Kelp''thar Forest - phase 182: quest 25558 complete/rewarded'),
(26,182,4815,0,2,47,0,25812,64,0,1,0,0,'','Kelp''thar Forest - phase 182: quest 25812 not rewarded'),
(26,182,4815,0,2,47,0,26000,64,0,1,0,0,'','Kelp''thar Forest - phase 182: quest 26000 not rewarded'),
(26,182,4815,0,3,47,0,25949,66,0,0,0,0,'','Kelp''thar Forest - phase 182: quest 25949 complete/rewarded'),
(26,182,4815,0,3,47,0,25371,64,0,1,0,0,'','Kelp''thar Forest - phase 182: quest 25371 not rewarded'),
(26,182,4815,0,4,47,0,25949,66,0,0,0,0,'','Kelp''thar Forest - phase 182: quest 25949 complete/rewarded'),
(26,182,4815,0,4,47,0,27685,64,0,1,0,0,'','Kelp''thar Forest - phase 182: quest 27685 not rewarded'),
(26,182,4815,0,5,47,0,25949,66,0,0,0,0,'','Kelp''thar Forest - phase 182: quest 25949 complete/rewarded'),
(26,182,4815,0,5,47,0,25812,64,0,1,0,0,'','Kelp''thar Forest - phase 182: quest 25812 not rewarded'),
(26,182,4815,0,5,47,0,26000,64,0,1,0,0,'','Kelp''thar Forest - phase 182: quest 26000 not rewarded'),
(26,183,4815,0,0,47,0,25558,66,0,0,0,0,'','Kelp''thar Forest - phase 183: quest 25558 complete/rewarded'),
(26,183,4815,0,0,47,0,25812,64,0,1,0,0,'','Kelp''thar Forest - phase 183: quest 25812 not rewarded'),
(26,183,4815,0,0,47,0,26000,64,0,1,0,0,'','Kelp''thar Forest - phase 183: quest 26000 not rewarded'),
(26,183,4815,0,1,47,0,25949,66,0,0,0,0,'','Kelp''thar Forest - phase 183: quest 25949 complete/rewarded'),
(26,183,4815,0,1,47,0,25812,64,0,1,0,0,'','Kelp''thar Forest - phase 183: quest 25812 not rewarded'),
(26,183,4815,0,1,47,0,26000,64,0,1,0,0,'','Kelp''thar Forest - phase 183: quest 26000 not rewarded'),
(26,187,4815,0,0,47,0,25598,66,0,0,0,0,'','Kelp''thar Forest - phase 187: quest 25598 complete/rewarded'),
(26,188,4815,0,0,47,0,25670,66,0,1,0,0,'','Kelp''thar Forest - phase 188: quest 25670 not complete/rewarded'),
(26,189,4815,0,0,47,0,25743,66,0,0,0,0,'','Kelp''thar Forest - phase 189: quest 25743 complete/rewarded'),
(26,190,4815,0,0,47,0,25812,10,0,0,0,0,'','Kelp''thar Forest - phase 190: quest 25812 complete/in progress'),
(26,191,4815,0,0,47,0,26000,10,0,0,0,0,'','Kelp''thar Forest - phase 191: quest 26000 complete/in progress'),
(26,192,4815,0,0,47,0,25812,64,0,0,0,0,'','Kelp''thar Forest - phase 192: quest 25812 rewarded'),
(26,193,4815,0,0,47,0,25812,64,0,0,0,0,'','Kelp''thar Forest - phase 193: quest 25812 rewarded'),
(26,193,4815,0,1,47,0,26000,64,0,0,0,0,'','Kelp''thar Forest - phase 193: quest 26000 rewarded'),
(26,194,4815,0,0,47,0,26000,64,0,0,0,0,'','Kelp''thar Forest - phase 194: quest 26000 rewarded'),
(26,195,4815,0,0,47,0,25558,66,0,1,0,0,'','Kelp''thar Forest - phase 195: quest 25558 not complete/rewarded'),
(26,196,4815,0,0,47,0,25949,66,0,1,0,0,'','Kelp''thar Forest - phase 196: quest 25949 not complete/rewarded');

DELETE FROM `creature` WHERE `guid` BETWEEN 401000 AND 401299;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`) VALUES
(401000,39887,0,4815,5012,1,179,-4440.33,3817.35,-82.843,3.5,120), -- Captain Taylor (P)
(401001,40690,0,4815,5051,1,180,-4484,3822,-102.7,3.1,120), -- Captain Taylor (P)
(401002,40691,0,4815,5051,1,180,-4488,3818,-103.7,3.1,120), -- Stormwind Soldier (E)
(401003,40692,0,4815,5051,1,180,-4480,3826,-101.6,3.1,120), -- Stormwind Soldier (E)
(401004,40693,0,4815,5051,1,180,-4490,3826,-102.3,3.1,120), -- Stormwind Soldier (E)
(401005,40694,0,4815,5051,1,180,-4482,3815,-103.7,3.1,120), -- Stormwind Soldier (E)
(401006,40695,0,4815,5051,1,180,-4493,3821,-103.2,3.1,120), -- Stormwind Soldier (E)
(401007,40696,0,4815,5051,1,180,-4486,3828,-101.7,3.1,120), -- Stormwind Soldier (E)
(401008,40737,0,4815,5051,1,181,-4484,3822,-102.7,3.1,120), -- Captain Taylor, battle (P)
(401009,41711,0,4815,5056,1,184,-4616.2,3979,-70.5,0.4,120), -- Legionnaire Nazgrim (P)
(401010,41750,0,4815,5052,1,185,-4592,3965,-91.1,5.2,120), -- Legionnaire Nazgrim (P)
(401011,41752,0,4815,5052,1,185,-4588,3960,-91.4,5.2,120), -- Hellscream's Vanguard (E)
(401012,41753,0,4815,5052,1,185,-4596,3960,-92.3,5.2,120), -- Hellscream's Vanguard (E)
(401013,41754,0,4815,5052,1,185,-4586,3968,-90.6,5.2,120), -- Hellscream's Vanguard (E)
(401014,41755,0,4815,5052,1,185,-4600,3967,-91.4,5.2,120), -- Hellscream's Vanguard (E)
(401015,41756,0,4815,5052,1,185,-4590,3956,-91.9,5.2,120), -- Hellscream's Vanguard (E)
(401016,41769,0,4815,5052,1,186,-4592,3965,-91.1,5.2,120), -- Legionnaire Nazgrim, battle (P)
(401017,40105,0,4815,5030,1,183,-4895,3773,-147.8,5.9,120), -- Erunak Stonespeaker (P)
(401018,41248,0,4815,5030,1,182,-4894,3781,-147.8,5.6,120), -- Moanah Stormhoof (P)
(401019,41252,0,4815,5030,1,182,-4889,3766,-146.8,0.9,120), -- Rendel Firetongue (W)
(401020,39884,0,4815,5057,1,187,-4559,3464,-101.45,1.2,120), -- Captain Samir (P)
(401021,46338,0,4815,5070,1,188,-4746,3522,-110.7,3.2,120), -- Budd (P)
(401022,46463,0,4815,5054,1,189,-4928.49,3434.49,-116.484,2.25148,120), -- Budd, same place as 46458
(401023,41324,0,4815,5058,1,190,-5136.3,3278.12,-118.469,0.9,120), -- Private Pollard (P)
(401024,41863,0,4815,5058,1,191,-5136.3,3278.12,-118.469,0.9,120), -- Gurrok (P)
(401025,41340,0,4815,5058,1,192,-5136.3,3278.12,-118.469,0.9,120), -- Private Pollard (P)
(401026,41885,0,4815,5058,1,194,-5136.3,3278.12,-118.469,0.9,120), -- Gurrok (P)
(401027,41341,0,4815,5058,1,193,-5139,3282,-118.9,5.8,120), -- Erunak Stonespeaker (P)
(401028,41344,0,4815,5058,1,193,-5138,3272,-118.4,1.1,120), -- Rendel Firetongue (P)
(401029,41347,0,4815,5058,1,193,-5128,3280,-118.2,3.4,120), -- Moanah Stormhoof (P)
(401040,41672,0,4815,5052,1,169,-4547,4005,-89,1.4,120), -- Drowning Warrior (W)
(401041,41672,0,4815,5052,1,169,-4521,3993,-89.4,6,120), -- Drowning Warrior (W)
(401042,41672,0,4815,5052,1,169,-4513,3965,-83,2.6,120), -- Drowning Warrior (W)
(401043,41672,0,4815,5052,1,169,-4535,3965,-84,5.8,120), -- Drowning Warrior (W)
(401044,41672,0,4815,5052,1,169,-4603,3963,-92.2,1.4,120), -- Drowning Warrior (W)
(401045,41672,0,4815,5052,1,169,-4521,3960,-80.3,2.7,120), -- Drowning Warrior (W)
(401046,41672,0,4815,5052,1,169,-4547,3943,-89.2,1.4,120), -- Drowning Warrior (W)
(401047,41672,0,4815,5052,1,169,-4664,3943,-105,0.1,120), -- Drowning Warrior (W)
(401048,41672,0,4815,5052,1,169,-4569,3926,-96.2,2.9,120), -- Drowning Warrior (W)
(401049,41672,0,4815,5052,1,169,-4584,3915,-96,3.7,120), -- Drowning Warrior (W)
(401050,41672,0,4815,5052,1,169,-4535,3909,-93.6,0.2,120), -- Drowning Warrior (W)
(401051,41672,0,4815,5052,1,169,-4592,3909,-96.6,3.7,120), -- Drowning Warrior (W)
(401052,41672,0,4815,5052,1,169,-4677,3909,-107.8,0,120), -- Drowning Warrior (W)
(401053,41672,0,4815,5052,1,169,-4553,3904,-97.2,5.7,120), -- Drowning Warrior (W)
(401054,41672,0,4815,5052,1,169,-4685,3904,-111,0.1,120), -- Drowning Warrior (W)
(401055,41672,0,4815,5051,1,169,-4610,3898,-100,2.4,120), -- Drowning Warrior (W)
(401056,41672,0,4815,5051,1,169,-4590,3881,-102.2,2.3,120), -- Drowning Warrior (W)
(401057,41672,0,4815,5051,1,169,-4640,3881,-107.2,4.5,120), -- Drowning Warrior (W)
(401058,41672,0,4815,5051,1,169,-4663,3870,-109.2,5.9,120), -- Drowning Warrior (W)
(401070,41955,0,4815,5059,1,169,-5502.65,3407.86,-96.7345,0,120), -- Imprisoned Warrior (P)
(401071,41955,0,4815,5059,1,169,-5512.18,3421.36,-104,0,120), -- Imprisoned Warrior (P)
(401072,41955,0,4815,5059,1,169,-5475.06,3473.7,-86.0951,0,120), -- Imprisoned Warrior (P)
(401073,41955,0,4815,5059,1,169,-5473.08,3517.41,-85.83,0,120), -- Imprisoned Warrior (P)
(401074,41955,0,4815,5059,1,169,-5398.77,3379.69,-105.56,0,120), -- Imprisoned Warrior (P)
(401075,41955,0,4815,5059,1,169,-5406.98,3335.8,-105.7,0,120), -- Imprisoned Warrior (P)
(401076,41955,0,4815,5059,1,169,-5454.51,3376.71,-70.6328,0,120), -- Imprisoned Warrior (P)
(401077,41955,0,4815,5059,1,169,-5450.37,3373.02,-62.028,0,120), -- Imprisoned Warrior (P)
(401078,41548,0,4815,5059,1,169,-5464.55,3494.63,-86.4883,0,120), -- Imprisoned Soldier (P)
(401079,41548,0,4815,5059,1,169,-5505.75,3499.61,-108,0,120), -- Imprisoned Soldier (P)
(401080,41548,0,4815,5059,1,169,-5398.77,3379.69,-105.56,0,120), -- Imprisoned Soldier (P)
(401090,40163,0,5144,5006,1,169,-5186,3979,-14.1,3.1,120); -- Intro Cave Defense Controller Bunny (P)
-- the survivors leave the ships together with their commander
UPDATE `creature` SET `PhaseId`=195 WHERE `guid` IN (349254,349256,349257,349258,349259,349260,349261,349262,349263) AND `PhaseId`=169;
UPDATE `creature` SET `PhaseId`=196 WHERE `guid` IN (349486,349487,349583,349584,349585,349586,349587,349588) AND `PhaseId`=169;

DELETE FROM `gameobject` WHERE `guid` BETWEEN 242200 AND 242299;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(242200,203128,0,4815,5057,1,169,-4580,3488,-103.1,0.8,0,0,0.389418,0.921061,60,100,1), -- Broken Bottle (W)
(242201,203170,0,4815,5054,1,169,-4935,3469,-119,1,0,0,0.479426,0.877583,60,100,1), -- Gnaws' Tooth (W)
(242202,203170,0,4815,5054,1,169,-4887,3461,-114.6,2.2,0,0,0.891207,0.453596,60,100,1), -- Gnaws' Tooth (W)
(242203,203170,0,4815,5054,1,169,-4892,3459,-114.1,0.5,0,0,0.247404,0.968912,60,100,1), -- Gnaws' Tooth (W)
(242204,203170,0,4815,5054,1,169,-4960,3460,-122.4,5,0,0,0.598472,-0.801144,60,100,1), -- Gnaws' Tooth (W)
(242205,203170,0,4815,5054,1,169,-4879,3453,-110.5,3.8,0,0,0.946300,-0.323290,60,100,1), -- Gnaws' Tooth (W)
(242206,203170,0,4815,5054,1,169,-4937,3441,-119.4,3.8,0,0,0.946300,-0.323290,60,100,1), -- Gnaws' Tooth (W)
(242207,203170,0,4815,5054,1,169,-4915,3436,-116.7,3.7,0,0,0.961275,-0.275590,60,100,1), -- Gnaws' Tooth (W)
(242208,203170,0,4815,5054,1,169,-4963,3433,-110.4,1.4,0,0,0.644218,0.764842,60,100,1), -- Gnaws' Tooth (W)
(242209,203170,0,4815,5054,1,169,-4924,3427,-116.9,0.1,0,0,0.049979,0.998750,60,100,1), -- Gnaws' Tooth (W)
(242210,203170,0,4815,5054,1,169,-4943,3425,-119.8,0.4,0,0,0.198669,0.980067,60,100,1), -- Gnaws' Tooth (W)
(242211,203170,0,4815,5054,1,169,-4898,3411,-111.8,0.1,0,0,0.049979,0.998750,60,100,1), -- Gnaws' Tooth (W)
(242212,203170,0,4815,5054,1,169,-4980,3408,-105.1,0,0,0,0.000000,1.000000,60,100,1), -- Gnaws' Tooth (W)
(242213,203170,0,4815,5054,1,169,-4947,3399,-115,2.8,0,0,0.985450,0.169967,60,100,1), -- Gnaws' Tooth (W)
(242214,203170,0,4815,5054,1,169,-4922,3385,-111.3,2.7,0,0,0.975723,0.219007,60,100,1), -- Gnaws' Tooth (W)
(242215,203170,0,4815,5054,1,169,-4926,3383,-110.9,1.3,0,0,0.605186,0.796084,60,100,1), -- Gnaws' Tooth (W)
(242220,203144,0,4815,5054,1,169,-4931.47,3436.55,-116.6,0,0,0,0,1,60,100,1), -- Rusty Harpoon Gun, spell focus (at the gun)
(242221,203244,0,4815,5030,1,169,-4893,3772,-147.9,0,0,0,0,1,60,100,1); -- Shallow's End, spell focus (P)

UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_dead_zinjatar_raider' WHERE `entry`=39911;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_abyssal_seahorse' WHERE `entry`=39996;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_fathom_lord_cave' WHERE `entry`=40161;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_cave_defense_controller' WHERE `entry`=40163;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_sambinos_modified_totem' WHERE `entry`=40233;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_toshes_vortex' WHERE `entry`=40277;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_ship_defense_commander' WHERE `entry`=40737;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_booby_trapped_bait' WHERE `entry`=41051;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_player_bait' WHERE `entry`=41093;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_gnaws' WHERE `entry`=41098;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_ship_defense_commander' WHERE `entry`=41769;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_dominated_great_shark' WHERE `entry`=42013;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vashjir_smugglers_scar_bunny' WHERE `entry`=46316;
-- vehicles without an id: the seat fits, the id itself is an estimate
UPDATE `creature_template` SET `VehicleId`=717 WHERE `entry`=39996;
UPDATE `creature_template` SET `VehicleId`=806 WHERE `entry`=41098;
UPDATE `creature_template` SET `VehicleId`=847 WHERE `entry`=42013;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (39422,39911,39996);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(39422,74489,2,0),
(39911,74901,1,0),
(39996,46598,1,0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (75346,78288,78296,86382);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(75346,'spell_vashjir_inflate_air_balloon'),
(78288,'spell_vashjir_dominate_great_shark'),
(78296,'spell_vashjir_eat_naga'),
(86382,'spell_vashjir_erunaks_scrying_orb');

UPDATE `creature_template_addon` SET `auras`='77824 76143 59562' WHERE `entry`=41672;

DELETE FROM `creature_text` WHERE `CreatureID` IN (39663,41672,40737,41769,40738,41771,40759,40782,40105,39996,41248,46316,41098,40161,39877);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(39663,0,0,'I thought I''d been left behind for sure.  Thanks for coming back for me!',12,0,0,0,0,0,0,40817,0,'Drowning Soldier - rescued'),
(39663,0,1,'You''re a life saver, $c.',12,0,0,0,0,0,0,40821,0,'Drowning Soldier - rescued'),
(39663,0,2,'I owe you.  Big time.',12,0,0,0,0,0,0,40822,0,'Drowning Soldier - rescued'),
(39663,0,3,'I won''t forget this.  Thank you.',12,0,0,0,0,0,0,40823,0,'Drowning Soldier - rescued'),
(39663,0,4,'I''m going to name my firstborn $n.',12,0,0,0,0,0,0,40824,0,'Drowning Soldier - rescued'),
(39663,0,5,'How many times is that that you''ve saved me today?  I lost count.',12,0,0,0,0,0,0,40825,0,'Drowning Soldier - rescued'),
(39663,0,6,'None left behind, eh?  You''re a stand-up $r.',12,0,0,0,0,0,0,40826,0,'Drowning Soldier - rescued'),
(39663,0,7,'I could kiss you.  I''ll spare you the shell-breath though.',12,0,0,0,0,0,0,40827,0,'Drowning Soldier - rescued'),
(41672,0,0,'I thought I''d been left behind for sure.  Thanks for coming back for me!',12,0,0,0,0,0,0,40817,0,'Drowning Warrior - rescued'),
(41672,0,1,'You''re a life saver, $c.',12,0,0,0,0,0,0,40821,0,'Drowning Warrior - rescued'),
(41672,0,2,'I owe you.  Big time.',12,0,0,0,0,0,0,40822,0,'Drowning Warrior - rescued'),
(41672,0,3,'I won''t forget this.  Thank you.',12,0,0,0,0,0,0,40823,0,'Drowning Warrior - rescued'),
(41672,0,4,'I''m going to name my firstborn $n.',12,0,0,0,0,0,0,40824,0,'Drowning Warrior - rescued'),
(41672,0,5,'How many times is that that you''ve saved me today?  I lost count.',12,0,0,0,0,0,0,40825,0,'Drowning Warrior - rescued'),
(41672,0,6,'None left behind, eh?  You''re a stand-up $r.',12,0,0,0,0,0,0,40826,0,'Drowning Warrior - rescued'),
(41672,0,7,'I could kiss you.  I''ll spare you the shell-breath though.',12,0,0,0,0,0,0,40827,0,'Drowning Warrior - rescued'),
(40737,0,0,'Brace yourselves, men!',14,0,0,396,0,0,0,40676,0,'Captain Taylor - battle begins'),
(40737,0,1,'Hold your ground, soldiers! Here they come!',14,0,0,396,0,0,0,40660,0,'Captain Taylor - battle begins'),
(40737,1,0,'Stay alert! Don''t let them drag you away!',14,0,0,396,0,0,0,40677,0,'Captain Taylor - battle'),
(40737,1,1,'Make them pay!',14,0,0,396,0,0,0,40704,0,'Captain Taylor - battle'),
(40737,1,2,'Don''t give up! Fight! Fight for the Alliance!',14,0,0,396,0,0,0,40705,0,'Captain Taylor - battle'),
(40737,1,3,'There are too many! Shaman, do something!',14,0,0,396,0,0,0,40661,0,'Captain Taylor - battle'),
(40737,1,4,'Their numbers are... endless...',14,0,0,396,0,0,0,40706,0,'Captain Taylor - battle'),
(40737,2,0,'My men - they''re all taken... Go! Save youselves!',14,0,100,396,0,0,0,40695,0,'Captain Taylor - defeat'),
(41769,0,0,'Warriors! Make ''em Bleed!',14,0,0,0,0,0,0,41606,0,'Legionnaire Nazgrim - battle begins'),
(41769,0,1,'For the Horde!',14,0,0,0,0,0,0,41607,0,'Legionnaire Nazgrim - battle begins'),
(41769,1,0,'Stand your ground... fight!',14,0,0,0,0,0,0,41608,0,'Legionnaire Nazgrim - battle'),
(41769,1,1,'Fight like the orcs you were born to be! There is no retreat!',14,0,0,0,0,0,0,41609,0,'Legionnaire Nazgrim - battle'),
(41769,2,0,'We are... beaten. Escape if you can...',14,0,100,0,0,0,0,41610,0,'Legionnaire Nazgrim - defeat'),
(40738,0,0,'No! Ahhhhh.....',14,0,0,396,0,0,0,40692,0,'Stormwind Seal - taken'),
(40738,0,1,'Gah... heeelp!',14,0,0,396,0,0,0,40694,0,'Stormwind Seal - taken'),
(40738,0,2,'Urk... no...',14,0,0,0,0,0,0,40678,0,'Stormwind Seal - taken'),
(41771,0,0,'Thrall''s balls! They''re everywhere...',14,0,0,0,0,0,0,41611,0,'Hellscream''s Vanguard - taken'),
(41771,0,1,'Nazgrim! They have me....',14,0,0,0,0,0,0,41612,0,'Hellscream''s Vanguard - taken'),
(41771,0,2,'Grahhhh!!',14,0,0,0,0,0,0,41613,0,'Hellscream''s Vanguard - taken'),
(40759,0,0,'A healthy one! My Lady will be mosst pleased...',12,0,0,0,0,0,0,40696,0,'Zin''jatar Raider - attack'),
(40759,0,1,'You shall sssserve the Lady for the resst of your daysss!',12,0,0,0,0,0,0,40697,0,'Zin''jatar Raider - attack'),
(40759,0,2,'None essscape!',12,0,0,0,0,0,0,40698,0,'Zin''jatar Raider - attack'),
(40759,0,3,'Come, sssoftsskin. We have work for you to do!',12,0,0,0,0,0,0,40699,0,'Zin''jatar Raider - attack'),
(40759,0,4,'Your laborss sshall be an offering to the Lady...',12,0,0,0,0,0,0,40700,0,'Zin''jatar Raider - attack'),
(40759,0,5,'You ssserve or you die, sssoftsskin!',12,0,0,0,0,0,0,40701,0,'Zin''jatar Raider - attack'),
(40759,0,6,'You cannot hide, breather!',12,0,0,0,0,0,0,40702,0,'Zin''jatar Raider - attack'),
(40759,0,7,'Sshe will find you....',12,0,0,0,0,0,0,40703,0,'Zin''jatar Raider - attack'),
(40782,0,0,'A healthy one! My Lady will be mosst pleased...',12,0,0,0,0,0,0,40696,0,'Zin''jatar Raider - attack'),
(40782,0,1,'You shall sssserve the Lady for the resst of your daysss!',12,0,0,0,0,0,0,40697,0,'Zin''jatar Raider - attack'),
(40782,0,2,'None essscape!',12,0,0,0,0,0,0,40698,0,'Zin''jatar Raider - attack'),
(40782,0,3,'Come, sssoftsskin. We have work for you to do!',12,0,0,0,0,0,0,40699,0,'Zin''jatar Raider - attack'),
(40782,0,4,'Your laborss sshall be an offering to the Lady...',12,0,0,0,0,0,0,40700,0,'Zin''jatar Raider - attack'),
(40782,0,5,'You ssserve or you die, sssoftsskin!',12,0,0,0,0,0,0,40701,0,'Zin''jatar Raider - attack'),
(40782,0,6,'You cannot hide, breather!',12,0,0,0,0,0,0,40702,0,'Zin''jatar Raider - attack'),
(40782,0,7,'Sshe will find you....',12,0,0,0,0,0,0,40703,0,'Zin''jatar Raider - attack'),
(40105,0,0,'We were most fortunate to escape, $n. Follow me.',12,0,100,396,0,0,0,40710,0,'Erunak Stonespeaker - after the rescue'),
(39996,0,0,'Grab the Seahorse while it''s distracted!',42,0,100,0,0,0,0,46414,0,'Abyssal Seahorse - at the lure'),
(39996,1,0,'Hold on tight!
|TInterface\\Icons\\misc_arrowlup.blp:32|t',42,0,100,0,0,0,0,39990,0,'Abyssal Seahorse - hold on'),
(39996,2,0,'Lean right!
|TInterface\\Icons\\misc_arrowright.blp:32|t',42,0,100,0,0,0,0,39991,0,'Abyssal Seahorse - lean right'),
(39996,3,0,'Lean left!
|TInterface\\Icons\\misc_arrowleft.blp:32|t',42,0,100,0,0,0,0,40031,0,'Abyssal Seahorse - lean left'),
(39996,4,0,'Good work!
',42,0,0,0,0,0,0,40503,0,'Abyssal Seahorse - correct'),
(39996,4,1,'Good!
',42,0,0,0,0,0,0,40504,0,'Abyssal Seahorse - correct'),
(39996,4,2,'Excellent!
',42,0,0,0,0,0,0,40505,0,'Abyssal Seahorse - correct'),
(39996,4,3,'Unshakable!
',42,0,0,0,0,0,0,40506,0,'Abyssal Seahorse - correct'),
(39996,4,4,'Smooth moves!
',42,0,0,0,0,0,0,40507,0,'Abyssal Seahorse - correct'),
(39996,5,0,'You''re losing grip.  Be careful!
',42,0,100,0,0,0,0,39993,0,'Abyssal Seahorse - mistake'),
(39996,6,0,'Well done!
',42,0,100,0,0,0,0,39992,0,'Abyssal Seahorse - subdued'),
(39996,7,0,'The Abyssal Seahorse seems very displeased.',42,0,100,0,0,0,0,46393,0,'Abyssal Seahorse - thrown off'),
(41248,0,0,'Well done, $n! I imagine your journeys beneath the waves will be much smoother from here out.',12,0,100,0,0,0,0,46415,0,'Moanah Stormhoof - seahorse subdued'),
(41248,1,0,'Patience, friend. Allow me to assist in preparing another attempt.',12,0,100,0,0,0,0,39996,0,'Moanah Stormhoof - seahorse lost'),
(46316,0,0,'Leave Smuggler''s Scar to signal Adarrah',42,0,100,0,0,0,0,46392,0,'Smuggler''s Scar scouted'),
(41098,0,0,'|cFFFF2222Fire Harpoon Gun!|r',42,0,100,0,0,0,0,40478,0,'Gnaws - above the harpoon gun'),
(40161,0,0,'Fathom-Lord Zin''jatar has entered the battle!',41,0,100,0,0,0,0,46486,0,'Fathom-Lord Zin''jatar - enters'),
(39877,0,0,'These are definitely the ones that raided our boats, but I don''t see any of our missing people. Where did they take them?',12,0,100,0,0,0,0,40485,0,'Toshe Chaosrender - Fathom-Lord repelled');

DELETE FROM `areatrigger_involvedrelation` WHERE `id` IN (5789,6649,6650);
INSERT INTO `areatrigger_involvedrelation` (`id`,`quest`) VALUES
(5789,14482),
(6650,14482),
(6649,25924);
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=39422;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39422,39663,41672,41548,41955,41192,41340,41885,39882);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND (`entryorguid` IN (39422,39663,41672,41548,41955,41192,41340,41885,39882) OR (`entryorguid`=40223 AND `id` IN (2,3)) OR (`entryorguid` IN (40855,41002) AND `id`=1));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39663,0,0,1,8,0,100,1,74151,0,0,0,0,33,39663,0,0,0,0,0,7,0,0,0,0,0,0,0,'Drowning Soldier - On Spellhit - Quest Credit'),
(39663,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,1,0,0,0,7,0,0,0,0,0,0,0,'Drowning Soldier - Linked - Say Line 0'),
(39663,0,2,3,61,0,100,0,0,0,0,0,0,28,76143,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drowning Soldier - Linked - Remove Aura'),
(39663,0,3,4,61,0,100,0,0,0,0,0,0,18,33554432,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drowning Soldier - Linked - Set Flag Not Selectable'),
(39663,0,4,5,61,0,100,0,0,0,0,0,0,114,0,40,0,0,0,0,1,0,0,0,0,0,20,0,'Drowning Soldier - Linked - Rise'),
(39663,0,5,0,61,0,100,0,0,0,0,0,0,41,6000,30,0,0,0,0,1,0,0,0,0,0,0,0,'Drowning Soldier - Linked - Despawn'),
(41672,0,0,1,8,0,100,1,77825,0,0,0,0,33,41672,0,0,0,0,0,7,0,0,0,0,0,0,0,'Drowning Warrior - On Spellhit - Quest Credit'),
(41672,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,1,0,0,0,7,0,0,0,0,0,0,0,'Drowning Warrior - Linked - Say Line 0'),
(41672,0,2,3,61,0,100,0,0,0,0,0,0,28,76143,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drowning Warrior - Linked - Remove Aura'),
(41672,0,3,4,61,0,100,0,0,0,0,0,0,18,33554432,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drowning Warrior - Linked - Set Flag Not Selectable'),
(41672,0,4,5,61,0,100,0,0,0,0,0,0,114,0,40,0,0,0,0,1,0,0,0,0,0,20,0,'Drowning Warrior - Linked - Rise'),
(41672,0,5,0,61,0,100,0,0,0,0,0,0,41,6000,30,0,0,0,0,1,0,0,0,0,0,0,0,'Drowning Warrior - Linked - Despawn'),
(41548,0,0,1,8,0,100,1,77671,0,0,0,0,11,77683,2,0,0,0,0,7,0,0,0,0,0,0,0,'Imprisoned Soldier - On Spellhit - Quest Credit'),
(41548,0,1,2,61,0,100,0,0,0,0,0,0,18,33554432,0,0,0,0,0,1,0,0,0,0,0,0,0,'Imprisoned Soldier - Linked - Set Flag Not Selectable'),
(41548,0,2,3,61,0,100,0,0,0,0,0,0,114,0,40,0,0,0,0,1,0,0,0,0,0,20,0,'Imprisoned Soldier - Linked - Rise'),
(41548,0,3,0,61,0,100,0,0,0,0,0,0,41,6000,30,0,0,0,0,1,0,0,0,0,0,0,0,'Imprisoned Soldier - Linked - Despawn'),
(41955,0,0,1,8,0,100,1,77671,0,0,0,0,11,77683,2,0,0,0,0,7,0,0,0,0,0,0,0,'Imprisoned Warrior - On Spellhit - Quest Credit'),
(41955,0,1,2,61,0,100,0,0,0,0,0,0,18,33554432,0,0,0,0,0,1,0,0,0,0,0,0,0,'Imprisoned Warrior - Linked - Set Flag Not Selectable'),
(41955,0,2,3,61,0,100,0,0,0,0,0,0,114,0,40,0,0,0,0,1,0,0,0,0,0,20,0,'Imprisoned Warrior - Linked - Rise'),
(41955,0,3,0,61,0,100,0,0,0,0,0,0,41,6000,30,0,0,0,0,1,0,0,0,0,0,0,0,'Imprisoned Warrior - Linked - Despawn'),
(39422,0,0,0,73,0,100,0,0,0,0,0,0,41,1000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Coilshell Sifter - On Spellclick - Despawn'),
(41192,0,0,0,8,0,100,0,77275,0,0,0,0,11,77281,2,0,0,0,0,7,0,0,0,0,0,0,0,'The Pewter Prophet - On Spellhit - Quest Credit'),
(41340,0,0,0,62,0,100,0,11514,0,0,0,0,11,77572,2,0,0,0,0,7,0,0,0,0,0,0,0,'Private Pollard - On Last Gossip Option - Quest Credit'),
(41885,0,0,0,62,0,100,0,11562,0,0,0,0,11,78108,2,0,0,0,0,7,0,0,0,0,0,0,0,'Gurrok - On Last Gossip Option - Quest Credit'),
(39882,0,0,0,19,0,100,0,25217,0,0,0,0,11,75087,2,0,0,0,0,7,0,0,0,0,0,0,0,'The Great Sambino - On Quest ''Totem Modification'' Taken - Create Totem'),
(40223,0,2,0,27,0,100,512,0,0,0,0,0,11,75385,2,0,0,0,0,1,0,0,0,0,0,0,0,'Speckled Sea Turtle - On Passenger Boarded - Quest Credit'),
(40855,0,1,0,6,0,100,0,0,0,0,0,0,7,27729,1,0,0,0,0,7,0,0,0,0,0,0,0,'Slitherfin Eel - On Death - Offer Quest ''Once More, With Eeling'''),
(41002,0,1,0,6,0,100,0,0,0,0,0,0,7,27729,1,0,0,0,0,7,0,0,0,0,0,0,0,'Slickskin Eel - On Death - Offer Quest ''Once More, With Eeling'''),
(40223,0,3,0,28,0,100,512,0,0,0,0,0,41,3000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Speckled Sea Turtle - On Passenger Removed - Despawn');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry` IN (40855,41002);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=39422;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (75342,77275,78296,76859,75346,75109);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry` IN (74151,77825,75189,77671,78287);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,75342,0,0,31,0,3,40174,0,0,0,0,'','Toshe''s Hunting Spear - Fleeing Zin''jatar Fathom-Stalker'),
(13,1,77275,0,0,31,0,3,41192,0,0,0,0,'','Smash the Prophet - The Pewter Prophet'),
(13,1,78296,0,0,31,0,3,41481,0,0,0,0,'','Eat Naga - Zin''jatar Guardian'),
(13,1,76859,0,0,31,0,3,41093,0,0,0,0,'','Fire Harpoon Gun - Player-Bait'),
(13,1,75346,0,0,31,0,5,202887,0,0,0,0,'','Inflate Air Balloon - Air Source'),
(13,2,75346,0,0,31,0,3,40399,0,0,0,0,'','Inflate Air Balloon - Sambino''s Air Balloon'),
(13,1,75109,0,0,31,0,3,40280,0,0,0,0,'','Toshe''s Vortex - Swarming Serpent'),
(17,0,74151,0,0,31,1,3,39663,0,0,0,0,'','Blow Bubble - Drowning Soldier'),
(17,0,77825,0,0,31,1,3,41672,0,0,0,0,'','Blow Bubble - Drowning Warrior'),
(17,0,75189,0,0,31,1,3,40223,0,0,0,0,'','Mount Sea Turtle - Speckled Sea Turtle'),
(17,0,77671,0,0,31,1,3,41548,0,0,0,0,'','Breathstone - imprisoned soldiers'),
(17,0,77671,0,1,31,1,3,41955,0,0,0,0,'','Breathstone - imprisoned soldiers'),
(17,0,78287,0,0,31,1,3,41997,0,0,0,0,'','Dominate Creature - Famished Great Shark'),
(17,0,78287,0,1,31,1,3,41998,0,0,0,0,'','Dominate Creature - Famished Great Shark'),
(22,2,40855,0,0,47,0,27729,1,0,0,0,0,'','Offer quest ''Once More, With Eeling'' - quest not taken'),
(22,2,40855,0,0,27,0,80,3,0,0,0,0,'','Offer quest ''Once More, With Eeling'' - level 80 or higher'),
(22,2,41002,0,0,47,0,27729,1,0,0,0,0,'','Offer quest ''Once More, With Eeling'' - quest not taken'),
(22,2,41002,0,0,27,0,80,3,0,0,0,0,'','Offer quest ''Once More, With Eeling'' - level 80 or higher'),
(18,39422,74489,0,0,9,0,25219,0,0,0,0,0,'','Coilshell Sifter - Don''t be Shellfish in progress');

UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID` IN (11489,11508,11509,11510,11511,11514,11555,11558,11559,11560,11562) AND `OptionID`=0;
DELETE FROM `gossip_menu_option` WHERE `MenuID`=11557 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`) VALUES
(11557,0,0,'How did you get down here?',41707,1,1,11558,0,0,0,'',0);

DELETE FROM `spell_area` WHERE (`spell`=75974 AND `area`=5012) OR (`spell`=77790 AND `area`=5056) OR (`spell`=49416 AND `area`=5059) OR (`spell`=49417 AND `area`=5059) OR (`spell`=77040 AND `area`=5054) OR `spell` IN (74848,75577,77823);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(75974,5012,0,25558,0,0,2,3,64,9), -- Erunak leaves the Briny Cutter
(77790,5056,0,25949,0,0,2,3,64,9), -- Erunak leaves the Immortal Coil
(49416,5059,25888,25888,0,0,2,3,10,11), -- Imprisoned Soldiers
(49417,5059,26008,26008,0,0,2,3,10,11), -- Imprisoned Warriors
(77040,5054,25670,25743,0,0,2,3,66,9), -- cursed Budd
(77823,5051,25281,25281,0,0,2,3,10,11), -- Drowning Soldiers
(77823,5051,25936,25936,0,0,2,3,10,11), -- Drowning Warriors
(77823,5052,25281,25281,0,0,2,3,10,11), -- Drowning Soldiers
(77823,5052,25936,25936,0,0,2,3,10,11), -- Drowning Warriors
(75577,4961,25215,25215,0,0,2,3,10,11), -- Dead Zin'jatar Raiders
(75577,4963,25215,25215,0,0,2,3,10,11), -- Dead Zin'jatar Raiders
(75577,5005,25215,25215,0,0,2,3,10,11), -- Dead Zin'jatar Raiders
(74848,5006,25334,25164,0,0,2,2,64,9); -- phase of the naga attack stays in Damplight Cavern

-- groups whose quests are all needed
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25357 WHERE `ID` IN (25357,25546);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25545 WHERE `ID` IN (25545,25564);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25942 WHERE `ID` IN (25942,25943,25946);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25944 WHERE `ID` IN (25944,25947);
-- 25384 is disabled
UPDATE `quest_template_addon` SET `PrevQuestID`=25598 WHERE `ID`=25602;
UPDATE `quest_template_addon` SET `PrevQuestID`=25794 WHERE `ID` IN (25812,26000);
UPDATE `quest_template_addon` SET `PrevQuestID`=25334 WHERE `ID`=25164;
-- the same quest for both factions at one NPC
UPDATE `quest_template_addon` SET `AllowableRaces`=2098253 WHERE `ID` IN (25812,25824,25885,25888);
UPDATE `quest_template_addon` SET `AllowableRaces`=946 WHERE `ID` IN (26000,26007,26040,26008);
