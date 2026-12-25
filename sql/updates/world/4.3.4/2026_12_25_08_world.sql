-- Creature skills of Ulduar and Icecrown Citadel

-- Razorscale: the controller (33233) had no spawn. It builds the harpoon guns and passes their shots on, without it
-- the boss could never be grounded. Position between the guns of the 10 player mode is an estimate (invisible trigger).
DELETE FROM `creature` WHERE `guid`=399700;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`unit_flags2`,`ScriptName`,`VerifiedBuild`) VALUES
(399700,33233,603,0,0,3,0,1,0,0,-1,0,0,580.7,-135.7,391.517,4.7,604800,0,0,12600,0,0,0,0,0,'',0);

-- Razorscale: Flame Breath was limited to Dark Rune Guardians and never hurt the raid. It hits every enemy in the cone.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=63317;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,63317,0,0,31,0,3,33388,0,0,0,0,'','Flame Breath - Dark Rune Guardian'),
(13,3,63317,0,1,31,0,3,33453,0,0,0,0,'','Flame Breath - Dark Rune Watcher'),
(13,3,63317,0,2,31,0,3,33846,0,0,0,0,'','Flame Breath - Dark Rune Sentinel'),
(13,3,63317,0,3,31,0,4,0,0,0,0,0,'','Flame Breath - Players');

-- Assembly of Iron: the Lightning Elementals of the Rune of Summoning explode with their first swing. Their passive aura
-- lowers the hit chance by 100%, so the proc has to accept missed attacks as well; without it they never exploded.
DELETE FROM `spell_proc` WHERE `SpellId`=62052;
INSERT INTO `spell_proc` (`SpellId`,`SchoolMask`,`SpellFamilyName`,`SpellFamilyMask0`,`SpellFamilyMask1`,`SpellFamilyMask2`,`ProcFlags`,`SpellTypeMask`,`SpellPhaseMask`,`HitMask`,`AttributesMask`,`DisableEffectsMask`,`ProcsPerMinute`,`Chance`,`Cooldown`,`Charges`) VALUES
(62052,0,0,0,0,0,0,0,0,16383,0,0,0,0,0,0);

-- Hodir: Greater Heal and Dispel Magic of the friendly priests had no target conditions, so they healed Hodir and the ice blocks
-- and could dispel him. Allowed are the helpers (the heal cannot reach
-- players by its attributes) and for the dispel the players as well.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (62809,63499);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,62809,0,1,31,0,3,32893,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,2,31,0,3,32897,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,3,31,0,3,32900,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,4,31,0,3,32901,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,5,31,0,3,32941,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,6,31,0,3,32946,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,7,31,0,3,32948,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,8,31,0,3,32950,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,9,31,0,3,33325,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,10,31,0,3,33326,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,11,31,0,3,33327,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,12,31,0,3,33328,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,13,31,0,3,33330,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,14,31,0,3,33331,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,15,31,0,3,33332,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,62809,0,16,31,0,3,33333,0,0,0,0,'','Greater Heal - Hodir helper'),
(13,1,63499,0,0,31,0,4,0,0,0,0,0,'','Dispel Magic - Players'),
(13,1,63499,0,1,31,0,3,32893,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,2,31,0,3,32897,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,3,31,0,3,32900,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,4,31,0,3,32901,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,5,31,0,3,32941,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,6,31,0,3,32946,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,7,31,0,3,32948,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,8,31,0,3,32950,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,9,31,0,3,33325,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,10,31,0,3,33326,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,11,31,0,3,33327,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,12,31,0,3,33328,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,13,31,0,3,33330,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,14,31,0,3,33331,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,15,31,0,3,33332,0,0,0,0,'','Dispel Magic - Hodir helper'),
(13,1,63499,0,16,31,0,3,33333,0,0,0,0,'','Dispel Magic - Hodir helper');

-- Hodir: the scripts of the 10 player shaman and druid were swapped (Elementalist Avuun is the shaman, Ellie Nightfeather the druid,
-- like their 25 player counterparts 33328 and 33325).
UPDATE `creature_template` SET `ScriptName`='npc_hodir_shaman' WHERE `entry`=32900;
UPDATE `creature_template` SET `ScriptName`='npc_hodir_druid' WHERE `entry`=32901;

-- Mimiron hard mode: Flame Suppressant of Leviathan Mk II extinguishes all flames (second effect), it had neither script nor target condition.
DELETE FROM `spell_script_names` WHERE `spell_id`=64570;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(64570,'spell_mimiron_clear_fires');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=64570;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,64570,0,0,31,0,3,34363,0,0,0,0,'','Flame Suppressant MK EFFECT_1 can only hit NPC_FLAME'),
(13,2,64570,0,1,31,0,3,34121,0,0,0,0,'','Flame Suppressant MK EFFECT_1 can only hit NPC_FLAME_SPREAD');

-- Mimiron hard mode: the health bonus of Emergency Mode went to Mimiron instead of the turret, only the first effect had the target condition.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=65101;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,65101,0,0,31,0,3,34071,0,0,0,0,'','Emergency Mode can only hit NPC_LEVIATHAN_MKII_TURRET');

