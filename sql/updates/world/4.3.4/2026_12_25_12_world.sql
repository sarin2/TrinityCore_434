-- Creature skills of outdoor elites and bosses: Kalimdor

-- 1. Akma'hat (world boss, Uldum)
-- Shockwave is a cone around the caster with self range: with the victim as target the destination is always "out of range", so it was never cast.
UPDATE `smart_scripts` SET `target_type` = 1, `comment` = 'Akma''hat - Within 0-8 Range - Cast ''Shockwave''' WHERE `entryorguid` = 50063 AND `source_type` = 0 AND `id` = 2 AND `link` = 0;
-- Fury of the Sands makes the "Fury of the Sands" triggers erupt. Without a condition every creature of the map cast the eruption, and the triggers were never summoned.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 94946;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ScriptName`, `Comment`) VALUES
(13, 1, 94946, 0, 0, 31, 0, 3, 51293, 0, 0, '', 'Fury of the Sands - only the Fury of the Sands triggers');
-- The rocks are summoned three seconds before the cast starts (93576, script spell_uldum_fury_of_the_sands_summon). Lead time and number of rocks are an estimate.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 50063 AND `source_type` = 0 AND `id` = 4;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `comment`) VALUES
(50063, 0, 4, 0, 0, 6000, 6000, 22000, 22000, 11, 93576, 2, 1, 'Akma''hat - In Combat - Cast ''Fury of the Sands'' (Summon)');
DELETE FROM `spell_script_names` WHERE `spell_id` = 93576;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (93576, 'spell_uldum_fury_of_the_sands_summon');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 51293;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 51293 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `comment`) VALUES
(51293, 0, 0, 1, 54, 0, 0, 0, 0, 8, 0, 0, 1, 'Fury of the Sands - On Just Summoned - Set Reactstate Passive'),
(51293, 0, 1, 2, 61, 0, 0, 0, 0, 11, 94941, 2, 1, 'Fury of the Sands - On Just Summoned - Cast ''Fury of the Sands'''),
(51293, 0, 2, 0, 61, 0, 0, 0, 0, 41, 20000, 0, 1, 'Fury of the Sands - On Just Summoned - Despawn In 20 Seconds'),
(51293, 0, 3, 0, 8, 94946, 0, 0, 0, 41, 1500, 0, 1, 'Fury of the Sands - On Spellhit ''Fury of the Sands'' - Despawn In 1500 ms');

-- 2. Garrosh Hellscream: Shockwave see above. Berserker Charge shares its cooldown with Whirlwind (15 s after a whirlwind, 5 s after a charge)
-- and was always scheduled 3.5 s after a whirlwind, so it never happened. New timers keep both apart (estimate).
UPDATE `smart_scripts` SET `target_type` = 1 WHERE `entryorguid` = 39605 AND `source_type` = 0 AND `id` = 0 AND `link` = 0;
UPDATE `smart_scripts` SET `event_param3` = 22000, `event_param4` = 22000 WHERE `entryorguid` = 39605 AND `source_type` = 0 AND `id` = 1 AND `link` = 2;
UPDATE `smart_scripts` SET `event_param1` = 26000, `event_param2` = 26000, `event_param3` = 22000, `event_param4` = 22000 WHERE `entryorguid` = 39605 AND `source_type` = 0 AND `id` = 4 AND `link` = 0;

-- 3. More cones with self range that were cast on the victim and always failed with "out of range": they have to be cast on the creature itself.
UPDATE `smart_scripts` SET `target_type` = 1 WHERE `source_type` = 0 AND `link` = 0 AND ((`entryorguid` = 16072 AND `id` = 2) OR (`entryorguid` = 48548 AND `id` = 0) OR (`entryorguid` = 41421 AND `id` = 1)
 OR (`entryorguid` = 45190 AND `id` = 1) OR (`entryorguid` = 47816 AND `id` = 0) OR (`entryorguid` = 48040 AND `id` = 1) OR (`entryorguid` = 51217 AND `id` = 1));

-- 4. Fatal Sting needs a caster below 20% health, on a plain timer it always failed. (The event rounds down, 19 is the highest usable value.)
UPDATE `smart_scripts` SET `event_type` = 2, `event_param1` = 0, `event_param2` = 19, `event_param3` = 17000, `event_param4` = 21000, `comment` = 'Krellack - Between 0-19% Health - Cast ''Fatal Sting''' WHERE `entryorguid` = 14476 AND `source_type` = 0 AND `id` = 0 AND `link` = 0;
UPDATE `smart_scripts` SET `event_type` = 2, `event_param1` = 0, `event_param2` = 19, `event_param3` = 17000, `event_param4` = 21000, `comment` = 'Cassia the Slitherqueen - Between 0-19% Health - Cast ''Fatal Sting''' WHERE `entryorguid` = 45258 AND `source_type` = 0 AND `id` = 2 AND `link` = 0;

-- 5. Rushing Charge on aggro: there is no victim yet when the aggro event runs, the target is the attacker (action invoker).
UPDATE `smart_scripts` SET `target_type` = 7 WHERE `source_type` = 0 AND `link` = 0 AND `event_type` = 4 AND `action_param1` = 6268 AND ((`entryorguid` = 3058 AND `id` = 0) OR (`entryorguid` = 3068 AND `id` = 0) OR (`entryorguid` = 47386 AND `id` = 0) OR (`entryorguid` = 47387 AND `id` = 1));

-- 6. Elder Stormhoof: the linked rows were limited to the phase that had just been left and the third part of the fight used phase 4 while its rows wait for phase 3,
-- so he only used Firebloom. The communes are endless channels, they are ended by the blessing three seconds later (estimate).
UPDATE `smart_scripts` SET `event_phase_mask` = 0 WHERE `entryorguid` = 45410 AND `source_type` = 0 AND `id` IN (5, 6, 11, 12) AND `link` = `id` + 1;
UPDATE `smart_scripts` SET `action_param1` = 3, `comment` = 'Elder Stormhoof - Between 0-50% Health - Set Event Phase 3 (Phase 2) (No Repeat)' WHERE `entryorguid` = 45410 AND `source_type` = 0 AND `id` = 10 AND `link` = 11;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45410 AND `source_type` = 0 AND `id` IN (6, 7, 12, 13);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `comment`) VALUES
(45410, 0, 6, 0, 61, 0, 100, 513, 0, 75, 0, 0, 11, 85695, 1, 1, 'Elder Stormhoof - Between 0-75% Health - Cast ''Commune With Spirits'' (No Repeat)'),
(45410, 0, 7, 0, 0, 2, 100, 513, 3000, 3000, 0, 0, 11, 85709, 1, 1, 'Elder Stormhoof - In Combat - Cast ''Blessed by Fire'' (Phase 2) (No Repeat)'),
(45410, 0, 12, 0, 61, 0, 100, 513, 0, 50, 0, 0, 11, 85707, 1, 1, 'Elder Stormhoof - Between 0-50% Health - Cast ''Commune With Spirits'' (No Repeat)'),
(45410, 0, 13, 0, 0, 4, 100, 513, 3000, 3000, 0, 0, 11, 85711, 1, 1, 'Elder Stormhoof - In Combat - Cast ''Blessed by Air'' (Phase 3) (No Repeat)');
UPDATE `smart_scripts` SET `event_param1` = 4500, `event_param2` = 6000, `comment` = 'Elder Stormhoof - In Combat - Cast ''Chain Lightning'' (Phase 3)' WHERE `entryorguid` = 45410 AND `source_type` = 0 AND `id` = 14 AND `link` = 0;
UPDATE `smart_scripts` SET `event_phase_mask` = 0, `comment` = 'Elder Stormhoof - On Just Died - Say Line 3 (No Repeat)' WHERE `entryorguid` = 45410 AND `source_type` = 0 AND `id` = 15 AND `link` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (85695, 85707);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ScriptName`, `Comment`) VALUES
(13, 1, 85695, 0, 0, 31, 0, 3, 45979, 0, 0, '', 'Commune With Spirits (Fire) - General Purpose Bunny JMF'),
(13, 1, 85707, 0, 0, 31, 0, 3, 45979, 0, 0, '', 'Commune With Spirits (Air) - General Purpose Bunny JMF');

