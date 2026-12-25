-- Bastion of Twilight, Blackwing Descent, Throne of the Four Winds and Baradin Hold: texts and trash skills like in the original encounters (belongs to the changes of the scripts of these raids)

-- Bastion of Twilight: closer to the original encounters (pack bl_t1)
-- Emotes of Sinestra's Twilight Whelps when they die, get revived and disintegrate
DELETE FROM `creature_text` WHERE `CreatureID` IN (47265, 48047, 48048, 48049, 48050) AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47265, 0, 0, 'Twilight essence begins to bubble forth from the corpse of the whelp....', 16, 0, 100, 0, 0, 0, 0, 48259, 0, 'Twilight Whelp - SAY_WHELP_DIED'),
(47265, 1, 0, '%s is revived by the commingled essences!', 16, 0, 100, 0, 0, 0, 0, 48260, 0, 'Twilight Whelp - SAY_WHELP_REVIVED'),
(47265, 2, 0, '%s''s corpse disintegrates into frothing twilight essence.', 16, 0, 100, 0, 0, 0, 0, 48261, 0, 'Twilight Whelp - SAY_WHELP_DISINTEGRATED'),
(48047, 0, 0, 'Twilight essence begins to bubble forth from the corpse of the whelp....', 16, 0, 100, 0, 0, 0, 0, 48259, 0, 'Twilight Whelp - SAY_WHELP_DIED'),
(48047, 1, 0, '%s is revived by the commingled essences!', 16, 0, 100, 0, 0, 0, 0, 48260, 0, 'Twilight Whelp - SAY_WHELP_REVIVED'),
(48047, 2, 0, '%s''s corpse disintegrates into frothing twilight essence.', 16, 0, 100, 0, 0, 0, 0, 48261, 0, 'Twilight Whelp - SAY_WHELP_DISINTEGRATED'),
(48048, 0, 0, 'Twilight essence begins to bubble forth from the corpse of the whelp....', 16, 0, 100, 0, 0, 0, 0, 48259, 0, 'Twilight Whelp - SAY_WHELP_DIED'),
(48048, 1, 0, '%s is revived by the commingled essences!', 16, 0, 100, 0, 0, 0, 0, 48260, 0, 'Twilight Whelp - SAY_WHELP_REVIVED'),
(48048, 2, 0, '%s''s corpse disintegrates into frothing twilight essence.', 16, 0, 100, 0, 0, 0, 0, 48261, 0, 'Twilight Whelp - SAY_WHELP_DISINTEGRATED'),
(48049, 0, 0, 'Twilight essence begins to bubble forth from the corpse of the whelp....', 16, 0, 100, 0, 0, 0, 0, 48259, 0, 'Twilight Whelp - SAY_WHELP_DIED'),
(48049, 1, 0, '%s is revived by the commingled essences!', 16, 0, 100, 0, 0, 0, 0, 48260, 0, 'Twilight Whelp - SAY_WHELP_REVIVED'),
(48049, 2, 0, '%s''s corpse disintegrates into frothing twilight essence.', 16, 0, 100, 0, 0, 0, 0, 48261, 0, 'Twilight Whelp - SAY_WHELP_DISINTEGRATED'),
(48050, 0, 0, 'Twilight essence begins to bubble forth from the corpse of the whelp....', 16, 0, 100, 0, 0, 0, 0, 48259, 0, 'Twilight Whelp - SAY_WHELP_DIED'),
(48050, 1, 0, '%s is revived by the commingled essences!', 16, 0, 100, 0, 0, 0, 0, 48260, 0, 'Twilight Whelp - SAY_WHELP_REVIVED'),
(48050, 2, 0, '%s''s corpse disintegrates into frothing twilight essence.', 16, 0, 100, 0, 0, 0, 0, 48261, 0, 'Twilight Whelp - SAY_WHELP_DISINTEGRATED');

-- Cho'gall: two more lines for the Corrupting Adherents and three more for a dead player
DELETE FROM `creature_text` WHERE (`CreatureID` = 43324 AND `GroupID` = 10 AND `ID` IN (4, 5)) OR (`CreatureID` = 43324 AND `GroupID` = 16 AND `ID` IN (7, 8, 9));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(43324, 10, 4, 'Behold the destiny of your fragile world!', 14, 0, 100, 0, 0, 22084, 0, 47862, 3, 'Cho''gall - SAY_SUMMON_CORRUPTING_ADHERENT'),
(43324, 10, 5, '(More. They need more.)', 14, 0, 100, 0, 0, 22087, 0, 47866, 3, 'Cho''gall - SAY_SUMMON_CORRUPTING_ADHERENT'),
(43324, 16, 7, 'Such is your fate.', 14, 0, 100, 0, 0, 22070, 0, 47852, 3, 'Cho''gall - SAY_SLAY'),
(43324, 16, 8, 'Pathetic flesh!', 14, 0, 100, 0, 0, 22071, 0, 47853, 3, 'Cho''gall - SAY_SLAY'),
(43324, 16, 9, 'Embrace your end.', 14, 0, 100, 0, 0, 22073, 0, 47855, 3, 'Cho''gall - SAY_SLAY');