-- Flame Leviathan (tower of frost / flames): Hodir's Fury and Mimiron's Inferno had no target condition, the missiles flew to the nearest
-- unit of any kind instead of the ground beacon (like 62906 and 62911 of the other two towers).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (62533,62909);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,62533,0,0,31,0,3,33212,0,0,0,0,'','Hodir''s Fury to Hodir''s Fury'),
(13,1,62909,0,0,31,0,3,33370,0,0,0,0,'','Mimiron''s Inferno to Mimiron''s Inferno');

-- Flame Leviathan: the seats on his back were empty since the accessories got lost. The Leviathan Defense Turret (Searing Flame) guards the
-- Overload Control Device, without the device the raid could never shut his systems down (Overload Circuit, 62399).
DELETE FROM `vehicle_template_accessory` WHERE `entry`=33114;
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(33114,33142,1,1,'Flame Leviathan Seat - Leviathan Defense Turret',6,30000),
(33114,33143,2,1,'Flame Leviathan Seat - Overload Control Device',6,30000);

-- Flame Leviathan (25 player): vehicle 340 with four seats, two were installed but the script asks for four overloaded devices.
UPDATE `creature_template` SET `VehicleId`=340 WHERE `entry`=34003;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=34003;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(34003,46598,1,0);
DELETE FROM `vehicle_template_accessory` WHERE `entry`=34003;
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(34003,33114,0,1,'Flame Leviathan (1)',6,30000),
(34003,33114,1,1,'Flame Leviathan (1)',6,30000),
(34003,33114,2,1,'Flame Leviathan (1)',6,30000),
(34003,33114,3,1,'Flame Leviathan (1)',6,30000),
(34003,33139,7,1,'Flame Leviathan (1)',6,30000);

-- Yogg-Saron, Crusher Tentacle: Crush (64147) was cast at the victim, but it has no range of its own and always failed as out of range.
-- The script casts it in front of the tentacle instead.
DELETE FROM `spell_script_names` WHERE `spell_id`=64146;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(64146,'spell_yogg_saron_crush');

-- Icecrown Citadel trash, Frenzied Abomination: Cleave had no target at all and was never cast, now cast at the victim.
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=37546 AND `source_type`=0 AND `id`=0 AND `link`=0;

-- Icecrown Citadel, Rampart of Skulls: the healers of the Skybreaker and the Kor'kron never healed anybody. Target type 26 (closest friendly)
-- only accepts players in this core. Heal wounded allies with event 74 (friendly between x-y% health), Earth Shield with event 16
-- (friendly missing buff). The timers are kept, the health limits are estimates.
UPDATE `smart_scripts` SET `event_type`=16,`event_param1`=69926,`event_param2`=40,`event_param3`=20000,`event_param4`=25000,`event_param5`=0,`target_type`=7,`target_param1`=0 WHERE `entryorguid` IN (37016,37031) AND `source_type`=0 AND `id`=0 AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=80,`event_param3`=40,`event_param4`=6000,`event_param5`=7000,`target_type`=7,`target_param1`=0 WHERE `entryorguid` IN (37016,37031) AND `source_type`=0 AND `id` IN (1,2) AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=80,`event_param3`=40,`event_param4`=5000,`event_param5`=10000,`target_type`=7,`target_param1`=0 WHERE `entryorguid` IN (37021,37034) AND `source_type`=0 AND `id`=0 AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=50,`event_param3`=40,`event_param4`=25000,`event_param5`=30000,`target_type`=7,`target_param1`=0 WHERE `entryorguid` IN (37021,37034) AND `source_type`=0 AND `id`=2 AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=95,`event_param3`=40,`event_param4`=3000,`event_param5`=5000,`target_type`=7,`target_param1`=0 WHERE `entryorguid` IN (37027,37030) AND `source_type`=0 AND `id`=0 AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=80,`event_param3`=40,`event_param4`=18000,`event_param5`=24000,`target_type`=7,`target_param1`=0 WHERE `entryorguid` IN (37027,37030) AND `source_type`=0 AND `id`=1 AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=60,`event_param3`=40,`event_param4`=10000,`event_param5`=15000,`target_type`=7,`target_param1`=0 WHERE `entryorguid` IN (37027,37030) AND `source_type`=0 AND `id`=2 AND `link`=0;

-- Icecrown Citadel trash, Deathspeaker High Priest: Dark Reckoning (69483) was a debuff without any effect. It drains 14250-15750 health
-- from the target and its neighbours (69482) when it runs out.
DELETE FROM `spell_script_names` WHERE `spell_id`=69483;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(69483,'spell_icc_dark_reckoning');

-- Icecrown Citadel trash, Nerub'ar Broodkeeper: the row that should heal a wounded ally had the entry of the creature (36725, a cosmetic
-- spell) in the place of the spell id. The heal of the broodkeepers is Dark Mending.
UPDATE `smart_scripts` SET `action_param1`=71020,`comment`='Nerub''ar Broodkeeper - Friendly At 5000 Health - Cast ''Dark Mending''' WHERE `entryorguid`=36725 AND `source_type`=0 AND `id`=4 AND `link`=0;