-- 7. Bloodbath, Focused Strikes and Undying Frenzy: the periodic strikes were cast by the creature on itself and always failed. The script of the same skill in the Deadmines sends them to the victim.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (80515, 82616, 83639) AND `ScriptName` = 'spell_deadmines_bloodbath';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(80515, 'spell_deadmines_bloodbath'),
(82616, 'spell_deadmines_bloodbath'),
(83639, 'spell_deadmines_bloodbath');

-- 9. Gnomish Bomber (Azshara): the machine gun hit the bomber itself until it died. It has to shoot at the goblins on the ground.
-- The goblins are targets of quest 25728 and must stay alive, so only goblins above 50% health are shot at (target entries and health limit: estimate).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 78299;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ScriptName`, `Comment`) VALUES
(13, 1, 78299, 0, 0, 31, 0, 3, 35333, 0, 0, '', 'Machine Gun - Goblin Technician'),
(13, 1, 78299, 0, 0, 38, 0, 50, 1, 0, 0, '', 'Machine Gun - Health above 50%'),
(13, 1, 78299, 0, 1, 31, 0, 3, 35204, 0, 0, '', 'Machine Gun - Goblin Harvester'),
(13, 1, 78299, 0, 1, 38, 0, 50, 1, 0, 0, '', 'Machine Gun - Health above 50%');

-- 10. Lord Magmathar: Lordly Immolate burned the caster itself. The client text says that it burns all nearby Whirling Vortexes.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 65214;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ScriptName`, `Comment`) VALUES
(13, 3, 65214, 0, 0, 31, 0, 3, 34322, 0, 0, '', 'Lordly Immolate - Whirling Vortex');

