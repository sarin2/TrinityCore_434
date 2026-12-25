-- Creature skills of the classic raids

-- Classic raids (Molten Core, Blackwing Lair, Ruins and Temple of Ahn'Qiraj): creature abilities

-- Majordomo Executus: Magic Reflection and Damage Shield target creatures by entry. Without a condition they hit everything
-- in 100 yards, so the players also received the spell reflection and the damage shield.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (20619,21075);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,20619,0,0,31,0,3,12018,0,0,0,0,'','Magic Reflection - target Majordomo Executus'),
(13,1,20619,0,1,31,0,3,11663,0,0,0,0,'','Magic Reflection - target Flamewaker Healer'),
(13,1,20619,0,2,31,0,3,11664,0,0,0,0,'','Magic Reflection - target Flamewaker Elite'),
(13,1,21075,0,0,31,0,3,12018,0,0,0,0,'','Damage Shield - target Majordomo Executus'),
(13,1,21075,0,1,31,0,3,11663,0,0,0,0,'','Damage Shield - target Flamewaker Healer'),
(13,1,21075,0,2,31,0,3,11664,0,0,0,0,'','Damage Shield - target Flamewaker Elite');

-- Golemagg's Trust strengthens the Core Ragers only. Without a condition it hit everything in 30 yards.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=20553;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,20553,0,0,31,0,3,11672,0,0,0,0,'','Golemagg''s Trust - target Core Rager');

-- Firewalker: every missile of Fire Blossom was aimed at the Firewalker himself and failed.
DELETE FROM `spell_script_names` WHERE `spell_id`=19636;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(19636,'spell_mc_fire_blossom');

-- Colonel Zerran's Enlarge and Major Yeggeth's Shield of Rajaxx are friendly spells but were cast on a player and always failed.
UPDATE `smart_scripts` SET `target_type`=1,`target_param1`=0,`target_param2`=0,`target_param3`=0 WHERE `entryorguid` IN (15385,15386) AND `source_type`=0 AND `id`=1 AND `link`=0 AND `action_param1` IN (25462,25282);

-- Magmadar: Lava Bomb is a missile that leaves the burning ground under a random player.
-- Baron Geddon: Armageddon has to kill him together with the explosion.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (19411,20474,20479);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(19411,'spell_magmadar_lava_bomb'),
(20474,'spell_magmadar_lava_bomb'),
(20479,'spell_baron_geddon_armageddon');

-- Nefarian: the class calls hit every class, Wild Magic, Corrupted Healing, Corrupted Totems and Summon Infernals did nothing.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (23397,23398,23401,23410,23414,23418,23424,23425,23427,23436);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(23397,'spell_nefarian_class_call'),
(23398,'spell_nefarian_class_call'),
(23401,'spell_nefarian_class_call'),
(23410,'spell_nefarian_class_call'),
(23414,'spell_nefarian_class_call'),
(23418,'spell_nefarian_class_call'),
(23425,'spell_nefarian_class_call'),
(23427,'spell_nefarian_class_call'),
(23436,'spell_nefarian_class_call'),
(23401,'spell_nefarian_corrupted_healing'),
(23410,'spell_nefarian_wild_magic'),
(23424,'spell_nefarian_corrupted_totems'),
(23427,'spell_nefarian_summon_infernals');

-- Corrupted Healing reacts to direct healing spells, the spell data has no proc flags.
DELETE FROM `spell_proc` WHERE `SpellId`=23401;
INSERT INTO `spell_proc` (`SpellId`,`SchoolMask`,`SpellFamilyName`,`SpellFamilyMask0`,`SpellFamilyMask1`,`SpellFamilyMask2`,`ProcFlags`,`SpellTypeMask`,`SpellPhaseMask`,`HitMask`,`AttributesMask`,`DisableEffectsMask`,`ProcsPerMinute`,`Chance`,`Cooldown`,`Charges`) VALUES
(23401,0,0,0,0,0,16384,2,2,0,0,0,0,100,0,0);

-- Siphon Blessing: the paladins have to protect Nefarian, without a condition it was the nearest unit.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=23415;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,23415,0,0,31,0,3,11583,0,0,0,0,'','Improved Blessing of Protection - target Nefarian');

