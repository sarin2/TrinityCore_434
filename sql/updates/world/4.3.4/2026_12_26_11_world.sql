-- Ulduar
-- 2934, 2936 Nerf Gravity Bombs: the client data requires world state 4170 = 1, nothing knew this state. It belongs to one instance, boss_xt002 sets it with the pull and takes it back when a gravity bomb kills a player
DELETE FROM `world_state` WHERE `ID` = 4170;
INSERT INTO `world_state` (`ID`, `DefaultValue`, `MapIDs`, `AreaIDs`, `ScriptName`, `Comment`) VALUES
(4170, 0, '603', NULL, '', 'Ulduar - XT-002 no gravity bomb casualty');

-- 2913, 2914, 2915, 3056 (10 players) and 2918, 2916, 2917, 3057 (25 players), Orbital Bombardment to Orbit-uary: every kill of Flame Leviathan counted, now the active orbital defenses are checked
-- 2947, 2948 Can't Do That While Stunned: every kill counted, now only the last member of the council without damage from Chain Lightning or Lightning Whirl
-- 2945, 2946 But I'm On Your Side: the first dead member of the council was enough, now the last one
-- 2951, 2952 With Open Arms, 2953, 2954 Disarmed, 2955, 2956 If Looks Could Kill, 2959, 2960 Rubble and Roll: every kill of Kologarn counted
DELETE FROM `achievement_criteria_data` WHERE `criteria_id` IN (10056, 10057, 10058, 10218, 10061, 10059, 10060, 10219, 10090, 10422, 10423, 10091, 10424, 10425, 10088, 10418, 10419, 10089, 10420, 10421, 10285, 10095, 10284, 10722, 10286, 10099, 10290, 10133) AND `type` = 11;
INSERT INTO `achievement_criteria_data` (`criteria_id`, `type`, `value1`, `value2`, `ScriptName`) VALUES
(10056, 11, 0, 0, 'achievement_orbital_bombardment'),
(10057, 11, 0, 0, 'achievement_orbital_devastation'),
(10058, 11, 0, 0, 'achievement_nuked_from_orbit'),
(10218, 11, 0, 0, 'achievement_orbit_uary'),
(10061, 11, 0, 0, 'achievement_orbital_bombardment'),
(10059, 11, 0, 0, 'achievement_orbital_devastation'),
(10060, 11, 0, 0, 'achievement_nuked_from_orbit'),
(10219, 11, 0, 0, 'achievement_orbit_uary'),
(10090, 11, 0, 0, 'achievement_cant_do_that_while_stunned'),
(10422, 11, 0, 0, 'achievement_cant_do_that_while_stunned'),
(10423, 11, 0, 0, 'achievement_cant_do_that_while_stunned'),
(10091, 11, 0, 0, 'achievement_cant_do_that_while_stunned'),
(10424, 11, 0, 0, 'achievement_cant_do_that_while_stunned'),
(10425, 11, 0, 0, 'achievement_cant_do_that_while_stunned'),
(10088, 11, 0, 0, 'achievement_assembly_i_choose_you'),
(10418, 11, 0, 0, 'achievement_assembly_i_choose_you'),
(10419, 11, 0, 0, 'achievement_assembly_i_choose_you'),
(10089, 11, 0, 0, 'achievement_assembly_i_choose_you'),
(10420, 11, 0, 0, 'achievement_assembly_i_choose_you'),
(10421, 11, 0, 0, 'achievement_assembly_i_choose_you'),
(10285, 11, 0, 0, 'achievement_with_open_arms'),
(10095, 11, 0, 0, 'achievement_with_open_arms'),
(10284, 11, 0, 0, 'achievement_disarmed'),
(10722, 11, 0, 0, 'achievement_disarmed'),
(10286, 11, 0, 0, 'achievement_if_looks_could_kill'),
(10099, 11, 0, 0, 'achievement_if_looks_could_kill'),
(10290, 11, 0, 0, 'achievement_rubble_and_roll'),
(10133, 11, 0, 0, 'achievement_rubble_and_roll');

-- 3015, 3016 In His House He Waits Dreaming: one vision completed all three criteria, instance_ulduar knows which vision is shown
DELETE FROM `achievement_criteria_data` WHERE `criteria_id` IN (10321, 10322, 10323, 10324, 10325, 10326) AND `type` = 18;
INSERT INTO `achievement_criteria_data` (`criteria_id`, `type`, `value1`, `value2`, `ScriptName`) VALUES
(10321, 18, 0, 0, ''), -- King Llane, 25 players
(10322, 18, 0, 0, ''), -- Demon Soul, 25 players
(10323, 18, 0, 0, ''), -- Tortured Champion, 25 players
(10324, 18, 0, 0, ''), -- King Llane, 10 players
(10325, 18, 0, 0, ''), -- Demon Soul, 10 players
(10326, 18, 0, 0, ''); -- Tortured Champion, 10 players

-- Spells that decide achievements: damage of Brundir (2947, 2948) and of Kologarn's eyes (2955, 2956)
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_assembly_brundir_lightning_damage', 'spell_kologarn_focused_eyebeam_damage');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(61879, 'spell_assembly_brundir_lightning_damage'), -- Chain Lightning, 10 players
(63479, 'spell_assembly_brundir_lightning_damage'), -- Chain Lightning, 25 players
(61916, 'spell_assembly_brundir_lightning_damage'), -- Lightning Whirl, 10 players
(63482, 'spell_assembly_brundir_lightning_damage'), -- Lightning Whirl, 25 players
(63346, 'spell_kologarn_focused_eyebeam_damage'), -- Focused Eyebeam, 10 players
(63976, 'spell_kologarn_focused_eyebeam_damage'); -- Focused Eyebeam, 25 players