-- 11. Ancient Teldrassil Protector: the thrown rock also hit the protector itself and its allies, only enemies of the caster are valid targets.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 62245;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ScriptName`, `Comment`) VALUES
(13, 3, 62245, 0, 0, 34, 0, 1, 7, 0, 0, '', 'Throw Rock - targets that are hostile to the caster');

-- 12. Cenarius (Hyjal): the Avatar of Cenarius heals nearby allies (client text), it also healed the enemies he fights.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 84708;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ScriptName`, `Comment`) VALUES
(13, 1, 84708, 0, 0, 34, 0, 1, 248, 0, 0, '', 'Avatar of Cenarius - targets that are not hostile to Cenarius');

-- 13. Deviate Slayer: Fatal Bite needs a target below 20% health, the event checked the health of the slayer.
UPDATE `smart_scripts` SET `event_type` = 12, `event_param1` = 0, `event_param2` = 19, `comment` = 'Deviate Slayer - Target Between 0-19% Health - Cast ''Fatal Bite''' WHERE `entryorguid` = 3633 AND `source_type` = 0 AND `id` = 0 AND `link` = 0;

-- 14. Duskstalker: Tendon Rip was limited to a distance of 2-5 yards, a melee fighter stands closer. Other creatures use 0-5.
UPDATE `smart_scripts` SET `event_param1` = 0, `comment` = 'Duskstalker - Within 0-5 Range - Cast ''Tendon Rip''' WHERE `entryorguid` = 14430 AND `source_type` = 0 AND `id` = 0 AND `link` = 0;

-- 15. Vile Terror (Darkshore): the spell cast on death only starts a script, the Vile Sprays never appeared.
DELETE FROM `spell_script_names` WHERE `spell_id` = 63843;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (63843, 'spell_darkshore_summon_vile_spray');