-- Chromaggus is healed when a player with the red affliction dies.
DELETE FROM `spell_script_names` WHERE `spell_id`=23155;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(23155,'spell_chromaggus_brood_affliction_red');

-- Anubisath Sentinel: the periodic strikes were aimed at the sentinel himself, the mana burn aura burned nothing, Shadow Storm also hit enemies closer than 25 yards.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (9347,21737,26626,26546);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(9347,'spell_anubisath_sentinel_periodic_strike'),
(21737,'spell_anubisath_sentinel_periodic_strike'),
(26626,'spell_anubisath_sentinel_mana_burn_area'),
(26546,'spell_anubisath_sentinel_shadow_storm');

-- Itch turns into a catalyst (poison and slow) when it runs out, nothing happened before.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (25185,26077);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(25185,'spell_ahnqiraj_itch'),
(26077,'spell_ahnqiraj_itch');

-- Vekniss Soldier: Aggro Drones calls the Vekniss Drones within 30 yards, the dummy effect did nothing.
DELETE FROM `spell_script_names` WHERE `spell_id`=25153;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(25153,'spell_temple_of_ahnqiraj_aggro_drones');

-- Captain Tuubid: Attack Order marks a player, his soldiers attack that player for 10 seconds. A random target instead of the tank (estimate).
DELETE FROM `spell_script_names` WHERE `spell_id`=25471;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(25471,'spell_captain_tuubid_attack_order');
UPDATE `smart_scripts` SET `target_type`=5 WHERE `entryorguid`=15392 AND `source_type`=0 AND `id`=1 AND `link`=0;

-- Obsidian Eradicator: has to start without mana like the Obsidian Nullifier, wrong action (90 set unit bytes, 108 set power).
UPDATE `smart_scripts` SET `action_type`=108, `comment`='Obsidian Eradicator - Out of Combat - Set Mana To 0' WHERE `entryorguid`=15262 AND `source_type`=0 AND `id`=0 AND `link`=0;

-- Vekniss Soldier: Aggro Drones is a self buff. With the victim as target the first cast got lost when the fight started without a victim, the next one came after 60 seconds.
UPDATE `smart_scripts` SET `target_type`=1 WHERE `entryorguid`=15229 AND `source_type`=0 AND `id`=0 AND `link`=0;

-- Obsidian Nullifier: Nullify has to leave its targets with 1 health (tooltip), it only stunned them.
DELETE FROM `spell_script_names` WHERE `spell_id`=26552;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(26552,'spell_temple_of_ahnqiraj_nullify');

-- Ossirian: the five weaknesses of the crystals had no target condition. They also hit the players, the tornados and the trigger, players took 100% more damage of that school.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (25177,25178,25180,25181,25183);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,25177,0,0,31,0,3,15339,0,0,0,0,'','Fire Weakness - target Ossirian the Unscarred'),
(13,3,25178,0,0,31,0,3,15339,0,0,0,0,'','Frost Weakness - target Ossirian the Unscarred'),
(13,3,25180,0,0,31,0,3,15339,0,0,0,0,'','Nature Weakness - target Ossirian the Unscarred'),
(13,3,25181,0,0,31,0,3,15339,0,0,0,0,'','Arcane Weakness - target Ossirian the Unscarred'),
(13,3,25183,0,0,31,0,3,15339,0,0,0,0,'','Shadow Weakness - target Ossirian the Unscarred');

-- Razorgore: Destroy Egg took the nearest object of any kind, not only a Black Dragon Egg, and every hit counted for the second phase.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=19873;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,19873,0,0,31,0,5,177807,0,0,0,0,'','Destroy Egg - target Black Dragon Egg');

-- Lord Kri and Princess Yauj: Vengeance when Vem dies. The spell needs its two targets, without a condition it would also hit players.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=25790;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,25790,0,0,31,0,3,15511,0,0,0,0,'','Vengeance - target Lord Kri'),
(13,7,25790,0,1,31,0,3,15543,0,0,0,0,'','Vengeance - target Princess Yauj');