-- 2970 Staying Buffed All Winter (25 players): criteria 10229, 10238 and 10239 require Storm Power 65134, which only the 25 player version 65133 of Storm Cloud gives
DELETE FROM `spelldifficulty_dbc` WHERE `id` = 65123;
INSERT INTO `spelldifficulty_dbc` (`id`, `spellid0`, `spellid1`, `spellid2`, `spellid3`) VALUES
(65123, 65123, 65133, 0, 0);

-- 2888, 2889 (Assembly of Iron), 2890, 2891, 2980 - 2983, 3177 - 3179, 3185 - 3187 (Freya): the kill credit missed dead players and those out of sight.
-- All other kill credits of Ulduar (64985 Thorim, 65184 Algalon, 65387) allow dead targets and ignore the line of sight (AttributesEx2 1 + 4)
UPDATE `spell_dbc` SET `AttributesEx2` = 5 WHERE `Id` IN (65074, 65195);

-- 2148, 2149 (Denyin' the Scion): the client wants the aura 61421 (Ride Vehicle) on the player who strikes the
-- killing blow. With cast_flags 0 the hover disk cast it on itself, so its second effect (dummy aura on the caster)
-- never reached the player. The player casts it now, like for the other vehicles whose aura has an effect on the rider.
UPDATE `npc_spellclick_spells` SET `cast_flags`=1 WHERE `npc_entry` IN (30234, 30248) AND `spell_id`=61421;

-- 4527-4531, 4597, 4604-4607 (Icecrown Citadel, 10 and 25 players) and 4815, 4817 (The Twilight Destroyer): the client
-- data has no difficulty condition here, because normal and heroic count alike. Without a row one kill in either size
-- completed the achievements of both sizes. 4539, 4618 (Once Bitten, Twice Shy) had the same gap.
-- The instance script compares the size of the raid (CheckAchievementCriteriaMeet).
DELETE FROM `achievement_criteria_data` WHERE `type`=18 AND `criteria_id` IN
(12757, 12758, 12759, 12760, 12761, 12762, 12763, 12764, 12770, 12771, 12772, 12773,
 12909, 12945, 12946, 12947, 12948, 12949, 12950, 12951, 12952, 12953, 12954, 12955,
 12780, 13011, 13012, 13013, 13451, 13453);
INSERT INTO `achievement_criteria_data` (`criteria_id`, `type`, `value1`, `value2`, `ScriptName`) VALUES
(12757, 18, 0, 0, ''), -- Valithria Dreamwalker (10)
(12758, 18, 0, 0, ''), -- Sindragosa (10)
(12759, 18, 0, 0, ''), -- Festergut (10)
(12760, 18, 0, 0, ''), -- Rotface (10)
(12761, 18, 0, 0, ''), -- Professor Putricide (10)
(12762, 18, 0, 0, ''), -- Blood Prince Council (10)
(12763, 18, 0, 0, ''), -- Blood-Queen Lana'thel (10)
(12764, 18, 0, 0, ''), -- The Lich King (10)
(12770, 18, 0, 0, ''), -- Lord Marrowgar (10)
(12771, 18, 0, 0, ''), -- Gunship Battle (10)
(12772, 18, 0, 0, ''), -- Deathbringer Saurfang (10)
(12773, 18, 0, 0, ''), -- Lady Deathwhisper (10)
(12909, 18, 0, 0, ''), -- The Lich King (25)
(12945, 18, 0, 0, ''), -- Lord Marrowgar (25)
(12946, 18, 0, 0, ''), -- Deathbringer Saurfang (25)
(12947, 18, 0, 0, ''), -- Gunship Battle (25)
(12948, 18, 0, 0, ''), -- Lady Deathwhisper (25)
(12949, 18, 0, 0, ''), -- Festergut (25)
(12950, 18, 0, 0, ''), -- Rotface (25)
(12951, 18, 0, 0, ''), -- Professor Putricide (25)
(12952, 18, 0, 0, ''), -- Blood Prince Council (25)
(12953, 18, 0, 0, ''), -- Blood-Queen Lana'thel (25)
(12954, 18, 0, 0, ''), -- Valithria Dreamwalker (25)
(12955, 18, 0, 0, ''), -- Sindragosa (25)
(12780, 18, 0, 0, ''), -- Once Bitten, Twice Shy (10), not as a vampire
(13011, 18, 0, 0, ''), -- Once Bitten, Twice Shy (10), as a vampire
(13012, 18, 0, 0, ''), -- Once Bitten, Twice Shy (25), not as a vampire
(13013, 18, 0, 0, ''), -- Once Bitten, Twice Shy (25), as a vampire
(13451, 18, 0, 0, ''), -- Halion (25)
(13453, 18, 0, 0, ''); -- Halion (10)

-- The Traitor King (3816, 25 players): the difficulty row replaced the credit spell of the large raid with the one of the small raid,
-- the kills counted for 3800 instead. The script picks the spell of the raid size itself.
DELETE FROM `spelldifficulty_dbc` WHERE `id`=68186;