-- 16. Kregg Keelhaul (Tanaris): the slippery area of Slippery Suds never appeared, its missile always failed without an enemy target.
DELETE FROM `spell_script_names` WHERE `spell_id` = 83643;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (83643, 'spell_tanaris_slippery_suds');

-- 17. Obsidian Colossus (Uldum): Sweeping Attack had no effect at all. The direction of the sweep and the width of its slices are an estimate.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (87680, 88102);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(87680, 'spell_uldum_sweeping_attack'),
(88102, 'spell_uldum_sweeping_attack_damage');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 87680;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ScriptName`, `Comment`) VALUES
(13, 1, 87680, 0, 0, 31, 0, 3, 47048, 0, 0, '', 'Sweeping Attack - Temple of Uldum Sensor');

-- 18. Prince Thunderaan (world boss, Silithus) only had melee attacks. Tendrils of Air and Tears of the Wind Seeker are his own spells, the timers are an estimate.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 14435 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 14435 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `comment`) VALUES
(14435, 0, 0, 0, 0, 8000, 11000, 12000, 16000, 11, 23009, 0, 1, 'Prince Thunderaan - In Combat - Cast ''Tendrils of Air'''),
(14435, 0, 1, 0, 0, 5000, 7000, 10000, 14000, 11, 23011, 0, 1, 'Prince Thunderaan - In Combat - Cast ''Tears of the Wind Seeker''');

-- 19. Abyssal Council of Silithus: Baron Kazum uses his spells, the other summoned bosses only had melee attacks although their spells are listed in creature_template.
-- Timers are an estimate, taken from other creatures with the same spell.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (15203, 15204, 15207, 15208, 15220) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (15203, 15204, 15207, 15208, 15220) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `comment`) VALUES
(15203, 0, 0, 0, 0, 8000, 12000, 20000, 25000, 11, 33061, 0, 1, 'Prince Skaldrenox - In Combat - Cast ''Blast Wave'''),
(15203, 0, 1, 0, 0, 4000, 6000, 30000, 45000, 11, 15128, 0, 5, 'Prince Skaldrenox - In Combat - Cast ''Mark of Flames'''),
(15203, 0, 2, 0, 0, 5000, 8000, 12000, 15000, 11, 15284, 0, 2, 'Prince Skaldrenox - In Combat - Cast ''Cleave'''),
(15204, 0, 0, 0, 4, 0, 0, 0, 0, 11, 15507, 2, 1, 'High Marshal Whirlaxis - On Aggro - Cast ''Lightning Shield'''),
(15204, 0, 1, 0, 0, 5000, 8000, 14000, 17000, 11, 15797, 0, 2, 'High Marshal Whirlaxis - In Combat - Cast ''Lightning Breath'''),
(15204, 0, 2, 0, 0, 9000, 14000, 19000, 34000, 11, 25060, 0, 1, 'High Marshal Whirlaxis - In Combat - Cast ''Updraft'''),
(15207, 0, 0, 0, 11, 0, 0, 0, 0, 11, 3417, 2, 1, 'The Duke of Fathoms - On Respawn - Cast ''Thrash'''),
(15207, 0, 1, 0, 0, 3000, 5000, 12000, 15000, 11, 7992, 0, 2, 'The Duke of Fathoms - In Combat - Cast ''Slowing Poison'''),
(15207, 0, 2, 0, 9, 0, 5, 7000, 12000, 11, 16790, 0, 2, 'The Duke of Fathoms - Within 0-5 Range - Cast ''Knockdown'''),
(15207, 0, 3, 0, 0, 7000, 10000, 12000, 18000, 11, 10101, 0, 2, 'The Duke of Fathoms - In Combat - Cast ''Knock Away'''),
(15208, 0, 0, 0, 0, 8000, 8000, 22000, 27000, 11, 6524, 0, 1, 'The Duke of Shards - In Combat - Cast ''Ground Tremor'''),
(15208, 0, 1, 0, 0, 5000, 5000, 13000, 18000, 11, 15588, 0, 1, 'The Duke of Shards - In Combat - Cast ''Thunderclap'''),
(15208, 0, 2, 0, 0, 5000, 7000, 7000, 9000, 11, 13446, 0, 2, 'The Duke of Shards - In Combat - Cast ''Strike'''),
(15220, 0, 0, 0, 0, 8700, 13900, 19300, 34700, 11, 12882, 0, 1, 'The Duke of Zephyrs - In Combat - Cast ''Wing Flap'''),
(15220, 0, 1, 0, 0, 10000, 14000, 20000, 25000, 11, 44417, 0, 5, 'The Duke of Zephyrs - In Combat - Cast ''Lightning Cloud'''),
(15220, 0, 2, 0, 0, 15000, 18000, 25000, 30000, 11, 25189, 0, 5, 'The Duke of Zephyrs - In Combat - Cast ''Enveloping Winds'''),
(15220, 0, 3, 0, 0, 5000, 9000, 15000, 19000, 11, 12549, 0, 2, 'The Duke of Zephyrs - In Combat - Cast ''Forked Lightning''');

-- 20. Rushing Charge (6268) starts at the caster and charges at the enemy target: casting it on itself always fails. On aggro the attacker is only known as invoker.
UPDATE `smart_scripts` SET `target_type` = 7 WHERE `source_type` = 0 AND `event_type` = 4 AND `action_type` = 11 AND `action_param1` = 6268 AND `target_type` = 1 AND
`entryorguid` IN (2972, 3099, 3122, 3123, 3128, 3227, 3234, 3235, 3237, 3275, 3395, 3737, 3816, 4099, 5827, 7459, 8204, 8205, 9524, 12474, 34366, 37083, 37090, 37956, 37961, 39337, 39385, 40193, 41458);
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `source_type` = 0 AND `id` = 0 AND `event_type` = 0 AND `action_type` = 11 AND `action_param1` = 6268 AND `target_type` = 1 AND `entryorguid` IN (4018, 4019);

-- 21. Grimtotem Brute, General Glubgok: Heroic Strike was cast on the creature itself and always failed.
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `source_type` = 0 AND `entryorguid` IN (11912, 41367) AND `id` = 4 AND `action_param1` = 57846;

-- 22. Immolation Trap (78578) is a direct effect on an enemy within 10 yards. Cast on the creature itself it always failed.
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `source_type` = 0 AND `entryorguid` IN (34177, 34419) AND `id` = 3 AND `action_param1` = 78578;
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `source_type` = 0 AND `entryorguid` = 36636 AND `id` = 1 AND `action_param1` = 78578;
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `source_type` = 0 AND `entryorguid` IN (39261, 47479) AND `id` = 2 AND `action_param1` = 78578;

-- 23. Sand Trap (73864) is placed at the enemy target. Cast on the creature itself it always failed.
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `source_type` = 0 AND `entryorguid` = 48041 AND `id` = 2 AND `action_param1` = 73864;
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `source_type` = 0 AND `entryorguid` = 38916 AND `id` = 0 AND `action_param1` = 73864;

-- 24. Razormane Mystic: 26364 is only the damage of Lightning Shield and hit nobody (cast on itself). 324 is the shield.
UPDATE `smart_scripts` SET `action_param1` = 324 WHERE `source_type` = 0 AND `entryorguid` = 3271 AND `id` IN (2, 3) AND `action_param1` = 26364;
UPDATE `smart_scripts` SET `event_param1` = 324 WHERE `source_type` = 0 AND `entryorguid` = 3271 AND `id` = 3 AND `event_type` = 16 AND `event_param1` = 26364;

-- 25. Lord Ro'minate: Mutilate was cast on himself when he spawned and always failed. Timers taken from Murkblood Twin (estimate).
UPDATE `smart_scripts` SET `event_type` = 0, `event_param1` = 8000, `event_param2` = 9000, `event_param3` = 15000, `event_param4` = 16000, `event_flags` = 0, `target_type` = 2,
`comment` = 'Lord Ro\'minate - In Combat - Cast \'Mutilate\'' WHERE `source_type` = 0 AND `entryorguid` = 34934 AND `id` = 2 AND `action_param1` = 32319;

-- 26. Lady Vesthra: the five second cast of Toxic Nova was always interrupted by her own other spells. They wait for each other now.
UPDATE `smart_scripts` SET `action_param2` = 0 WHERE `source_type` = 0 AND `entryorguid` = 35881 AND `id` IN (2, 3, 4, 5) AND `action_type` = 11 AND `action_param2` = 1;

-- 27. Falling Boulder (Mount Hyjal): Burning Stone hit everything within 25 yards, also the boulder itself and the other boulders. They are friends of each other, all other units stay targets.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (75922, 66249);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ScriptName`, `Comment`) VALUES
(13, 1, 75922, 0, 0, 34, 0, 1, 15, 0, 0, '', 'Burning Stone - Target is not friendly to the caster'),
-- 28. Rolling Rock (Stonetalon Mountains): Boulder Smash damages enemies, but the knock back also hit friends.
(13, 2, 66249, 0, 0, 34, 0, 1, 7, 0, 0, '', 'Boulder Smash - Knock back only enemies');

