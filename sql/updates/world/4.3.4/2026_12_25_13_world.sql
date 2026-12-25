-- Creature skills of outdoor elites and bosses: Outland

-- Outland and Burning Crusade start zones (map 530): creature skills

-- Culuthas, Alluvion, Okrek, Bash'ir Subprimal: the row that leaves the "out of mana" phase had no phase mask. It fired right after the pull
-- and ended phase 1, so the main nuke (Chain Felfire + Shadowfury, Water Bolt, Fireball, Shadow Bolt) was cast once and never again.
UPDATE `smart_scripts` SET `event_phase_mask`=2 WHERE `source_type`=0 AND `link`=0 AND ((`entryorguid`=20138 AND `id`=10) OR (`entryorguid`=21730 AND `id`=9) OR (`entryorguid`=18685 AND `id`=10) OR (`entryorguid`=23247 AND `id`=9));

-- Baelmon the Hound-Master: Baelmon Channeling (39218) had a target condition for its third effect only, the first two made the cast fail
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=39218;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,39218,0,0,31,0,3,20736,0,0,0,0,'','Baelmon Channeling - target Blade''s Edge - Legion - Invis Bunny');

-- The channel now works, so it has to be interrupted before he walks on (its aura is on the bunny, not on himself)
UPDATE `smart_scripts` SET `action_type`=92, `action_param1`=0, `action_param2`=39218 WHERE `entryorguid` IN (1974702,1974704) AND `source_type`=9 AND `id`=2 AND `link`=0;

-- Summoned Wrath Hound: it has no victim yet when the fight starts, so Charge (22911) had no target
UPDATE `smart_scripts` SET `target_type`=7 WHERE `entryorguid`=21837 AND `source_type`=0 AND `id`=8 AND `link`=0;

-- Overlord Mor'ghor: the dragon cast Ride Vehicle (46598) on itself, so the player never mounted it and the dragon stayed for good
UPDATE `smart_scripts` SET `action_type`=134 WHERE `entryorguid`=2313900 AND `source_type`=9 AND `id`=38 AND `link`=0;

-- Wrathwalker: used the damage spell of the summoned flame wave (33799) and leaped forward itself; Flame Wave (33804) summons the wave
UPDATE `smart_scripts` SET `action_param1`=33804, `target_type`=1 WHERE `entryorguid`=19740 AND `source_type`=0 AND `id`=0 AND `link`=0;

-- Flame Wave (summoned by Vorakem Doomspeaker and the Wrathwalkers): its fire damage scales with the creature level, at level 1 it hit for 3 (level: estimate)
UPDATE `creature_template` SET `minlevel`=65, `maxlevel`=65 WHERE `entry`=19381;