-- Anubisath Warder: every warder has Fear or Entangling Roots and Silence or Dust Cloud. Before Silence was always active and only one of the four phases had a second spell.
UPDATE `smart_scripts` SET `event_phase_mask`=3 WHERE `entryorguid`=15311 AND `source_type`=0 AND `id`=1 AND `link`=0;
UPDATE `smart_scripts` SET `event_phase_mask`=12 WHERE `entryorguid`=15311 AND `source_type`=0 AND `id`=2 AND `link`=0;
UPDATE `smart_scripts` SET `event_phase_mask`=10 WHERE `entryorguid`=15311 AND `source_type`=0 AND `id`=3 AND `link`=0;
UPDATE `smart_scripts` SET `event_phase_mask`=5 WHERE `entryorguid`=15311 AND `source_type`=0 AND `id`=4 AND `link`=0;

-- Core Rager: Thrash (3417) is one of his spells but was never applied.
UPDATE `creature_template_addon` SET `auras`='20553 3417' WHERE `entry`=11672;

-- Death Talon Captain: Aura of Flames (22436) is one of his spells but was never applied.
UPDATE `creature_template_addon` SET `auras`='22436' WHERE `entry`=12467;

-- Vekniss Soldier: his frenzy aura (25801) is one of his spells but was never applied.
UPDATE `creature_template_addon` SET `auras`='25801' WHERE `entry`=15229;

-- Qiraji Warrior: Uppercut and Thunderclap are among his spells but were never cast. Timers of Qiraji Gladiator and Gurubashi Berserker, estimate.
DELETE FROM `smart_scripts` WHERE `entryorguid`=15387 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15387,0,2,0,9,0,100,2,0,10,7000,11000,0,11,10966,0,0,0,0,0,2,0,0,0,0,0,0,0,'Qiraji Warrior - Within 0-10 Range - Cast ''Uppercut'' (Normal Dungeon)'),
(15387,0,3,0,0,0,100,2,5000,5000,13000,18000,0,11,15588,0,0,0,0,0,1,0,0,0,0,0,0,0,'Qiraji Warrior - In Combat - Cast ''Thunderclap'' (Normal Dungeon)');

-- Scarshield Spellbinder: Counterspell and Mana Burn are among his spells but were never cast. Timers of Skeletal Archmage and Fiendish Hound, estimate.
DELETE FROM `smart_scripts` WHERE `entryorguid`=9098 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(9098,0,3,0,13,0,100,0,10000,15000,0,0,0,11,15122,0,0,0,0,0,2,0,0,0,0,0,0,0,'Scarshield Spellbinder - Target Casting - Cast ''Counterspell'''),
(9098,0,4,0,0,0,100,0,6000,8000,11000,13000,0,11,15785,0,0,0,0,0,5,30,1,1,0,0,0,0,'Scarshield Spellbinder - In Combat - Cast ''Mana Burn''');