-- 29. Deviate Plainstrider (level 31): cast a dungeon version of Sand Blast (23749 damage) once when it spawned and killed players nearby. Its real spell is unknown, so the row is removed.
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 37091 AND `id` = 0 AND `action_param1` = 80807;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 37091 AND `AIName` = 'SmartAI';

-- 30. Pygmy Thief, Sultan Oogah: Blow Dart hits enemies within 20 yards of the caster, but they stopped moving at its cast range of 40 yards and never hit anybody from there.
UPDATE `smart_scripts` SET `event_type` = 9, `event_param1` = 0, `event_param2` = 20, `event_param3` = 2300, `event_param4` = 3900, `action_param2` = 0
WHERE `source_type` = 0 AND `entryorguid` IN (45205, 48043) AND `id` = 0 AND `action_param1` = 87341;
UPDATE `smart_scripts` SET `comment` = 'Sultan Oogah - Within 0-20 Range - Cast \'Blow Dart\'' WHERE `source_type` = 0 AND `entryorguid` = 45205 AND `id` = 0;
UPDATE `smart_scripts` SET `comment` = 'Pygmy Thief - Within 0-20 Range - Cast \'Blow Dart\'' WHERE `source_type` = 0 AND `entryorguid` = 48043 AND `id` = 0;

-- 31. Thunderhead Hippogryph (Azshara): Thundering Rush (80957) charged forward, but left no lightning behind.
DELETE FROM `spell_script_names` WHERE `spell_id` = 80957;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(80957, 'spell_azshara_thundering_rush');

-- 32. Deviate Crone: her Regrowth (72922) is a version for scenes without any effect. 72932 is the version that heals.
UPDATE `smart_scripts` SET `action_param1` = 72932 WHERE `source_type` = 0 AND `entryorguid` = 38940 AND `id` = 3 AND `action_param1` = 72922;

-- 33. Felblood, Silithid Toxin: "repeated exposure" changes the victim into a demon (77647) or makes it resistant (81227). That never happened (number of applications: estimate).
DELETE FROM `spell_script_names` WHERE `spell_id` IN (80174, 81224);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(80174, 'spell_gen_repeated_exposure'),
(81224, 'spell_gen_repeated_exposure');

-- 34. Dust Devil (Uldum): Devour picks up nearby enemies and damages them. It only started a script, so nothing happened (pause before the next catch: estimate).
DELETE FROM `spell_script_names` WHERE `spell_id` = 89838;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (89838, 'spell_uldum_devour');