-- Mogor: Revive Self (32343) was scheduled after his death, but the AI of a corpse is not updated, so the second half of the fight
-- (The Ring of Blood: The Final Challenge) never happened. He now falls at 1% health, revives himself once with full health and fights on.
-- Feign death, full heal and the removal of Frenzy replace the real death; the timers are those of the old action list.
DELETE FROM `smart_scripts` WHERE `entryorguid`=18069 AND `source_type`=0 AND `id` IN (5,16);
DELETE FROM `smart_scripts` WHERE `entryorguid`=1806901 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18069,0,5,0,2,0,100,513,0,1,0,0,0,80,1806901,2,0,0,0,0,1,0,0,0,0,0,0,0,'Mogor - Between 0-1% Health - Run Script (No Repeat)'),
(18069,0,16,0,4,0,100,512,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mogor - On Aggro - Set Invincibility Hp 1'),
(1806901,9,0,0,0,0,100,0,0,0,0,0,0,11,58951,2,0,0,0,0,1,0,0,0,0,0,0,0,'Mogor - On Script - Cast ''Permanent Feign Death'''),
(1806901,9,1,0,0,0,100,0,2000,2000,0,0,0,11,32343,2,0,0,0,0,1,0,0,0,0,0,0,0,'Mogor - On Script - Cast ''Revive Self'''),
(1806901,9,2,0,0,0,100,0,1000,1000,0,0,0,28,58951,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mogor - On Script - Remove Aura ''Permanent Feign Death'''),
(1806901,9,3,0,0,0,100,0,0,0,0,0,0,28,28747,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mogor - On Script - Remove Aura ''Frenzy'''),
(1806901,9,4,0,0,0,100,0,0,0,0,0,0,11,17683,2,0,0,0,0,1,0,0,0,0,0,0,0,'Mogor - On Script - Cast ''Full Heal'''),
(1806901,9,5,0,0,0,100,0,0,0,0,0,0,42,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mogor - On Script - Reset Invincibility Hp'),
(1806901,9,6,0,0,0,100,0,1000,1000,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mogor - On Script - Say Line 5'),
(1806901,9,7,0,0,0,100,0,500,500,0,0,0,49,0,0,0,0,0,0,21,35,0,0,0,0,0,0,'Mogor - On Script - Start Attacking');

-- Socrethar: quest boss without any combat skill, his four template spells were never used (timers: estimate)
DELETE FROM `smart_scripts` WHERE `entryorguid`=20132 AND `source_type`=0 AND `id` IN (1,2,3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20132,0,1,0,0,0,100,0,5000,8000,12000,15000,0,11,28448,0,0,0,0,0,1,0,0,0,0,0,0,0,'Socrethar - In Combat - Cast ''Shadow Bolt Volley'''),
(20132,0,2,0,0,0,100,0,4000,7000,7000,11000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,'Socrethar - In Combat - Cast ''Cleave'''),
(20132,0,3,0,0,0,100,0,10000,14000,16000,22000,0,11,37537,0,0,0,0,0,2,0,0,0,0,0,0,0,'Socrethar - In Combat - Cast ''Backlash'''),
(20132,0,4,0,0,0,100,0,15000,20000,30000,35000,0,11,37538,0,0,0,0,0,1,0,0,0,0,0,0,0,'Socrethar - In Combat - Cast ''Anti-Magic Shield''');

-- Negatron: used SmartAI without a single row, his template spells were never cast
-- (timers: estimate, slow enough that the reaver of quest 10248 can win within its five minutes)
DELETE FROM `smart_scripts` WHERE `entryorguid`=19851 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(19851,0,0,0,0,0,100,0,15000,20000,35000,45000,0,11,33919,0,0,0,0,0,1,0,0,0,0,0,0,0,'Negatron - In Combat - Cast ''Earthquake'''),
(19851,0,1,0,0,0,100,0,5000,8000,18000,24000,0,11,34625,0,0,0,0,0,2,0,0,0,0,0,0,0,'Negatron - In Combat - Cast ''Demolish''');

-- You, Robot (10248): the reaver of the controller spell (34630) could not be targeted and Negatron is immune to players, so neither could attack the other
DELETE FROM `spell_script_names` WHERE `spell_id`=34630;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(34630,'spell_netherstorm_scrap_reaver_x6000');

-- Misha: her SmartAI rows only cover the summoned version, the template spells of the elite spawn were never cast (Maul copied from Ferra, rest: estimate)
DELETE FROM `smart_scripts` WHERE `entryorguid`=10204 AND `source_type`=0 AND `id` IN (1,2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10204,0,1,0,0,0,100,0,3000,6000,5000,8000,0,11,17156,0,0,0,0,0,2,0,0,0,0,0,0,0,'Misha - In Combat - Cast ''Maul'''),
(10204,0,2,0,0,0,100,0,1000,3000,30000,35000,0,11,20753,0,0,0,0,0,1,0,0,0,0,0,0,0,'Misha - In Combat - Cast ''Demoralizing Roar'''),
(10204,0,3,0,0,0,100,0,8000,12000,15000,20000,0,11,30761,0,0,0,0,0,2,0,0,0,0,0,0,0,'Misha - In Combat - Cast ''Wide Swipe''');

-- Zuluhed the Whacked: Shadow Bolt from his template was never cast (timer: estimate)
DELETE FROM `smart_scripts` WHERE `entryorguid`=11980 AND `source_type`=0 AND `id`=4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11980,0,4,0,0,0,100,0,4000,7000,8000,12000,0,11,41069,0,0,0,0,0,2,0,0,0,0,0,0,0,'Zuluhed the Whacked - IC - Cast ''Shadow Bolt''');

-- Elder Kuruti: had no combat skill, his four template spells were never cast (shield and heal timers copied from Shalassi Oracle and Bloodmaul Shaman; chain lightning and curse: estimate, slow enough that mana remains for the heal)
DELETE FROM `smart_scripts` WHERE `entryorguid`=18197 AND `source_type`=0 AND `id` IN (1,2,3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18197,0,1,0,1,0,100,0,0,0,60000,60000,0,11,12550,32,0,0,0,0,1,0,0,0,0,0,0,0,'Elder Kuruti - Out of Combat - Cast ''Lightning Shield'''),
(18197,0,2,0,0,0,100,0,8000,11000,22000,26000,0,11,12058,0,0,0,0,0,2,0,0,0,0,0,0,0,'Elder Kuruti - In Combat - Cast ''Chain Lightning'''),
(18197,0,3,0,2,0,100,0,0,49,22000,22000,0,11,11986,0,0,0,0,0,1,0,0,0,0,0,0,0,'Elder Kuruti - Between 0-49% Health - Cast ''Healing Wave'''),
(18197,0,4,0,0,0,100,0,3000,5000,30000,40000,0,11,32056,0,0,0,0,0,2,0,0,0,0,0,0,0,'Elder Kuruti - In Combat - Cast ''Umbrafen Curse''');

-- Mal'druk the Soulrender: Shadowfury from his template was never cast (timer copied from Shadowsworn Enforcer)
DELETE FROM `smart_scripts` WHERE `entryorguid`=20445 AND `source_type`=0 AND `id`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20445,0,2,0,9,0,100,0,0,8,14000,16000,0,11,35373,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mal''druk the Soulrender - Within 0-8 Range - Cast ''Shadowfury''');

-- Chancellor Bloodleaf: Arcane Missiles from his template were never cast. The missile (31743) is cast directly, as Alliance Sorceress does,
-- because the channel (31742) triggers it on the caster himself in this core (timer copied from Alliance Sorceress)
DELETE FROM `smart_scripts` WHERE `entryorguid`=22012 AND `source_type`=0 AND `id`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22012,0,2,0,0,0,100,0,7500,7500,12000,17000,0,11,31743,0,0,0,0,0,2,0,0,0,0,0,0,0,'Chancellor Bloodleaf - In Combat - Cast ''Arcane Missiles''');

-- Ruul the Darkener: cast only the debuff (36073) of Spellbreaker (35871), so the weapon strike of the skill was missing
UPDATE `smart_scripts` SET `action_param1`=35871 WHERE `entryorguid`=21315 AND `source_type`=0 AND `id`=5 AND `link`=0;