-- Obsidian Destroyer: had no AI. Starts without mana, drains the raid and casts Purge when the mana bar is full (Purge costs 12000 mana, his whole bar), like Obsidian Eradicator and Nullifier. Timers estimate.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15338;
DELETE FROM `smart_scripts` WHERE `entryorguid`=15338 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15338,0,0,0,1,0,100,512,0,0,500,500,0,108,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidian Destroyer - Out of Combat - Set Mana To 0'),
(15338,0,1,0,0,0,100,0,1000,1000,1000,1000,0,11,25755,0,0,0,0,0,5,100,1,1,0,0,0,0,'Obsidian Destroyer - In Combat - Cast ''Drain Mana'''),
(15338,0,2,0,3,0,100,0,99,100,1000,1000,0,11,25756,0,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidian Destroyer - Between 99-100% Mana - Cast ''Purge''');

-- Anubisath Guardian: had no AI. Same abilities as the Anubisath Defender of the Temple, every guardian has one of each pair. Timers of the Defender, estimate.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15355;
DELETE FROM `smart_scripts` WHERE `entryorguid`=15355 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15355,0,0,0,4,0,100,512,0,0,0,0,0,31,1,4,0,0,0,0,1,0,0,0,0,0,0,0,'Anubisath Guardian - On Aggro - Set Phase Random Between 1-4'),
(15355,0,1,0,0,3,100,0,10000,10000,10000,10000,0,11,24340,0,0,0,0,0,6,0,0,0,0,0,0,0,'Anubisath Guardian - In Combat - Cast ''Meteor'' (Phase 1 & 2)'),
(15355,0,2,0,0,12,100,0,10000,10000,20000,20000,0,11,22997,0,0,0,0,0,6,0,0,0,0,0,0,0,'Anubisath Guardian - In Combat - Cast ''Plague'' (Phase 3 & 4)'),
(15355,0,3,0,0,5,100,0,5000,5000,10000,10000,0,11,14297,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anubisath Guardian - In Combat - Cast ''Shadow Storm'' (Phase 1 & 3)'),
(15355,0,4,0,0,10,100,0,5000,5000,10000,10000,0,11,23931,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anubisath Guardian - In Combat - Cast ''Thunderclap'' (Phase 2 & 4)'),
(15355,0,5,0,0,9,100,1,0,0,500,500,0,11,19595,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anubisath Guardian - In Combat - Cast ''Shadow and Frost Reflect'' (Phase 1 & 4) (No Repeat)'),
(15355,0,6,0,0,6,100,1,0,0,500,500,0,11,13022,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anubisath Guardian - In Combat - Cast ''Fire and Arcane Reflect'' (Phase 2 & 3) (No Repeat)'),
(15355,0,7,0,2,3,100,1,0,10,0,0,0,11,8269,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anubisath Guardian - Between 0-10% Health - Cast ''Enrage'' (Phase 1 & 2) (No Repeat)'),
(15355,0,8,0,2,12,100,1,0,10,0,0,0,11,25698,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anubisath Guardian - Between 0-10% Health - Cast ''Explode'' (Phase 3 & 4) (No Repeat)'),
(15355,0,9,0,0,5,34,0,1000,1000,12000,12000,0,12,15538,1,60000,0,0,0,6,0,0,0,0,0,0,0,'Anubisath Guardian - In Combat - Summon Creature ''Anubisath Swarmguard'' (Phase 1 & 3)'),
(15355,0,10,0,0,10,34,0,1000,1000,12000,12000,0,12,15537,1,60000,0,0,0,6,0,0,0,0,0,0,0,'Anubisath Guardian - In Combat - Summon Creature ''Anubisath Warrior'' (Phase 2 & 4)');

-- Vekniss Stinger: had no AI. Charges a random player, and with the stronger charge whoever is hit by the catalyst of a Vekniss Wasp (tooltip), like the Hive'Zara Stinger. Timers estimate.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15235;
DELETE FROM `smart_scripts` WHERE `entryorguid`=15235 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15235,0,0,0,0,0,100,0,5000,8000,10000,15000,0,11,26081,0,0,0,0,0,5,20,1,0,0,0,0,0,'Vekniss Stinger - In Combat - Cast ''Stinger Charge''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=15236 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15236,0,1,0,31,0,100,0,26078,0,5000,5000,0,86,26082,0,19,15235,40,0,7,0,0,0,0,0,0,0,'Vekniss Wasp - On Target Spellhit ''Vekniss Catalyst'' - Cross Cast ''Stinger Charge'' (Vekniss Stinger)');

-- Vekniss Wasp: all wasps put Itch on the tank and refreshed it before its 8 seconds were over, so it almost never turned into the catalyst. Random target and timers of the Hive'Zara Wasp, estimate.
UPDATE `smart_scripts` SET `event_param1`=5000, `event_param2`=8000, `event_param3`=12000, `event_param4`=15000, `target_type`=5, `target_param1`=40 WHERE `entryorguid`=15236 AND `source_type`=0 AND `id`=0 AND `link`=0;

-- Vekniss Soldier: the spawns have their own addon rows, those win over creature_template_addon.
UPDATE `creature_addon` SET `auras`='25801' WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id`=15229) AND (`auras` IS NULL OR `auras`='');

-- Nefarian Tail Lash, Ayamiss' Lash, Captain Xurrem's Shockwave: the weapon drop they trigger only targets its caster, so the creature disarmed itself instead of the players it hit.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (23364,25852,25425);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(23364,'spell_nefarian_tail_lash'),
(25852,'spell_ayamiss_lash'),
(25425,'spell_captain_xurrem_shockwave');

-- Qiraji Mindslayer: Cause Insanity charmed the player who pulled him after half a second, so he lost his only enemy, evaded and started again. Target and first timer of the Qiraji Brainwasher, who uses the same spell.
UPDATE `smart_scripts` SET `event_param1`=5000, `event_param2`=5000, `target_type`=6 WHERE `entryorguid`=15246 AND `source_type`=0 AND `id`=0 AND `link`=0;