-- Cho'gall in the hall behind Halfus: his first line for the raid
DELETE FROM `creature_text` WHERE `CreatureID`=46965 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(46965,5,0,'You are His chosen ones. (He calls you, He knows you). Born of flesh- (flesh) purified by blood- (blood) destined for immortality!',14,0,100,0,0,22058,0,47496,3,'Cho''gall');

-- Trash of the Bastion of Twilight: abilities which were missing completely. The spells come from the client data, the timings are estimates
-- Violent Gale Storm (87875) of the Wind Breaker is left out: twelve hits on the whole raid within 3 seconds and no source for how often it is used
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45676,45687,45699,45700,45703,46951,46952,47081,47086,47087,47150,47151,47152,47161);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (45676,45687,45699,45700,45703,46951,46952,47081,47086,47087,47150,47151,47152,47161);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47087,0,0,0,0,0,100,0,4000,7000,20000,25000,0,11,88204,0,0,0,0,0,1,0,0,0,0,0,0,0,'Azureborne Destroyer - In Combat - Cast ''Arcane Infused Fists'' (Self)'),
(47087,0,1,0,0,0,100,0,8000,12000,18000,22000,0,11,88178,0,0,0,0,0,2,0,0,0,0,0,0,0,'Azureborne Destroyer - In Combat - Cast ''Stasis Strike'' (Victim)'),
(47086,0,0,0,74,0,100,0,0,80,40,18000,22000,11,88226,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crimsonborne Firestarter - Friendly At 0 - 80% Health - Cast ''Crimson Flames'' (Invoker)'),
(46952,0,0,0,0,0,100,0,0,1000,2500,4000,0,11,87710,64,0,0,0,0,2,0,0,0,0,0,0,0,'Chosen Seer - In Combat - Cast ''Lava Bolt'' (Victim)'),
(46952,0,1,0,0,0,100,0,5000,8000,12000,15000,0,11,87707,0,0,0,0,0,5,40,0,0,0,0,0,0,'Chosen Seer - In Combat - Cast ''Flame Shock'' (Random Hostile)'),
(46951,0,0,0,0,0,100,0,5000,8000,12000,15000,0,11,87704,0,0,0,0,0,2,0,0,0,0,0,0,0,'Chosen Warrior - In Combat - Cast ''Hamstring'' (Victim)'),
(47150,0,0,0,0,0,100,0,6000,9000,15000,20000,0,11,87917,0,0,0,0,0,2,0,0,0,0,0,0,0,'Earth Ravager - In Combat - Cast ''Petrify Skin'' (Victim)'),
(47150,0,1,0,23,0,100,0,88065,1,8000,10000,0,11,87920,0,0,0,0,0,5,0,0,0,0,0,0,0,'Earth Ravager - Has Aura ''Empower Elemental'' - Cast ''Tremors'' (Random Hostile)'),
(47150,0,2,0,23,0,100,0,93359,1,8000,10000,0,11,87920,0,0,0,0,0,5,0,0,0,0,0,0,0,'Earth Ravager - Has Aura ''Empower Elemental'' - Cast ''Tremors'' (Random Hostile)'),
(47081,0,0,0,0,0,100,0,3000,5000,6000,8000,0,11,87898,0,0,0,0,0,2,0,0,0,0,0,0,0,'Elemental Firelord - In Combat - Cast ''Molten Burst'' (Victim)'),
(47081,0,1,0,23,0,100,0,88065,1,25000,30000,0,11,87903,0,0,0,0,0,1,0,0,0,0,0,0,0,'Elemental Firelord - Has Aura ''Empower Elemental'' - Cast ''Volcanic Wrath'' (Self)'),
(47081,0,2,0,23,0,100,0,93359,1,25000,30000,0,11,87903,0,0,0,0,0,1,0,0,0,0,0,0,0,'Elemental Firelord - Has Aura ''Empower Elemental'' - Cast ''Volcanic Wrath'' (Self)'),
(47151,0,0,0,0,0,100,0,4000,7000,9000,12000,0,11,87870,0,0,0,0,0,5,60,0,0,0,0,0,0,'Wind Breaker - In Combat - Cast ''Gale Wind'' (Random Hostile)'),
(47161,0,0,0,0,0,100,0,10000,14000,18000,22000,0,11,88133,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Brute - In Combat - Cast ''Whirling Blades'' (Self)'),
(47152,0,0,0,0,0,100,0,0,1000,2500,4000,0,11,88079,64,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Elementalist - In Combat - Cast ''Frostfire Bolt'' (Victim)'),
(47152,0,1,0,0,0,100,0,6000,9000,25000,30000,0,11,88065,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Elementalist - In Combat - Cast ''Empower Elemental'' (Self)'),
(45700,0,0,0,0,0,100,0,2000,3000,2500,4000,0,11,85544,64,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Portal Shaper - In Combat - Cast ''Shadow Bolt'' (Victim)'),
(45700,0,1,0,0,0,100,0,500,1500,60000,70000,0,11,85529,0,0,0,0,0,19,45685,25,0,0,0,0,0,'Twilight Portal Shaper - In Combat - Cast ''Shape Portal'' (Closest Creature ''Old God Portal'')'),
(45699,0,0,0,0,0,100,0,5000,8000,14000,18000,0,11,85643,0,0,0,0,0,5,100,0,0,0,0,0,0,'Twilight Shadow Mender - In Combat - Cast ''Mind Sear'' (Random Hostile)'),
(45699,0,1,0,0,0,100,0,12000,15000,18000,22000,0,11,85664,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Shadow Mender - In Combat - Cast ''Umbral Flames'' (Self)'),
(45687,0,0,0,0,0,100,0,6000,9000,30000,35000,0,11,85556,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight-Shifter - In Combat - Cast ''Twilight Shift'' (Self)'),
(45676,0,0,0,0,0,100,0,4000,6000,10000,12000,0,11,85482,0,0,0,0,0,1,0,0,0,0,0,0,0,'Faceless Guardian - In Combat - Cast ''Shadow Volley'' (Self)'),
(45676,0,1,0,0,0,100,0,18000,22000,40000,45000,0,11,85412,0,0,0,0,0,1,0,0,0,0,0,0,0,'Faceless Guardian - In Combat - Cast ''Pooled Blood'' (Self)'),
(45703,0,0,0,54,0,100,0,0,0,0,0,0,38,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Faceless Minion - Just Summoned - Set In Combat With Zone');

-- Empower Elemental reaches only the elementals of the packs
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (88065,93359);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,88065,0,0,31,0,3,47081,0,0,0,0,'','Empower Elemental - target Elemental Firelord'),
(13,3,88065,0,1,31,0,3,47150,0,0,0,0,'','Empower Elemental - target Earth Ravager'),
(13,3,88065,0,2,31,0,3,47151,0,0,0,0,'','Empower Elemental - target Wind Breaker'),
(13,3,93359,0,0,31,0,3,47081,0,0,0,0,'','Empower Elemental - target Elemental Firelord'),
(13,3,93359,0,1,31,0,3,47150,0,0,0,0,'','Empower Elemental - target Earth Ravager'),
(13,3,93359,0,2,31,0,3,47151,0,0,0,0,'','Empower Elemental - target Wind Breaker');

-- Crimson Flames, Tremors and Pooled Blood: harmless helper creatures without their damage aura; the flames also have to heal the caster's side
UPDATE `creature_template` SET `unit_flags`=33554432, `AIName`='NullCreatureAI' WHERE `entry` IN (45721,47180,47302);
UPDATE `creature_template` SET `faction`=16 WHERE `entry`=47302;
DELETE FROM `creature_template_addon` WHERE `entry` IN (45721,47180,47302);
INSERT INTO `creature_template_addon` (`entry`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES
(45721,1,0,'85470'),
(47180,1,3,'87932'),
(47302,1,3,'88231');
-- Blackwing Descent: the drakes in front of the last bosses and the drakonids only used melee attacks.
-- Abilities from the known lists of the creatures; the intervals are not documented and estimated from the durations and cooldowns of the spells.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42764,42767,42768,42802,42803,46083,43361) AND `ScriptName`='';

-- Pyrecraw: Flame Buffet, Shadowflame
DELETE FROM `smart_scripts` WHERE `entryorguid`=42764 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42764,0,0,0,0,0,100,0,3000,5000,6000,8000,0,11,80127,0,0,0,0,0,1,0,0,0,0,0,0,0,'Pyrecraw - In Combat - Cast ''Flame Buffet'''),
(42764,0,1,0,0,0,100,0,9000,12000,16000,20000,0,11,79921,0,0,0,0,0,1,0,0,0,0,0,0,0,'Pyrecraw - In Combat - Cast ''Shadowflame''');

-- Ivoroc: Curse of Mending, Shadowflame
DELETE FROM `smart_scripts` WHERE `entryorguid`=42767 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42767,0,0,0,0,0,100,0,4000,6000,11000,15000,0,11,80295,0,0,0,0,0,5,0,0,0,0,0,0,0,'Ivoroc - In Combat - Cast ''Curse of Mending'''),
(42767,0,1,0,0,0,100,0,9000,12000,16000,20000,0,11,79921,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ivoroc - In Combat - Cast ''Shadowflame''');

-- Maimgor: stacking Enrage, and Tail Lash, Shadowflame and Piercing Grip in a row because they share a cooldown
DELETE FROM `smart_scripts` WHERE `entryorguid`=42768 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42768,0,0,0,0,0,100,0,5000,7000,26000,29000,0,80,4276800,1,1,0,0,0,1,0,0,0,0,0,0,0,'Maimgor - In Combat - Run Script'),
(42768,0,1,0,0,0,100,0,10000,12000,18000,22000,0,11,80084,0,0,0,0,0,1,0,0,0,0,0,0,0,'Maimgor - In Combat - Cast ''Enrage''');

-- Maimgor: abilities
DELETE FROM `smart_scripts` WHERE `entryorguid`=4276800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4276800,9,0,0,0,0,100,0,0,0,0,0,0,11,80130,0,0,0,0,0,1,0,0,0,0,0,0,0,'Maimgor - Actionlist - Cast ''Tail Lash'''),
(4276800,9,1,0,0,0,100,0,6000,6000,0,0,0,11,79921,0,0,0,0,0,1,0,0,0,0,0,0,0,'Maimgor - Actionlist - Cast ''Shadowflame'''),
(4276800,9,2,0,0,0,100,0,7000,7000,0,0,0,11,80130,0,0,0,0,0,1,0,0,0,0,0,0,0,'Maimgor - Actionlist - Cast ''Tail Lash'''),
(4276800,9,3,0,0,0,100,0,6000,6000,0,0,0,11,80145,0,0,0,0,0,2,0,0,0,0,0,0,0,'Maimgor - Actionlist - Cast ''Piercing Grip''');

-- Drakonid Slayer: Mortal Strike, Blast Wave, Cleave
DELETE FROM `smart_scripts` WHERE `entryorguid`=42802 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42802,0,0,0,0,0,100,0,4000,6000,8000,11000,0,11,80390,0,0,0,0,0,2,0,0,0,0,0,0,0,'Drakonid Slayer - In Combat - Cast ''Mortal Strike'''),
(42802,0,1,0,0,0,100,0,6000,8000,7000,10000,0,11,80392,0,0,0,0,0,2,0,0,0,0,0,0,0,'Drakonid Slayer - In Combat - Cast ''Cleave'''),
(42802,0,2,0,0,0,100,0,10000,13000,14000,18000,0,11,80391,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drakonid Slayer - In Combat - Cast ''Blast Wave''');

-- Drakeadon Mongrel (42803): Charge and the power of one random dragonflight with its ability (Incinerate of the red one hits only its caster in the client data and is left out)
DELETE FROM `smart_scripts` WHERE `entryorguid`=42803 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42803,0,0,0,4,0,100,0,0,0,0,0,0,30,1,2,3,4,5,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - On Aggro - Set Random Phase 1-5'),
(42803,0,1,0,0,1,100,1,0,0,0,0,0,11,80368,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 1) - Cast ''Brood Power: Red'' (No Repeat)'),
(42803,0,2,0,0,2,100,1,0,0,0,0,0,11,80369,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 2) - Cast ''Brood Power: Green'' (No Repeat)'),
(42803,0,3,0,0,4,100,1,0,0,0,0,0,11,80370,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 3) - Cast ''Brood Power: Black'' (No Repeat)'),
(42803,0,4,0,0,8,100,1,0,0,0,0,0,11,80371,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 4) - Cast ''Brood Power: Blue'' (No Repeat)'),
(42803,0,5,0,0,16,100,1,0,0,0,0,0,11,80372,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 5) - Cast ''Brood Power: Bronze'' (No Repeat)'),
(42803,0,6,0,0,2,100,0,5000,8000,12000,16000,0,11,80345,0,0,0,0,0,2,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 2) - Cast ''Corrosive Acid'''),
(42803,0,7,0,0,4,100,0,5000,8000,30000,35000,0,11,80341,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 3) - Cast ''Ignite Flesh'''),
(42803,0,8,0,0,8,100,0,5000,8000,14000,18000,0,11,80336,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 4) - Cast ''Freeze'''),
(42803,0,9,0,0,16,100,0,5000,8000,12000,16000,0,11,80329,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 5) - Cast ''Time Lapse'''),
(42803,0,10,0,0,0,100,0,9000,12000,15000,20000,0,11,79904,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat - Cast ''Charge''');

-- Drakeadon Mongrel (46083): Charge and the power of one random dragonflight with its ability (Incinerate of the red one hits only its caster in the client data and is left out)
DELETE FROM `smart_scripts` WHERE `entryorguid`=46083 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46083,0,0,0,4,0,100,0,0,0,0,0,0,30,1,2,3,4,5,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - On Aggro - Set Random Phase 1-5'),
(46083,0,1,0,0,1,100,1,0,0,0,0,0,11,80368,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 1) - Cast ''Brood Power: Red'' (No Repeat)'),
(46083,0,2,0,0,2,100,1,0,0,0,0,0,11,80369,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 2) - Cast ''Brood Power: Green'' (No Repeat)'),
(46083,0,3,0,0,4,100,1,0,0,0,0,0,11,80370,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 3) - Cast ''Brood Power: Black'' (No Repeat)'),
(46083,0,4,0,0,8,100,1,0,0,0,0,0,11,80371,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 4) - Cast ''Brood Power: Blue'' (No Repeat)'),
(46083,0,5,0,0,16,100,1,0,0,0,0,0,11,80372,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 5) - Cast ''Brood Power: Bronze'' (No Repeat)'),
(46083,0,6,0,0,2,100,0,5000,8000,12000,16000,0,11,80345,0,0,0,0,0,2,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 2) - Cast ''Corrosive Acid'''),
(46083,0,7,0,0,4,100,0,5000,8000,30000,35000,0,11,80341,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 3) - Cast ''Ignite Flesh'''),
(46083,0,8,0,0,8,100,0,5000,8000,14000,18000,0,11,80336,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 4) - Cast ''Freeze'''),
(46083,0,9,0,0,16,100,0,5000,8000,12000,16000,0,11,80329,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat (Phase 5) - Cast ''Time Lapse'''),
(46083,0,10,0,0,0,100,0,9000,12000,15000,20000,0,11,79904,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drakeadon Mongrel - In Combat - Cast ''Charge''');

-- Golem Sentry: Flash Bomb below a random player
DELETE FROM `smart_scripts` WHERE `entryorguid`=42800 AND `id` IN (2) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42800,0,2,0,0,0,100,0,12000,15000,16000,20000,0,11,81056,0,0,0,0,0,5,0,0,0,0,0,0,0,'Golem Sentry - In Combat - Cast ''Flash Bomb''');