-- Sister Svalna: Impaling Spear (71443). The spear could not stick in the player and vanished after half a second, so nobody could pull it
-- out and the impaled player always died. The script now places the spear when the player has become a vehicle.
DELETE FROM `spell_script_names` WHERE `spell_id`=71443;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(71443,'spell_svalna_impaling_spear');
-- The click on the spear (71462, removes the spear and creates the item to throw) was refused with "invalid target": the core wants a player as
-- explicit target of a spell that creates an item. The clicking player is now caster and target, spell_svalna_remove_spear finds the spear.
UPDATE `npc_spellclick_spells` SET `cast_flags`=3 WHERE `npc_entry`=38248 AND `spell_id`=71462;

-- Lady Deathwhisper's Cult Fanatics: Vampiric Might (70674) increased the damage but never healed the fanatic for 300% of the damage done.
DELETE FROM `spell_script_names` WHERE `spell_id`=70674;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(70674,'spell_cultist_vampiric_might');

-- The Lich King's platform is a gameobject and has no navigation mesh. With
-- mmap.enablePathFinding = 1 every chase there ends without a path: the Lich King, the
-- Shambling Horrors, Drudge Ghouls, Raging Spirits and Ice Spheres stood still.
-- CREATURE_FLAG_EXTRA_IGNORE_PATHFINDING lets them walk on a straight line (all difficulties).
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 0x20000000 WHERE `entry` IN
(36597, 39166, 39167, 39168, -- The Lich King
 37698, 39299, 39300, 39301, -- Shambling Horror
 37695, 39309, 39310, 39311, -- Drudge Ghoul
 36701, 39302, 39303, 39304, -- Raging Spirit
 36633, 39305, 39306, 39307); -- Ice Sphere

-- Icecrown Citadel: the Spirit Alarms and Geist Alarms had 2 in the field that the core reads as "bomb":
-- they went off by themselves 10 seconds after the grid was loaded and woke all four Deathbound Wards at once.
-- 1 = triggered by a player who steps on it, once
UPDATE `gameobject_template` SET `Data4` = 1 WHERE `entry` IN (201814, 201815, 201816, 201817, 201888, 201889) AND `type` = 6;

-- Flame Leviathan, Tower of Life: the Writhing Lashers had no script and vanished 10 seconds after they appeared, the Wards of Life after 3,
-- none of them ever attacked. Both now fight until they are killed (npc_freya_ward_summon), and Freya's Ward (62907) summons the lashers with
-- its dummy effect, whose value is the summon spell 62947. Estimate: 3 lashers per corner and wave in 10 player raids, 5 in 25 player raids.
UPDATE `creature_template` SET `ScriptName`='npc_freya_ward_summon' WHERE `entry`=33387;
DELETE FROM `spell_script_names` WHERE `spell_id`=62907;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(62907,'spell_freyas_ward');

-- Icecrown Citadel trash, Blighted Abomination: Scourge Hook (71140, minimum range 8 yards) was cast on the tank who stands in melee range and
-- therefore always failed. It now hooks a random other player like the Rampaging Abomination (29186) does.
UPDATE `smart_scripts` SET `target_type`=6,`target_param1`=40,`target_param2`=1 WHERE `entryorguid`=37022 AND `source_type`=0 AND `id`=0 AND `link`=0;

-- Icecrown Citadel trash, Plague Scientist: Plague Stream (69871, +100% damage for an ally) was cast in combat on every creature within 30 yards
-- in turn, each channel ended the one before, and the last one was usually a critter (Plagued Insect). It now goes to one fighting ally.
-- The condition keeps the scientist himself out, the spell cannot target the caster.
UPDATE `smart_scripts` SET `event_type`=16,`event_param1`=69871,`event_param2`=30,`event_param3`=25000,`event_param4`=26000,`target_type`=7,`target_param1`=0,`target_param2`=0,`target_param3`=0,
 `comment`='Plague Scientist - On Friendly Unit Missing Buff ''Plague Stream'' - Cast ''Plague Stream''' WHERE `entryorguid`=37023 AND `source_type`=0 AND `id`=2 AND `link`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=37023 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,37023,0,0,33,0,1,0,0,1,0,0,'','Plague Scientist - Plague Stream only for other creatures');

-- Kologarn, Stone Grip: the absorb (64224 = 80000 in 10 player raids, 64225 = 380000 in 25 player raids) that counts the damage done to the Right Arm had no
-- target condition and landed as a shield on the nearest player. The arm never "broke", so gripped players could not be freed by damage to the arm.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (64224,64225,65594);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,64224,0,0,31,0,3,32934,0,0,0,0,'','Stone Grip Absorb (10 player) - Target Right Arm'),
(13,1,64225,0,0,31,0,3,32934,0,0,0,0,'','Stone Grip Absorb (25 player) - Target Right Arm');