-- Flash Bomb: stands still with its visual and explodes after 3.5 seconds
DELETE FROM `creature_template_addon` WHERE `entry`=43361;
INSERT INTO `creature_template_addon` (`entry`,`waypointPathId`,`cyclicSplinePathId`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`aiAnimKit`,`movementAnimKit`,`meleeAnimKit`,`visibilityDistanceType`,`auras`) VALUES
(43361,0,0,0,0,0,0,1,0,0,0,0,0,0,'81058');

-- Flash Bomb: explosion
DELETE FROM `smart_scripts` WHERE `entryorguid`=43361 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43361,0,0,0,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Flash Bomb - On Just Summoned - Set Reactstate Passive'),
(43361,0,1,0,60,0,100,1,3500,3500,0,0,0,11,81060,2,0,0,0,0,1,0,0,0,0,0,0,0,'Flash Bomb - After 3.5 Seconds - Cast ''Flash Bomb'' (No Repeat)'),
(43361,0,2,0,60,0,100,1,4500,4500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Flash Bomb - After 4.5 Seconds - Despawn (No Repeat)');
-- Occu'thar: raid emote at every cast of Eyes of Occu'thar (broadcast text 51249, translated by broadcast_text_locale)
DELETE FROM `creature_text` WHERE `CreatureID`=52363 AND `GroupID`=0 AND `ID`=0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(52363, 0, 0, '|TInterface\\Icons\\inv_misc_eye_04.blp:20|t%s begins to cast |cFFFF0000|Hspell:96920|h[Eyes of Occu''thar]|h|r!', 41, 0, 100, 0, 0, 0, 0, 51249, 0, 'Occu''thar - Announce Eyes of Occu''thar');

-- Al'Akir: "Winds! Obey my command!" belongs to the hit of Wind Burst, not to Squall Line
UPDATE `creature_text` SET `comment`='Al''Akir - Wind Burst' WHERE `CreatureID`=46753 AND `GroupID`=3 AND `ID`=0;
