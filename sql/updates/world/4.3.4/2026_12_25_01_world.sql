-- Creatures with skills but without AI

-- Creatures with skills in creature_template (spell1-8) but without any AI: they only used melee attacks.
-- Each of them gets SmartAI for its listed skills. Targets, ranges and health conditions follow the spell data;
-- the original timers are not known: all timers below are an estimate, taken from other creatures that use the same or a comparable skill,
-- unless the comment of a block names another source.

-- Eredar Deathbringer (Arcatraz): Unholy Aura was missing in heroic mode; 38844 is the heroic version, the normal mode keeps 27987
UPDATE `creature_template_addon` SET `auras`='27987' WHERE `entry`=20880;
UPDATE `creature_template_addon` SET `auras`='38844' WHERE `entry`=21594;

-- Circle of Healing (22458) heals "all whelps nearby", Disgruntled (40851) enrages the workers of a Bonechewer Taskmaster:
-- both have an entry target, which needs conditions, otherwise the spells hit every creature in range, players' pets included
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (22458,40851);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,22458,0,0,31,0,3,14022,0,0,0,0,'','Circle of Healing - Effect 0 - Target Corrupted Red Whelp'),
(13,1,22458,0,1,31,0,3,14023,0,0,0,0,'','Circle of Healing - Effect 0 - Target Corrupted Green Whelp'),
(13,1,22458,0,2,31,0,3,14024,0,0,0,0,'','Circle of Healing - Effect 0 - Target Corrupted Blue Whelp'),
(13,1,22458,0,3,31,0,3,14025,0,0,0,0,'','Circle of Healing - Effect 0 - Target Corrupted Bronze Whelp'),
(13,7,40851,0,0,31,0,3,22963,0,0,0,0,'','Disgruntled - Effects 0-2 - Target Bonechewer Worker');

-- Witherheart the Stalker: carries two daggers and lists Dual Wield (30798), but never struck with the off hand
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|0x800 WHERE `entry`=8218;

-- ---------- map 530 ----------
-- Area 52 Big Bruiser: guard like the bruisers of the other goblin towns, had no AI and never threw his Net (estimate: timers of Ratchet Bruiser 3502)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20484 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20484 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20484,0,0,0,9,0,100,0,0,20,9000,12000,0,11,38661,0,0,0,0,0,2,0,0,0,0,0,0,0,'Area 52 Big Bruiser - Within 0-20 Range - Cast ''Net''');

-- Area 52 Bruiser: guard like the bruisers of the other goblin towns, had no AI and never threw his Net (estimate: timers of Ratchet Bruiser 3502)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20485 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20485 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20485,0,0,0,9,0,100,0,0,20,9000,12000,0,11,38661,0,0,0,0,0,2,0,0,0,0,0,0,0,'Area 52 Bruiser - Within 0-20 Range - Cast ''Net''');

-- Lor'themar Theron: had no AI and never used Cleave, Mana Burn, Arcane Shock (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=16802 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=16802 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16802,0,0,0,0,0,100,0,7000,7000,20000,20000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,'Lor''themar Theron - In Combat - Cast ''Cleave'''),
(16802,0,1,0,0,0,100,0,23000,23000,20000,20000,0,11,33385,0,0,0,0,0,5,30,0,1,0,0,0,0,'Lor''themar Theron - In Combat - Cast ''Mana Burn'''),
(16802,0,2,0,0,0,100,0,10000,10000,20000,20000,0,11,59715,0,0,0,0,0,2,0,0,0,0,0,0,0,'Lor''themar Theron - In Combat - Cast ''Arcane Shock''');

-- Prophet Velen: had no AI and never used Staff Strike, Holy Blast, Holy Nova, Holy Smite (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=17468 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=17468 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(17468,0,0,0,0,0,100,0,7000,7000,20000,20000,0,11,33542,0,0,0,0,0,2,0,0,0,0,0,0,0,'Prophet Velen - In Combat - Cast ''Staff Strike'''),
(17468,0,1,0,0,0,100,0,13000,13000,20000,20000,0,11,59700,0,0,0,0,0,2,0,0,0,0,0,0,0,'Prophet Velen - In Combat - Cast ''Holy Blast'''),
(17468,0,2,0,0,0,100,0,23000,23000,20000,20000,0,11,59701,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prophet Velen - In Combat - Cast ''Holy Nova'''),
(17468,0,3,0,0,0,100,0,10000,10000,20000,20000,0,11,59703,0,0,0,0,0,2,0,0,0,0,0,0,0,'Prophet Velen - In Combat - Cast ''Holy Smite''');

-- Adyen the Lightwarden: had no AI and never used Hammer of Justice, Holy Light, Crusader Strike (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18537 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18537 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18537,0,0,0,0,0,100,0,7000,11000,15000,20000,0,11,13005,0,0,0,0,0,2,0,0,0,0,0,0,0,'Adyen the Lightwarden - In Combat - Cast ''Hammer of Justice'''),
(18537,0,1,0,2,0,100,0,0,40,15000,20000,0,11,13952,0,0,0,0,0,1,0,0,0,0,0,0,0,'Adyen the Lightwarden - Between 0-40% Health - Cast ''Holy Light'''),
(18537,0,2,0,0,0,100,0,5000,8000,12000,15000,0,11,14518,0,0,0,0,0,2,0,0,0,0,0,0,0,'Adyen the Lightwarden - In Combat - Cast ''Crusader Strike''');

-- Marticar: had no AI and never used Magnetic Pull, Forked Lightning Tether (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18680 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18680 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18680,0,0,0,9,0,100,0,8,40,15000,20000,0,11,32039,0,0,0,0,0,2,0,0,0,0,0,0,0,'Marticar - Within 8-40 Range - Cast ''Magnetic Pull'''),
(18680,0,1,0,0,0,100,0,4000,7000,10000,14000,0,11,35493,0,0,0,0,0,2,0,0,0,0,0,0,0,'Marticar - In Combat - Cast ''Forked Lightning Tether''');

-- Coilfang Emissary: had no AI and never used Frost Nova, Water Spout, Frostbolt, Arcane Explosion (estimate: timers); the listed 36990 and 46457 are level-70 raid versions of the last two, 20297 and 33860 (from AzerothCore) grow with the level
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18681 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18681 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18681,0,0,0,0,0,100,0,0,0,3400,4800,0,11,20297,64,0,0,0,0,2,0,0,0,0,0,0,0,'Coilfang Emissary - In Combat - Cast ''Frostbolt'''),
(18681,0,1,0,9,0,100,0,0,8,15000,25000,0,11,11831,0,0,0,0,0,1,0,0,0,0,0,0,0,'Coilfang Emissary - Within 0-8 Range - Cast ''Frost Nova'''),
(18681,0,2,0,0,0,100,0,7000,8000,14000,17000,0,11,39207,0,0,0,0,0,2,0,0,0,0,0,0,0,'Coilfang Emissary - In Combat - Cast ''Water Spout'''),
(18681,0,3,0,9,0,100,0,0,10,8000,15000,0,11,33860,0,0,0,0,0,1,0,0,0,0,0,0,0,'Coilfang Emissary - Within 0-10 Range - Cast ''Arcane Explosion''');

-- Bog Lurker: had no AI and never used Fungal Regrowth, War Stomp (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18682 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18682 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18682,0,0,0,2,0,100,0,0,75,25000,30000,0,11,34163,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bog Lurker - Between 0-75% Health - Cast ''Fungal Regrowth'''),
(18682,0,1,0,0,0,100,0,9000,12000,18000,22000,0,11,35238,0,0,0,0,0,2,0,0,0,0,0,0,0,'Bog Lurker - In Combat - Cast ''War Stomp''');

-- Voidhunter Yar: had no AI and never used Shadow Bolt, Fel Shackles and the bolts of the other schools (estimate: timers). From AzerothCore: he adapts to the school of the last spell that hit him,
-- takes 75% less damage of it and answers with a bolt of the same school; the listed 36990 (Frostbolt) and 40633 (Fel Fireball) are level-70 raid versions. The spell group keeps only the last reduction
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18683 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18683 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18683,0,0,0,4,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - On Aggro - Set Event Phase 1'),
(18683,0,1,2,8,125,100,0,0,2,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - On Hit By Holy Spell - Set Event Phase 2'),
(18683,0,2,0,61,0,100,0,0,0,0,0,0,11,34336,2,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - Linked With Previous Event - Cast ''Damage Reduction: Holy'''),
(18683,0,3,4,8,123,100,0,0,4,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - On Hit By Fire Spell - Set Event Phase 3'),
(18683,0,4,0,61,0,100,0,0,0,0,0,0,11,34333,2,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - Linked With Previous Event - Cast ''Damage Reduction: Fire'''),
(18683,0,5,6,8,119,100,0,0,8,0,0,0,22,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - On Hit By Nature Spell - Set Event Phase 4'),
(18683,0,6,0,61,0,100,0,0,0,0,0,0,11,34335,2,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - Linked With Previous Event - Cast ''Damage Reduction: Nature'''),
(18683,0,7,8,8,111,100,0,0,16,0,0,0,22,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - On Hit By Frost Spell - Set Event Phase 5'),
(18683,0,8,0,61,0,100,0,0,0,0,0,0,11,34334,2,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - Linked With Previous Event - Cast ''Damage Reduction: Frost'''),
(18683,0,9,10,8,95,100,0,0,32,0,0,0,22,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - On Hit By Shadow Spell - Set Event Phase 6'),
(18683,0,10,0,61,0,100,0,0,0,0,0,0,11,34338,2,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - Linked With Previous Event - Cast ''Damage Reduction: Shadow'''),
(18683,0,11,12,8,63,100,0,0,64,0,0,0,22,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - On Hit By Arcane Spell - Set Event Phase 7'),
(18683,0,12,0,61,0,100,0,0,0,0,0,0,11,34331,2,0,0,0,0,1,0,0,0,0,0,0,0,'Voidhunter Yar - Linked With Previous Event - Cast ''Damage Reduction: Arcane'''),
(18683,0,13,0,0,33,100,0,0,1000,3400,4700,0,11,12471,64,0,0,0,0,2,0,0,0,0,0,0,0,'Voidhunter Yar - In Combat - Cast ''Shadow Bolt'' (Phase 1 & 6)'),
(18683,0,14,0,0,2,100,0,0,1000,3400,4700,0,11,15498,64,0,0,0,0,2,0,0,0,0,0,0,0,'Voidhunter Yar - In Combat - Cast ''Holy Smite'' (Phase 2)'),
(18683,0,15,0,0,4,100,0,0,1000,3400,4700,0,11,14034,64,0,0,0,0,2,0,0,0,0,0,0,0,'Voidhunter Yar - In Combat - Cast ''Fireball'' (Phase 3)'),
(18683,0,16,0,0,8,100,0,0,1000,3400,4700,0,11,12167,64,0,0,0,0,2,0,0,0,0,0,0,0,'Voidhunter Yar - In Combat - Cast ''Lightning Bolt'' (Phase 4)'),
(18683,0,17,0,0,16,100,0,0,1000,3400,4700,0,11,15497,64,0,0,0,0,2,0,0,0,0,0,0,0,'Voidhunter Yar - In Combat - Cast ''Frostbolt'' (Phase 5)'),
(18683,0,18,0,0,64,100,0,0,1000,1500,2500,0,11,38204,64,0,0,0,0,2,0,0,0,0,0,0,0,'Voidhunter Yar - In Combat - Cast ''Arcane Bolt'' (Phase 7)'),
(18683,0,19,0,0,0,100,0,8000,12000,20000,25000,0,11,38051,0,0,0,0,0,2,0,0,0,0,0,0,0,'Voidhunter Yar - In Combat - Cast ''Fel Shackles''');
DELETE FROM `spell_group` WHERE `id`=1160 AND `spell_id` IN (34331,34333,34334,34335,34336,34338);
INSERT INTO `spell_group` (`id`,`spell_id`) VALUES
(1160,34331),
(1160,34333),
(1160,34334),
(1160,34335),
(1160,34336),
(1160,34338);
DELETE FROM `spell_group_stack_rules` WHERE `group_id`=1160;
INSERT INTO `spell_group_stack_rules` (`group_id`,`stack_rule`) VALUES (1160,1);

-- Doomsayer Jurim: had no AI and never used Shadow Bolt, Curse of Weakness, Fear, Corruption (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18686 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18686 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18686,0,0,0,0,0,100,0,0,0,3400,4700,0,11,12471,64,0,0,0,0,2,0,0,0,0,0,0,0,'Doomsayer Jurim - In Combat - Cast ''Shadow Bolt'''),
(18686,0,1,0,0,0,100,0,4000,5000,25000,30000,0,11,12493,0,0,0,0,0,2,0,0,0,0,0,0,0,'Doomsayer Jurim - In Combat - Cast ''Curse of Weakness'''),
(18686,0,2,0,0,0,100,0,10000,15000,20000,25000,0,11,39210,0,0,0,0,0,2,0,0,0,0,0,0,0,'Doomsayer Jurim - In Combat - Cast ''Fear'''),
(18686,0,3,0,9,0,100,0,0,30,16500,18000,0,11,39212,0,0,0,0,0,2,0,0,0,0,0,0,0,'Doomsayer Jurim - Within 0-30 Range - Cast ''Corruption''');

-- Crippler: had no AI and never used Debilitating Strike, Bone Armor, Pierce Armor (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18689 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18689 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18689,0,0,0,0,0,100,0,3000,5000,8000,10000,0,11,38621,0,0,0,0,0,2,0,0,0,0,0,0,0,'Crippler - In Combat - Cast ''Debilitating Strike'''),
(18689,0,1,0,0,0,100,0,1000,3000,60000,65000,0,11,38882,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crippler - In Combat - Cast ''Bone Armor'''),
(18689,0,2,0,0,0,100,0,2000,3000,12000,14500,0,11,39214,0,0,0,0,0,2,0,0,0,0,0,0,0,'Crippler - In Combat - Cast ''Pierce Armor''');

-- Morcrush: had no AI and never used War Stomp (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18690 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18690 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18690,0,0,0,0,0,100,0,9000,12000,18000,22000,0,11,35238,0,0,0,0,0,2,0,0,0,0,0,0,0,'Morcrush - In Combat - Cast ''War Stomp''');

-- Hemathion: had no AI and never used Flame Breath, Terrifying Roar, Devour (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18692 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18692 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18692,0,0,0,0,0,100,0,3000,9000,8000,12000,0,11,9573,0,0,0,0,0,2,0,0,0,0,0,0,0,'Hemathion - In Combat - Cast ''Flame Breath'''),
(18692,0,1,0,0,0,100,0,10000,10000,18000,24000,0,11,14100,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hemathion - In Combat - Cast ''Terrifying Roar'''),
(18692,0,2,0,12,0,100,0,0,20,8000,12000,0,11,38895,0,0,0,0,0,2,0,0,0,0,0,0,0,'Hemathion - Target Between 0-20% Health - Cast ''Devour''');

-- Speaker Mar'grom: had no AI and never used Fireball, Scorch, Frostbolt, Fire Ward (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18693 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18693 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18693,0,0,0,0,0,100,0,0,0,3400,4700,0,11,12466,64,0,0,0,0,2,0,0,0,0,0,0,0,'Speaker Mar''grom - In Combat - Cast ''Fireball'''),
(18693,0,1,0,0,0,100,0,5000,7000,10000,13000,0,11,15241,0,0,0,0,0,2,0,0,0,0,0,0,0,'Speaker Mar''grom - In Combat - Cast ''Scorch'''),
(18693,0,2,0,0,0,100,0,9000,12000,14000,18000,0,11,15497,0,0,0,0,0,2,0,0,0,0,0,0,0,'Speaker Mar''grom - In Combat - Cast ''Frostbolt'''),
(18693,0,3,0,0,0,100,0,1000,3000,30000,35000,0,11,37844,0,0,0,0,0,1,0,0,0,0,0,0,0,'Speaker Mar''grom - In Combat - Cast ''Fire Ward''');

-- Collidus the Warp-Watcher: had no AI and never used Blink, Psychic Scream, Focused Bursts (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18694 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18694 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18694,0,0,0,9,0,100,0,0,5,16000,21000,0,11,14514,0,0,0,0,0,1,0,0,0,0,0,0,0,'Collidus the Warp-Watcher - Within 0-5 Range - Cast ''Blink'''),
(18694,0,1,0,0,0,100,0,9000,12000,18000,25000,0,11,34322,0,0,0,0,0,1,0,0,0,0,0,0,0,'Collidus the Warp-Watcher - In Combat - Cast ''Psychic Scream'''),
(18694,0,2,0,0,0,100,0,5000,10000,15000,20000,0,11,36414,0,0,0,0,0,2,0,0,0,0,0,0,0,'Collidus the Warp-Watcher - In Combat - Cast ''Focused Bursts''');

-- Kraator: had no AI and never used Conflagration (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18696 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18696 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18696,0,0,0,0,0,100,0,7000,9000,17000,22000,0,11,39293,0,0,0,0,0,5,30,0,0,0,0,0,0,'Kraator - In Combat - Cast ''Conflagration''');

-- Tagar Spinebreaker: had no AI and never used Spine Break, Whirlwind Knockback (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=19443 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=19443 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(19443,0,0,0,0,0,100,0,9000,14000,16000,20000,0,11,34108,0,0,0,0,0,2,0,0,0,0,0,0,0,'Tagar Spinebreaker - In Combat - Cast ''Spine Break'''),
(19443,0,1,0,9,0,100,0,0,8,11000,14000,0,11,34109,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tagar Spinebreaker - Within 0-8 Range - Cast ''Whirlwind Knockback''');

-- Son of Corok: had no AI and never used Stomp (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=19824 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=19824 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(19824,0,0,0,0,0,100,0,5000,8000,10000,12500,0,11,12612,0,0,0,0,0,1,0,0,0,0,0,0,0,'Son of Corok - In Combat - Cast ''Stomp''');

-- Forgemaster Morug: had no AI and never used Acid Spray, Saw Blade (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20800 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20800 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20800,0,0,0,9,0,100,0,0,5,14000,18000,0,11,34261,0,0,0,0,0,2,0,0,0,0,0,0,0,'Forgemaster Morug - Within 0-5 Range - Cast ''Acid Spray'''),
(20800,0,1,0,9,0,100,0,0,45,8000,14000,0,11,36228,0,0,0,0,0,2,0,0,0,0,0,0,0,'Forgemaster Morug - Within 0-45 Range - Cast ''Saw Blade''');

-- Silroth: had no AI and never used Felforge Flames, Chemical Flames (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20801 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20801 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20801,0,0,0,9,0,100,0,0,5,9000,12000,0,11,36252,0,0,0,0,0,2,0,0,0,0,0,0,0,'Silroth - Within 0-5 Range - Cast ''Felforge Flames'''),
(20801,0,1,0,0,0,100,0,4000,5000,15000,17000,0,11,36253,0,0,0,0,0,2,0,0,0,0,0,0,0,'Silroth - In Combat - Cast ''Chemical Flames''');

-- Theras: had no AI and never used Spell Reflection, Spellbreaker, Mana Burn (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=21168 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=21168 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(21168,0,0,0,0,0,100,0,25000,25000,25000,25000,0,11,23920,2,0,0,0,0,1,0,0,0,0,0,0,0,'Theras - In Combat - Cast ''Spell Reflection'''),
(21168,0,1,0,0,0,100,0,6000,9000,15000,20000,0,11,35871,0,0,0,0,0,2,0,0,0,0,0,0,0,'Theras - In Combat - Cast ''Spellbreaker'''),
(21168,0,2,0,0,0,100,0,4000,4500,12000,13000,0,11,39262,0,0,0,0,0,5,30,0,1,0,0,0,0,'Theras - In Combat - Cast ''Mana Burn''');

-- Varedis: had no AI and never used Evasion, Curse of Flames, Mana Burn (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=21178 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=21178 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(21178,0,0,0,2,0,100,0,0,30,30000,30000,0,11,37683,0,0,0,0,0,1,0,0,0,0,0,0,0,'Varedis - Between 0-30% Health - Cast ''Evasion'''),
(21178,0,1,0,0,0,100,0,2000,4000,40000,45000,0,11,38010,0,0,0,0,0,2,0,0,0,0,0,0,0,'Varedis - In Combat - Cast ''Curse of Flames'''),
(21178,0,2,0,0,0,100,0,4000,4500,12000,13000,0,11,39262,0,0,0,0,0,5,30,0,1,0,0,0,0,'Varedis - In Combat - Cast ''Mana Burn''');

-- Raven's Wood Stonebark: had no AI and never used Stomp, Wild Regeneration, Entangling Roots (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=21325 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=21325 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(21325,0,0,0,0,0,100,0,5000,8000,10000,12500,0,11,12612,0,0,0,0,0,1,0,0,0,0,0,0,0,'Raven''s Wood Stonebark - In Combat - Cast ''Stomp'''),
(21325,0,1,0,2,0,100,0,0,40,19000,26000,0,11,37709,0,0,0,0,0,1,0,0,0,0,0,0,0,'Raven''s Wood Stonebark - Between 0-40% Health - Cast ''Wild Regeneration'''),
(21325,0,2,0,0,0,100,0,4000,4000,12000,15000,0,11,37823,0,0,0,0,0,2,0,0,0,0,0,0,0,'Raven''s Wood Stonebark - In Combat - Cast ''Entangling Roots''');

-- Bladespire Sober Defender: had no AI and never used Cleave (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=21975 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=21975 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(21975,0,0,0,0,0,100,0,5000,8000,12000,15000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,'Bladespire Sober Defender - In Combat - Cast ''Cleave''');

-- Val'zareq the Conqueror: had no AI and never used Shoot (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=21979 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=21979 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(21979,0,0,0,9,0,100,0,5,30,2300,3900,0,11,38094,0,0,0,0,0,2,0,0,0,0,0,0,0,'Val''zareq the Conqueror - Within 5-30 Range - Cast ''Shoot''');

-- Corok the Mighty: had no AI and never used Stomp, Trample (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=22011 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=22011 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22011,0,0,0,0,0,100,0,5000,8000,10000,12500,0,11,12612,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corok the Mighty - In Combat - Cast ''Stomp'''),
(22011,0,1,0,0,0,100,0,8000,8000,14000,19000,0,11,15550,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corok the Mighty - In Combat - Cast ''Trample''');

-- Fenissa the Assassin: had no AI and never used Gouge, Sinister Strike (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=22060 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=22060 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22060,0,0,0,0,0,100,0,7000,9000,22000,25000,0,11,12540,0,0,0,0,0,2,0,0,0,0,0,0,0,'Fenissa the Assassin - In Combat - Cast ''Gouge'''),
(22060,0,1,0,0,0,100,0,3000,5000,8000,10000,0,11,19472,0,0,0,0,0,2,0,0,0,0,0,0,0,'Fenissa the Assassin - In Combat - Cast ''Sinister Strike''');

-- Reth'hedron the Subduer: had no AI and never used Shadow Bolt, Cripple, Shadow Bolt Volley (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=22357 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=22357 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22357,0,0,0,0,0,100,0,0,0,3400,4700,0,11,41280,64,0,0,0,0,2,0,0,0,0,0,0,0,'Reth''hedron the Subduer - In Combat - Cast ''Shadow Bolt'''),
(22357,0,1,0,0,0,100,0,7000,11000,21000,25000,0,11,41281,0,0,0,0,0,2,0,0,0,0,0,0,0,'Reth''hedron the Subduer - In Combat - Cast ''Cripple'''),
(22357,0,2,0,0,0,100,0,10000,13000,16000,20000,0,11,41282,0,0,0,0,0,1,0,0,0,0,0,0,0,'Reth''hedron the Subduer - In Combat - Cast ''Shadow Bolt Volley''');

-- Barash the Den Mother: had no AI and never used Rend, Thrash, Rock Shell, Bellowing Roar (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23269 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=23269 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23269,0,0,0,0,0,100,0,8000,8000,20000,20000,0,11,13443,0,0,0,0,0,2,0,0,0,0,0,0,0,'Barash the Den Mother - In Combat - Cast ''Rend'''),
(23269,0,1,0,25,0,100,0,0,0,0,0,0,11,32732,0,0,0,0,0,1,0,0,0,0,0,0,0,'Barash the Den Mother - On Reset - Cast ''Thrash'''),
(23269,0,2,0,2,0,100,0,0,40,25000,30000,0,11,33810,0,0,0,0,0,1,0,0,0,0,0,0,0,'Barash the Den Mother - Between 0-40% Health - Cast ''Rock Shell'''),
(23269,0,3,0,0,0,100,0,12000,12000,27000,33000,0,11,40636,0,0,0,0,0,1,0,0,0,0,0,0,0,'Barash the Den Mother - In Combat - Cast ''Bellowing Roar''');

-- Commander Arcus: had no AI and never used Aimed Shot, Shoot, Multi-Shot (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23452 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=23452 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23452,0,0,0,0,0,100,0,5000,5000,18000,18000,0,11,38370,0,0,0,0,0,2,0,0,0,0,0,0,0,'Commander Arcus - In Combat - Cast ''Aimed Shot'''),
(23452,0,1,0,0,0,100,0,0,0,2300,3900,0,11,41440,64,0,0,0,0,2,0,0,0,0,0,0,0,'Commander Arcus - In Combat - Cast ''Shoot'''),
(23452,0,2,0,0,0,100,0,6000,9000,27000,28000,0,11,41448,0,0,0,0,0,2,0,0,0,0,0,0,0,'Commander Arcus - In Combat - Cast ''Multi-Shot''');

-- ---------- map 571 ----------
-- Harbinger of Horror: had no AI and never used Lich Slap (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=32278 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=32278 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(32278,0,0,0,9,0,100,0,0,4,6000,9000,0,11,60924,0,0,0,0,0,2,0,0,0,0,0,0,0,'Harbinger of Horror - Within 0-4 Range - Cast ''Lich Slap''');

-- ---------- map 0 ----------
-- Barricade: had no AI and never used Fireball (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2749 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=2749 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2749,0,0,0,0,0,100,0,3000,3000,6000,9000,0,11,24611,0,0,0,0,0,2,0,0,0,0,0,0,0,'Barricade - In Combat - Cast ''Fireball''');

-- Witherheart the Stalker: had no AI and never used Backstab (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8218 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8218 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8218,0,0,0,67,0,100,0,3900,6900,0,0,0,11,37685,0,0,0,0,0,2,0,0,0,0,0,0,0,'Witherheart the Stalker - On Behind Target - Cast ''Backstab''');

-- King Varian Wrynn: had no AI and never used Whirlwind, Heroic Leap (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=29611 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=29611 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(29611,0,0,0,0,0,100,0,10000,10000,20000,20000,0,11,41056,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn - In Combat - Cast ''Whirlwind'''),
(29611,0,1,0,9,0,100,0,8,25,45000,50000,0,11,59688,0,0,0,0,0,2,0,0,0,0,0,0,0,'King Varian Wrynn - Within 8-25 Range - Cast ''Heroic Leap''');

-- ---------- map 1 ----------
-- Tyrande Whisperwind: had no AI and never used Starfall, Searing Arrow, Moonfire, Cleave (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=7999 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=7999 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(7999,0,0,0,0,0,100,0,23000,23000,45000,45000,0,11,20687,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tyrande Whisperwind - In Combat - Cast ''Starfall'''),
(7999,0,1,0,0,0,100,0,5000,5000,8000,8000,0,11,20688,0,0,0,0,0,2,0,0,0,0,0,0,0,'Tyrande Whisperwind - In Combat - Cast ''Searing Arrow'''),
(7999,0,2,0,0,0,100,0,10000,10000,20000,20000,0,11,20690,0,0,0,0,0,2,0,0,0,0,0,0,0,'Tyrande Whisperwind - In Combat - Cast ''Moonfire'''),
(7999,0,3,0,0,0,100,0,7000,7000,20000,20000,0,11,20691,0,0,0,0,0,2,0,0,0,0,0,0,0,'Tyrande Whisperwind - In Combat - Cast ''Cleave''');

-- Chronalis: had no AI and never used Arcane Bolt, Sand Breath, Cleave (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8197 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8197 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8197,0,0,0,0,0,100,0,7000,9000,7000,9000,0,11,13748,0,0,0,0,0,2,0,0,0,0,0,0,0,'Chronalis - In Combat - Cast ''Arcane Bolt'''),
(8197,0,1,0,0,0,100,0,5000,6000,12000,15000,0,11,20717,0,0,0,0,0,2,0,0,0,0,0,0,0,'Chronalis - In Combat - Cast ''Sand Breath'''),
(8197,0,2,0,0,0,100,0,5000,8000,12000,15000,0,11,40504,0,0,0,0,0,2,0,0,0,0,0,0,0,'Chronalis - In Combat - Cast ''Cleave''');

-- Tick: had no AI and never used Sand Breath, Arcane Explosion (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8198 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8198 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8198,0,0,0,0,0,100,0,5000,6000,12000,15000,0,11,20717,0,0,0,0,0,2,0,0,0,0,0,0,0,'Tick - In Combat - Cast ''Sand Breath'''),
(8198,0,1,0,9,0,100,0,0,8,19000,27000,0,11,21073,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tick - Within 0-8 Range - Cast ''Arcane Explosion''');

-- Scalebeard: had no AI and never used Fatal Bite (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=13896 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=13896 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(13896,0,0,0,12,0,100,0,0,20,9000,13000,0,11,7938,0,0,0,0,0,2,0,0,0,0,0,0,0,'Scalebeard - Target Between 0-20% Health - Cast ''Fatal Bite''');

-- Zora: had no AI and never used Poison Bolt (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14474 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=14474 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14474,0,0,0,0,0,100,0,2000,3000,9000,12000,0,11,21067,0,0,0,0,0,2,0,0,0,0,0,0,0,'Zora - In Combat - Cast ''Poison Bolt''');

-- Captain Shatterskull: had no AI and never used Intimidating Shout, Cleave, Whirlwind (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14781 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=14781 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14781,0,0,0,0,0,100,0,12000,13000,120000,125000,0,11,5246,0,0,0,0,0,2,0,0,0,0,0,0,0,'Captain Shatterskull - In Combat - Cast ''Intimidating Shout'''),
(14781,0,1,0,0,0,100,0,5000,8000,12000,15000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,'Captain Shatterskull - In Combat - Cast ''Cleave'''),
(14781,0,2,0,9,0,100,0,0,5,11000,14000,0,11,31737,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Shatterskull - Within 0-5 Range - Cast ''Whirlwind''');

-- Arcanist Nozzlespring: had no AI and never used Fireball (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15444 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15444 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15444,0,0,0,0,0,100,0,0,0,3400,4700,0,11,18105,64,0,0,0,0,2,0,0,0,0,0,0,0,'Arcanist Nozzlespring - In Combat - Cast ''Fireball''');

-- Orgrimmar Legion Axe Thrower: had no AI and never used Throw Axe (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15617 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15617 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15617,0,0,0,0,0,100,0,4000,8000,15000,20000,0,11,16075,0,0,0,0,0,5,40,0,0,0,0,0,0,'Orgrimmar Legion Axe Thrower - In Combat - Cast ''Throw Axe''');

-- ---------- map 540 ----------
-- Shattered Hand Legionnaire: had no AI and never used Pummel, Aura of Discipline, Enrage (estimate: timers and the 30% health of Enrage; in AzerothCore he enrages when an ally dies nearby)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=16700 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=16700 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16700,0,0,0,0,0,100,0,5000,5000,9000,9000,0,11,15615,0,0,0,0,0,2,0,0,0,0,0,0,0,'Shattered Hand Legionnaire - In Combat - Cast ''Pummel'''),
(16700,0,1,0,4,0,100,0,0,0,0,0,0,11,30472,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shattered Hand Legionnaire - On Aggro - Cast ''Aura of Discipline'''),
(16700,0,2,0,2,0,100,1,0,30,0,0,0,11,30485,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shattered Hand Legionnaire - Between 0-30% Health - Cast ''Enrage'' (No Repeat)');

-- ---------- map 545 ----------
-- Dreghood Slave: had no AI and never used Frenzy (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=17799 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=17799 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(17799,0,0,0,2,0,100,1,0,30,0,0,0,11,8269,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dreghood Slave - Between 0-30% Health - Cast ''Frenzy'' (No Repeat)');

-- ---------- map 546 ----------
-- Underbog Frenzy: had no AI and never used Pierce Armor (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20465 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20465 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20465,0,0,0,9,0,100,0,0,5,11000,11000,0,11,12097,0,0,0,0,0,2,0,0,0,0,0,0,0,'Underbog Frenzy - Within 0-5 Range - Cast ''Pierce Armor''');

-- ---------- map 552 ----------
-- Arcatraz Warder: had no AI and never used Shoot, Arcane Shot (timers of Arcane Shot from AzerothCore, Shoot estimate)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20859 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20859 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20859,0,0,0,0,0,100,2,0,0,2300,3900,0,11,15620,64,0,0,0,0,2,0,0,0,0,0,0,0,'Arcatraz Warder - In Combat - Cast ''Shoot'' (Normal Dungeon)'),
(20859,0,1,0,0,0,100,4,0,0,2300,3900,0,11,22907,64,0,0,0,0,2,0,0,0,0,0,0,0,'Arcatraz Warder - In Combat - Cast ''Shoot'' (Heroic Dungeon)'),
(20859,0,2,0,0,0,100,2,5000,8000,6000,6000,0,11,36609,0,0,0,0,0,2,0,0,0,0,0,0,0,'Arcatraz Warder - In Combat - Cast ''Arcane Shot'' (Normal Dungeon)'),
(20859,0,3,0,0,0,100,4,5000,8000,6000,6000,0,11,38807,0,0,0,0,0,2,0,0,0,0,0,0,0,'Arcatraz Warder - In Combat - Cast ''Arcane Shot'' (Heroic Dungeon)');

-- Protean Nightmare: had no AI and never used Gaping Maw, Infectious Poison, Incubation (timers from AzerothCore)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20864 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20864 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20864,0,0,0,0,0,100,2,16900,17600,19300,26500,0,11,36617,0,0,0,0,0,2,0,0,0,0,0,0,0,'Protean Nightmare - In Combat - Cast ''Gaping Maw'' (Normal Dungeon)'),
(20864,0,1,0,0,0,100,4,16900,17600,19300,26500,0,11,38810,0,0,0,0,0,2,0,0,0,0,0,0,0,'Protean Nightmare - In Combat - Cast ''Gaping Maw'' (Heroic Dungeon)'),
(20864,0,2,0,0,0,100,2,22900,26300,10800,22900,0,11,36619,0,0,0,0,0,2,0,0,0,0,0,0,0,'Protean Nightmare - In Combat - Cast ''Infectious Poison'' (Normal Dungeon)'),
(20864,0,3,0,0,0,100,4,22900,26300,10800,22900,0,11,38811,0,0,0,0,0,2,0,0,0,0,0,0,0,'Protean Nightmare - In Combat - Cast ''Infectious Poison'' (Heroic Dungeon)'),
(20864,0,4,0,0,0,100,0,15200,21700,10900,22900,0,11,36622,0,0,0,0,0,5,30,0,0,0,0,0,0,'Protean Nightmare - In Combat - Cast ''Incubation''');

-- Negaton Warp-Master: had no AI and never used Summon Negaton Field (timers from AzerothCore)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20873 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20873 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20873,0,0,0,0,0,100,0,15000,22000,15000,22000,0,11,36813,0,0,0,0,0,1,0,0,0,0,0,0,0,'Negaton Warp-Master - In Combat - Cast ''Summon Negaton Field''');

-- Eredar Deathbringer: had no AI and never used Forceful Cleave (timers from AzerothCore); the list names the heroic version 38846 in both modes, the normal one is 36787
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20880 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20880 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20880,0,0,0,0,0,100,2,6000,12000,8000,14000,0,11,36787,0,0,0,0,0,2,0,0,0,0,0,0,0,'Eredar Deathbringer - In Combat - Cast ''Forceful Cleave'' (Normal Dungeon)'),
(20880,0,1,0,0,0,100,4,6000,12000,8000,14000,0,11,38846,0,0,0,0,0,2,0,0,0,0,0,0,0,'Eredar Deathbringer - In Combat - Cast ''Forceful Cleave'' (Heroic Dungeon)');

-- Skulking Witch: had no AI and never used Gouge, Chastise, Lash of Pain (Gouge: timers from AzerothCore, which casts one of the other two every 14-21 seconds; here they alternate)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20882 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20882 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20882,0,0,0,0,0,100,0,4000,10000,10000,20000,0,11,36862,0,0,0,0,0,2,0,0,0,0,0,0,0,'Skulking Witch - In Combat - Cast ''Gouge'''),
(20882,0,1,0,0,0,100,2,5000,8000,28000,42000,0,11,36863,0,0,0,0,0,2,0,0,0,0,0,0,0,'Skulking Witch - In Combat - Cast ''Chastise'' (Normal Dungeon)'),
(20882,0,2,0,0,0,100,4,5000,8000,28000,42000,0,11,38851,0,0,0,0,0,2,0,0,0,0,0,0,0,'Skulking Witch - In Combat - Cast ''Chastise'' (Heroic Dungeon)'),
(20882,0,3,0,0,0,100,2,19000,29000,28000,42000,0,11,36864,0,0,0,0,0,2,0,0,0,0,0,0,0,'Skulking Witch - In Combat - Cast ''Lash of Pain'' (Normal Dungeon)'),
(20882,0,4,0,0,0,100,4,19000,29000,28000,42000,0,11,38852,0,0,0,0,0,2,0,0,0,0,0,0,0,'Skulking Witch - In Combat - Cast ''Lash of Pain'' (Heroic Dungeon)');

-- Spiteful Temptress: had no AI and never used Shadow Bolt, Spiteful Fury; Domination 36866 is not in her list but belongs to her as well (timers and Domination from AzerothCore)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20883 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20883 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20883,0,0,0,9,0,100,2,0,40,7000,12000,0,11,36868,0,0,0,0,0,2,0,0,0,0,0,0,0,'Spiteful Temptress - Within 0-40 Range - Cast ''Shadow Bolt'' (Normal Dungeon)'),
(20883,0,1,0,9,0,100,4,0,40,7000,12000,0,11,38892,0,0,0,0,0,2,0,0,0,0,0,0,0,'Spiteful Temptress - Within 0-40 Range - Cast ''Shadow Bolt'' (Heroic Dungeon)'),
(20883,0,2,0,0,0,100,0,1000,3000,12000,16000,0,11,36886,0,0,0,0,0,6,30,0,0,0,0,0,0,'Spiteful Temptress - In Combat - Cast ''Spiteful Fury'''),
(20883,0,3,0,0,0,100,0,14000,15000,25000,25000,0,11,36866,0,0,0,0,0,6,30,0,0,0,0,0,0,'Spiteful Temptress - In Combat - Cast ''Domination''');

-- Sargeron Archer: had no AI and never used Shoot, Scatter Shot, Hooked Net, Rapid Fire (timers from AzerothCore); the list names the heroic Shoot 38940 (2500-3450 damage) in both modes, the normal one is 22907
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20901 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20901 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20901,0,0,0,0,0,100,2,0,0,2400,4800,0,11,22907,64,0,0,0,0,2,0,0,0,0,0,0,0,'Sargeron Archer - In Combat - Cast ''Shoot'' (Normal Dungeon)'),
(20901,0,1,0,0,0,100,4,0,0,2400,4800,0,11,38940,64,0,0,0,0,2,0,0,0,0,0,0,0,'Sargeron Archer - In Combat - Cast ''Shoot'' (Heroic Dungeon)'),
(20901,0,2,0,0,0,100,0,13000,16000,18000,22000,0,11,36732,0,0,0,0,0,2,0,0,0,0,0,0,0,'Sargeron Archer - In Combat - Cast ''Scatter Shot'''),
(20901,0,3,0,0,0,100,0,12000,18000,15000,20000,0,11,36827,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sargeron Archer - In Combat - Cast ''Hooked Net'''),
(20901,0,4,0,2,0,100,0,0,30,23000,30000,0,11,36828,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sargeron Archer - Between 0-30% Health - Cast ''Rapid Fire''');

-- ---------- map 553 ----------
-- Greater Frayer: had no AI and never used Lash (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=19557 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=19557 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(19557,0,0,0,0,0,100,2,3000,6000,4000,6000,0,11,34644,0,0,0,0,0,2,0,0,0,0,0,0,0,'Greater Frayer - In Combat - Cast ''Lash'' (Normal Dungeon)'),
(19557,0,1,0,0,0,100,4,3000,6000,4000,6000,0,11,39122,0,0,0,0,0,2,0,0,0,0,0,0,0,'Greater Frayer - In Combat - Cast ''Lash'' (Heroic Dungeon)');

-- Mutate Fleshlasher: had no AI and never used Vicious Bite (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=19598 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=19598 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(19598,0,0,0,0,0,100,0,4000,9000,9000,12000,0,11,34351,0,0,0,0,0,2,0,0,0,0,0,0,0,'Mutate Fleshlasher - In Combat - Cast ''Vicious Bite''');

-- Frayer Wildling: had no AI and never used Lash (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=19608 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=19608 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(19608,0,0,0,0,0,100,2,3000,6000,4000,6000,0,11,34644,0,0,0,0,0,2,0,0,0,0,0,0,0,'Frayer Wildling - In Combat - Cast ''Lash'' (Normal Dungeon)'),
(19608,0,1,0,0,0,100,4,3000,6000,4000,6000,0,11,39122,0,0,0,0,0,2,0,0,0,0,0,0,0,'Frayer Wildling - In Combat - Cast ''Lash'' (Heroic Dungeon)');

-- ---------- map 556 ----------
-- Time-Lost Controller: had no AI and never used Shrink (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18327 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18327 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18327,0,0,0,0,0,100,0,5000,8000,20000,25000,0,11,35013,0,0,0,0,0,5,30,0,0,0,0,0,0,'Time-Lost Controller - In Combat - Cast ''Shrink''');

-- Brood of Anzu: had no AI and never used Screech (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23132 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=23132 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23132,0,0,0,0,0,100,0,9100,9100,11000,14000,0,11,31273,0,0,0,0,0,2,0,0,0,0,0,0,0,'Brood of Anzu - In Combat - Cast ''Screech''');

-- ---------- map 558 ----------
-- Angered Skeleton: had no AI and never used Enraged (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18524 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=18524 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18524,0,0,0,25,0,100,0,0,0,0,0,0,11,32885,0,0,0,0,0,1,0,0,0,0,0,0,0,'Angered Skeleton - On Reset - Cast ''Enraged''');

-- ---------- map 532 ----------
-- Homunculus: had no AI and never used Firebolt (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=16539 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=16539 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16539,0,0,0,0,0,100,0,0,0,2400,3800,0,11,30180,64,0,0,0,0,2,0,0,0,0,0,0,0,'Homunculus - In Combat - Cast ''Firebolt''');

-- ---------- map 550 ----------
-- Nether Scryer: had no AI and never used Arcane Blast, Domination (timers from AzerothCore); Domination has a script that limits it to 5 targets like TrinityCore 3.3.5
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20045 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=20045 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20045,0,0,0,0,0,100,0,11900,11900,19300,19300,0,11,37135,0,0,0,0,0,1,0,0,0,0,0,0,0,'Nether Scryer - In Combat - Cast ''Domination'''),
(20045,0,1,0,0,0,100,0,12400,14900,9800,9800,0,11,37126,0,0,0,0,0,2,0,0,0,0,0,0,0,'Nether Scryer - In Combat - Cast ''Arcane Blast''');
DELETE FROM `spell_script_names` WHERE `spell_id`=37135 AND `ScriptName`='spell_the_eye_domination';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (37135,'spell_the_eye_domination');

-- ---------- map 564 ----------
-- Bonechewer Taskmaster: had no AI and never used Fury, Disgruntled (from AzerothCore: he gets furious when one of his workers dies)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23028 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=23028 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23028,0,0,0,0,0,100,0,8000,18000,14000,14000,0,11,40851,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bonechewer Taskmaster - In Combat - Cast ''Disgruntled'''),
(23028,0,1,0,38,0,100,0,1,1,0,0,0,11,40845,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bonechewer Taskmaster - On Data Set 1 1 - Cast ''Fury''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=22963 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22963,0,1,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,23028,40,0,0,0,0,0,'Bonechewer Worker - On Just Died - Set Data 1 1 (Bonechewer Taskmaster)');

-- Suffering Soul Fragment: had no AI and never used Soul Blast (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23399 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=23399 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23399,0,0,0,0,0,100,0,6000,10000,12000,16000,0,11,41245,0,0,0,0,0,1,0,0,0,0,0,0,0,'Suffering Soul Fragment - In Combat - Cast ''Soul Blast''');

-- ---------- map 43 ----------
-- Deviate Dreadfang: had no AI and never used Terrify (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=5056 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=5056 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5056,0,0,0,0,0,100,0,7000,10000,25000,32000,0,11,7399,0,0,0,0,0,2,0,0,0,0,0,0,0,'Deviate Dreadfang - In Combat - Cast ''Terrify''');

-- ---------- map 90 ----------
-- Holdout Technician: had no AI and never used Shoot, Bomb (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=6407 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=6407 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6407,0,0,0,0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,'Holdout Technician - In Combat - Cast ''Shoot'''),
(6407,0,1,0,9,0,100,0,5,30,13000,14500,0,11,8858,0,0,0,0,0,2,0,0,0,0,0,0,0,'Holdout Technician - Within 5-30 Range - Cast ''Bomb''');

-- ---------- map 109 ----------
-- Nightmare Whelp: had no AI and never used Acid Spit (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8319 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8319 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8319,0,0,0,0,0,100,0,5000,8000,12000,15000,0,11,15653,0,0,0,0,0,2,0,0,0,0,0,0,0,'Nightmare Whelp - In Combat - Cast ''Acid Spit''');

-- ---------- map 189 ----------
-- Scarlet Gallant: had no AI and never used Hammer of Justice, Crusader Strike (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=4287 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=4287 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4287,0,0,0,0,0,100,0,7000,11000,60000,65000,0,11,853,0,0,0,0,0,2,0,0,0,0,0,0,0,'Scarlet Gallant - In Combat - Cast ''Hammer of Justice'''),
(4287,0,1,0,0,0,100,0,3000,5000,8000,12000,0,11,14517,0,0,0,0,0,2,0,0,0,0,0,0,0,'Scarlet Gallant - In Combat - Cast ''Crusader Strike''');

-- Scarlet Beastmaster: had no AI and never used Shoot, Exploding Shot (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=4288 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=4288 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4288,0,0,0,0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,'Scarlet Beastmaster - In Combat - Cast ''Shoot'''),
(4288,0,1,0,9,0,100,0,5,30,10000,14000,0,11,7896,0,0,0,0,0,2,0,0,0,0,0,0,0,'Scarlet Beastmaster - Within 5-30 Range - Cast ''Exploding Shot''');

-- Fallen Champion: had no AI and never used Cleave, Strike, Rend (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=6488 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=6488 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6488,0,0,0,0,0,100,0,5000,7000,8000,11000,0,11,19642,0,0,0,0,0,2,0,0,0,0,0,0,0,'Fallen Champion - In Combat - Cast ''Cleave'''),
(6488,0,1,0,0,0,100,0,3000,5000,5000,7000,0,11,19644,0,0,0,0,0,2,0,0,0,0,0,0,0,'Fallen Champion - In Combat - Cast ''Strike'''),
(6488,0,2,0,0,0,100,0,8000,8000,20000,20000,0,11,21949,0,0,0,0,0,2,0,0,0,0,0,0,0,'Fallen Champion - In Combat - Cast ''Rend''');

-- ---------- map 229 ----------
-- Blackhand Dragon Handler: had no AI and never used Mend Dragon (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=10742 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=10742 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10742,0,0,0,0,0,100,0,8000,12000,18000,22000,0,11,16637,0,0,0,0,0,1,0,0,0,0,0,0,0,'Blackhand Dragon Handler - In Combat - Cast ''Mend Dragon''');

-- Mor Grayhoof: had no AI and never used Healing Touch, Hurricane, Rejuvenation, Moonfire (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=16080 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=16080 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16080,0,0,0,2,0,100,0,0,40,30000,40000,0,11,27527,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mor Grayhoof - Between 0-40% Health - Cast ''Healing Touch'''),
(16080,0,1,0,0,0,100,0,12000,15000,30000,35000,0,11,27530,0,0,0,0,0,2,0,0,0,0,0,0,0,'Mor Grayhoof - In Combat - Cast ''Hurricane'''),
(16080,0,2,0,2,0,100,0,0,60,19000,25000,0,11,27532,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mor Grayhoof - Between 0-60% Health - Cast ''Rejuvenation'''),
(16080,0,3,0,0,0,100,0,5000,9000,9000,14000,0,11,27737,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mor Grayhoof - In Combat - Cast ''Moonfire''');

-- ---------- map 230 ----------
-- Anvilrage Warden: had no AI and never used Strike, Sunder Armor (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8890 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8890 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8890,0,0,0,0,0,100,0,4000,6000,7000,9000,0,11,19644,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Warden - In Combat - Cast ''Strike'''),
(8890,0,1,0,0,0,100,0,7000,7000,12000,15000,0,11,24317,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Warden - In Combat - Cast ''Sunder Armor''');

-- Anvilrage Guardsman: had no AI and never used Disarm, Sunder Armor, Stun (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8891 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8891 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8891,0,0,0,0,0,100,0,5000,5000,60000,65000,0,11,27581,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Guardsman - In Combat - Cast ''Disarm'''),
(8891,0,1,0,0,0,100,0,3000,4000,15000,19000,0,11,30901,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Guardsman - In Combat - Cast ''Sunder Armor'''),
(8891,0,2,0,0,0,100,0,9000,13000,20000,25000,0,11,34510,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Guardsman - In Combat - Cast ''Stun''');

-- Anvilrage Footman: had no AI and never used Strike, Kick (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8892 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8892 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8892,0,0,0,0,0,100,0,4000,6000,7000,9000,0,11,19644,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Footman - In Combat - Cast ''Strike'''),
(8892,0,1,0,0,0,100,0,3000,3000,8000,10000,0,11,29560,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Footman - In Combat - Cast ''Kick''');

-- Anvilrage Soldier: had no AI and never used Hooked Net, Sunder Armor (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8893 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8893 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8893,0,0,0,9,0,100,0,0,30,12000,18000,0,11,14030,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Soldier - Within 0-30 Range - Cast ''Hooked Net'''),
(8893,0,1,0,0,0,100,0,3000,4000,15000,19000,0,11,27991,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Soldier - In Combat - Cast ''Sunder Armor''');

-- Anvilrage Medic: had no AI and never used Prayer of Healing, Mind Blast, Heal (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8894 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8894 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8894,0,0,0,14,0,100,0,2000,30,15000,20000,0,11,596,0,0,0,0,0,7,0,0,0,0,0,0,0,'Anvilrage Medic - On Friendly Unit At 2000 Health Deficit - Cast ''Prayer of Healing'''),
(8894,0,1,0,0,0,100,0,3000,6000,9000,12000,0,11,8092,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Medic - In Combat - Cast ''Mind Blast'''),
(8894,0,2,0,2,0,100,0,0,50,15000,20000,0,11,8812,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anvilrage Medic - Between 0-50% Health - Cast ''Heal''');

-- Anvilrage Officer: had no AI and never used Holy Light (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8895 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8895 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8895,0,0,0,14,0,100,0,3000,40,15000,20000,0,11,635,0,0,0,0,0,7,0,0,0,0,0,0,0,'Anvilrage Officer - On Friendly Unit At 3000 Health Deficit - Cast ''Holy Light''');

-- Shadowforge Peasant: had no AI and never used Shoot, Fireball, Heal, Strike (estimate: timers); the listed skills belong to several professions, so each peasant takes one of them on aggro
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8896 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8896 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8896,0,0,0,4,0,100,0,0,0,0,0,0,31,1,4,0,0,0,0,1,0,0,0,0,0,0,0,'Shadowforge Peasant - On Aggro - Set Random Phase 1-4'),
(8896,0,1,0,0,1,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Peasant - In Combat - Cast ''Shoot'' (Phase 1)'),
(8896,0,2,0,0,2,100,0,0,0,3400,4700,0,11,9053,64,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Peasant - In Combat - Cast ''Fireball'' (Phase 2)'),
(8896,0,3,0,2,4,100,0,0,50,11000,15000,0,11,11642,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shadowforge Peasant - Between 0-50% Health - Cast ''Heal'' (Phase 3)'),
(8896,0,4,0,0,12,100,0,5000,8000,7000,11000,0,11,13584,0,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Peasant - In Combat - Cast ''Strike'' (Phase 3/4)');

-- Doomforge Craftsman: had no AI and never used Bomb, Throw Wrench (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8897 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8897 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8897,0,0,0,0,0,100,0,9000,12000,14000,17000,0,11,9143,0,0,0,0,0,5,30,0,0,0,0,0,0,'Doomforge Craftsman - In Combat - Cast ''Bomb'''),
(8897,0,1,0,9,0,100,0,5,30,4000,6000,0,11,15619,0,0,0,0,0,2,0,0,0,0,0,0,0,'Doomforge Craftsman - Within 5-30 Range - Cast ''Throw Wrench''');

-- Anvilrage Marshal: had no AI and never used Devotion Aura, Holy Light, Holy Strike (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8898 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8898 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8898,0,0,0,4,0,100,1,0,0,0,0,0,11,465,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anvilrage Marshal - On Aggro - Cast ''Devotion Aura'' (No Repeat)'),
(8898,0,1,0,14,0,100,0,3000,40,15000,20000,0,11,635,0,0,0,0,0,7,0,0,0,0,0,0,0,'Anvilrage Marshal - On Friendly Unit At 3000 Health Deficit - Cast ''Holy Light'''),
(8898,0,2,0,0,0,100,0,5000,5000,8000,8000,0,11,17143,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anvilrage Marshal - In Combat - Cast ''Holy Strike''');

-- Doomforge Dragoon: had no AI and never used Shoot, Explosive Shot, Cleave (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8899 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8899 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8899,0,0,0,0,0,100,0,0,0,2300,3900,0,11,15620,64,0,0,0,0,2,0,0,0,0,0,0,0,'Doomforge Dragoon - In Combat - Cast ''Shoot'''),
(8899,0,1,0,9,0,100,0,5,30,12000,18000,0,11,15495,0,0,0,0,0,2,0,0,0,0,0,0,0,'Doomforge Dragoon - Within 5-30 Range - Cast ''Explosive Shot'''),
(8899,0,2,0,0,0,100,0,5000,8000,12000,15000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,'Doomforge Dragoon - In Combat - Cast ''Cleave''');

-- Doomforge Arcanasmith: had no AI and never used Arcane Bolt, Arcane Explosion (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8900 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8900 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8900,0,0,0,0,0,100,0,0,0,2400,3800,0,11,13748,64,0,0,0,0,2,0,0,0,0,0,0,0,'Doomforge Arcanasmith - In Combat - Cast ''Arcane Bolt'''),
(8900,0,1,0,9,0,100,0,0,8,10000,14000,0,11,13745,0,0,0,0,0,1,0,0,0,0,0,0,0,'Doomforge Arcanasmith - Within 0-8 Range - Cast ''Arcane Explosion''');

-- Shadowforge Citizen: had no AI and never used Shoot, Heal, Cleave, Strike (estimate: timers); the listed skills belong to several professions, so each citizen takes one of them on aggro
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8902 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8902 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8902,0,0,0,4,0,100,0,0,0,0,0,0,31,1,3,0,0,0,0,1,0,0,0,0,0,0,0,'Shadowforge Citizen - On Aggro - Set Random Phase 1-3'),
(8902,0,1,0,0,1,100,0,0,0,2300,3900,0,11,15547,64,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Citizen - In Combat - Cast ''Shoot'' (Phase 1)'),
(8902,0,2,0,2,2,100,0,0,50,11000,15000,0,11,11642,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shadowforge Citizen - Between 0-50% Health - Cast ''Heal'' (Phase 2)'),
(8902,0,3,0,9,4,100,0,0,5,12000,16000,0,11,40505,0,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Citizen - Within 0-5 Range - Cast ''Cleave'' (Phase 3)'),
(8902,0,4,0,0,6,100,0,5000,7000,7000,9000,0,11,13446,0,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Citizen - In Combat - Cast ''Strike'' (Phase 2/3)');

-- Shadowforge Senator: had no AI and never used Shadow Bolt, Fireball, Holy Smite, Shoot (estimate: timers); the listed skills belong to several professions, so each senator takes one of them on aggro
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8904 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8904 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8904,0,0,0,4,0,100,0,0,0,0,0,0,31,1,4,0,0,0,0,1,0,0,0,0,0,0,0,'Shadowforge Senator - On Aggro - Set Random Phase 1-4'),
(8904,0,1,0,0,1,100,0,0,0,2400,3800,0,11,12471,64,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Senator - In Combat - Cast ''Shadow Bolt'' (Phase 1)'),
(8904,0,2,0,0,2,100,0,0,0,2400,3800,0,11,14034,64,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Senator - In Combat - Cast ''Fireball'' (Phase 2)'),
(8904,0,3,0,0,4,100,0,0,0,3400,4800,0,11,15498,64,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Senator - In Combat - Cast ''Holy Smite'' (Phase 3)'),
(8904,0,4,0,0,8,100,0,0,0,2300,3900,0,11,15547,64,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Senator - In Combat - Cast ''Shoot'' (Phase 4)');

-- Wrath Hammer Construct: had no AI and never used Uppercut, Flame Cannon (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8907 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8907 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8907,0,0,0,0,0,100,0,4000,7000,9000,12000,0,11,10966,0,0,0,0,0,2,0,0,0,0,0,0,0,'Wrath Hammer Construct - In Combat - Cast ''Uppercut'''),
(8907,0,1,0,0,0,100,0,6000,9000,9000,14000,0,11,15575,0,0,0,0,0,5,40,0,0,0,0,0,0,'Wrath Hammer Construct - In Combat - Cast ''Flame Cannon''');

-- Molten War Golem: had no AI and never used Fel Immolate (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8908 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8908 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8908,0,0,0,0,0,100,0,5000,8000,21000,28000,0,11,37628,0,0,0,0,0,2,0,0,0,0,0,0,0,'Molten War Golem - In Combat - Cast ''Fel Immolate''');

-- Fireguard: had no AI and never used Fireball (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8909 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8909 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8909,0,0,0,0,0,100,0,0,0,3400,4700,0,11,15242,64,0,0,0,0,2,0,0,0,0,0,0,0,'Fireguard - In Combat - Cast ''Fireball''');

-- Blazing Fireguard: had no AI and never used Immolate, Fire Blast, Scorch (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8910 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8910 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8910,0,0,0,0,0,100,0,5000,7000,12000,15000,0,11,12742,0,0,0,0,0,2,0,0,0,0,0,0,0,'Blazing Fireguard - In Combat - Cast ''Immolate'''),
(8910,0,1,0,0,0,100,0,9000,12000,8000,12000,0,11,13341,0,0,0,0,0,2,0,0,0,0,0,0,0,'Blazing Fireguard - In Combat - Cast ''Fire Blast'''),
(8910,0,2,0,0,0,100,0,1000,1000,6000,7000,0,11,15241,0,0,0,0,0,2,0,0,0,0,0,0,0,'Blazing Fireguard - In Combat - Cast ''Scorch''');

-- Twilight's Hammer Torturer: had no AI and never used Shadow Word: Pain (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8912 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8912 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8912,0,0,0,0,0,100,0,5000,7500,20000,25000,0,11,14032,0,0,0,0,0,5,30,0,0,0,0,0,0,'Twilight''s Hammer Torturer - In Combat - Cast ''Shadow Word: Pain''');

-- Twilight Emissary: had no AI and never used Fireball, Arcane Bolt, Frostbolt, Fury of Ragnaros (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8913 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8913 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8913,0,0,0,0,0,100,0,0,0,3400,4700,0,11,12466,64,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Emissary - In Combat - Cast ''Fireball'''),
(8913,0,1,0,0,0,100,0,7000,9000,12000,15000,0,11,13748,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Emissary - In Combat - Cast ''Arcane Bolt'''),
(8913,0,2,0,0,0,100,0,6000,8000,13000,15000,0,11,15043,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Emissary - In Combat - Cast ''Frostbolt'''),
(8913,0,3,0,16,0,100,0,15288,30,15000,20000,0,11,15288,0,0,0,0,0,7,0,0,0,0,0,0,0,'Twilight Emissary - On Friendly Unit Missing Buff - Cast ''Fury of Ragnaros''');

-- Twilight Bodyguard: had no AI and never used Fist of Ragnaros, Seal of Sacrifice, Pummel (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8914 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8914 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8914,0,0,0,0,0,100,0,12000,12000,12000,12000,0,11,13902,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Bodyguard - In Combat - Cast ''Fist of Ragnaros'''),
(8914,0,1,0,0,0,100,0,2000,4000,30000,35000,0,11,13903,0,0,0,0,0,19,8913,30,0,0,0,0,0,'Twilight Bodyguard - In Combat - Cast ''Seal of Sacrifice'''),
(8914,0,2,0,0,0,100,0,7000,10000,12000,15000,0,11,15615,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Bodyguard - In Combat - Cast ''Pummel''');

-- Twilight's Hammer Ambassador: had no AI and never used Flame Shock, Frost Shock, Shock, Earth Shock (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8915 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8915 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8915,0,0,0,0,0,100,0,2000,4000,14000,18000,0,11,15096,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight''s Hammer Ambassador - In Combat - Cast ''Flame Shock'''),
(8915,0,1,0,0,0,100,0,6000,8000,16000,20000,0,11,15499,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight''s Hammer Ambassador - In Combat - Cast ''Frost Shock'''),
(8915,0,2,0,0,0,100,0,10000,12000,14000,18000,0,11,15500,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight''s Hammer Ambassador - In Combat - Cast ''Shock'''),
(8915,0,3,0,0,0,100,0,14000,16000,18000,22000,0,11,15501,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight''s Hammer Ambassador - In Combat - Cast ''Earth Shock''');

-- Bloodhound Mastiff: had no AI and never used Expose Weakness, Ravenous Claw (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8922 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=8922 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8922,0,0,0,0,0,100,0,3000,7000,25000,28000,0,11,7140,0,0,0,0,0,2,0,0,0,0,0,0,0,'Bloodhound Mastiff - In Combat - Cast ''Expose Weakness'''),
(8922,0,1,0,0,0,100,0,8000,11000,9000,12000,0,11,15608,0,0,0,0,0,2,0,0,0,0,0,0,0,'Bloodhound Mastiff - In Combat - Cast ''Ravenous Claw''');

-- Houndmaster Grebmar: had no AI and never used Demoralizing Shout, Pummel, Bloodlust (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=9319 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=9319 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(9319,0,0,0,0,0,100,0,4000,5000,25000,29000,0,11,13730,0,0,0,0,0,1,0,0,0,0,0,0,0,'Houndmaster Grebmar - In Combat - Cast ''Demoralizing Shout'''),
(9319,0,1,0,0,0,100,0,5000,5000,9000,9000,0,11,15615,0,0,0,0,0,2,0,0,0,0,0,0,0,'Houndmaster Grebmar - In Combat - Cast ''Pummel'''),
(9319,0,2,0,0,0,100,0,12000,15000,40000,58000,0,11,21049,0,0,0,0,0,1,0,0,0,0,0,0,0,'Houndmaster Grebmar - In Combat - Cast ''Bloodlust''');

-- Shadowforge Flame Keeper: had no AI and never used Shoot, Hamstring, Battle Shout, Strike (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=9956 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=9956 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(9956,0,0,0,9,0,100,0,5,30,2300,3900,0,11,6660,0,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Flame Keeper - Within 5-30 Range - Cast ''Shoot'''),
(9956,0,1,0,0,0,100,0,2000,4000,14000,18000,0,11,9080,0,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Flame Keeper - In Combat - Cast ''Hamstring'''),
(9956,0,2,0,4,0,100,1,0,0,0,0,0,11,9128,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shadowforge Flame Keeper - On Aggro - Cast ''Battle Shout'' (No Repeat)'),
(9956,0,3,0,0,0,100,0,5000,8000,12000,15000,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowforge Flame Keeper - In Combat - Cast ''Strike''');

-- ---------- map 329 ----------
-- Jarien: had no AI and never used Shadow Shock, Mortal Strike, Cripple (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=16101 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=16101 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16101,0,0,0,0,0,100,0,3000,5000,7000,9000,0,11,18663,0,0,0,0,0,2,0,0,0,0,0,0,0,'Jarien - In Combat - Cast ''Shadow Shock'''),
(16101,0,1,0,0,0,100,0,4000,6000,7000,9000,0,11,19643,0,0,0,0,0,2,0,0,0,0,0,0,0,'Jarien - In Combat - Cast ''Mortal Strike'''),
(16101,0,2,0,0,0,100,0,7000,11000,21000,25000,0,11,20812,0,0,0,0,0,2,0,0,0,0,0,0,0,'Jarien - In Combat - Cast ''Cripple''');

-- Sothos: had no AI and never used Shield Slam, Shield Block, Shield Charge, Fear (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=16102 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=16102 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16102,0,0,0,0,0,100,0,3000,5000,8000,12000,0,11,8242,0,0,0,0,0,2,0,0,0,0,0,0,0,'Sothos - In Combat - Cast ''Shield Slam'''),
(16102,0,1,0,9,0,100,0,0,5,11000,14000,0,11,12169,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sothos - Within 0-5 Range - Cast ''Shield Block'''),
(16102,0,2,0,0,0,100,0,10000,10000,15000,20000,0,11,15749,0,0,0,0,0,5,25,0,0,0,0,0,0,'Sothos - In Combat - Cast ''Shield Charge'''),
(16102,0,3,0,0,0,100,0,15000,20000,25000,30000,0,11,27641,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sothos - In Combat - Cast ''Fear''');

-- ---------- map 349 ----------
-- Deep Borer: had no AI and never used Thrash (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11789 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=11789 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11789,0,0,0,0,0,100,0,2000,3000,9000,9800,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,'Deep Borer - In Combat - Cast ''Thrash''');

-- Putridus Satyr: had no AI and never used Gouge, Sinister Strike (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11790 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=11790 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11790,0,0,0,0,0,100,0,7000,9000,18000,22000,0,11,12540,0,0,0,0,0,2,0,0,0,0,0,0,0,'Putridus Satyr - In Combat - Cast ''Gouge'''),
(11790,0,1,0,0,0,100,0,3000,5000,8000,10000,0,11,15667,0,0,0,0,0,2,0,0,0,0,0,0,0,'Putridus Satyr - In Combat - Cast ''Sinister Strike''');

-- Putridus Trickster: had no AI and never used Thrash, Backstab (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11791 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=11791 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11791,0,0,0,0,0,100,0,2000,3000,9000,9800,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,'Putridus Trickster - In Combat - Cast ''Thrash'''),
(11791,0,1,0,67,0,100,0,3900,6900,0,0,0,11,15657,0,0,0,0,0,2,0,0,0,0,0,0,0,'Putridus Trickster - On Behind Target - Cast ''Backstab''');

-- Putridus Shadowstalker: had no AI and never used Hamstring, Evasion (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11792 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=11792 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11792,0,0,0,0,0,100,0,2000,4000,14000,18000,0,11,9080,0,0,0,0,0,2,0,0,0,0,0,0,0,'Putridus Shadowstalker - In Combat - Cast ''Hamstring'''),
(11792,0,1,0,2,0,100,0,0,40,25000,35000,0,11,15087,0,0,0,0,0,1,0,0,0,0,0,0,0,'Putridus Shadowstalker - Between 0-40% Health - Cast ''Evasion''');

-- Celebrian Dryad: had no AI and never used Throw, Slowing Poison, Dispel Magic (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11793 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=11793 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11793,0,0,0,0,0,100,0,0,0,2300,3900,0,11,16000,64,0,0,0,0,2,0,0,0,0,0,0,0,'Celebrian Dryad - In Combat - Cast ''Throw'''),
(11793,0,1,0,0,0,100,0,3000,4000,12000,15000,0,11,7992,0,0,0,0,0,2,0,0,0,0,0,0,0,'Celebrian Dryad - In Combat - Cast ''Slowing Poison'''),
(11793,0,2,0,0,0,100,0,9000,12000,22000,26000,0,11,17201,0,0,0,0,0,1,0,0,0,0,0,0,0,'Celebrian Dryad - In Combat - Cast ''Dispel Magic''');

-- Sister of Celebras: had no AI and never used Throw, Strike (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11794 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=11794 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11794,0,0,0,0,0,100,0,0,0,2300,3900,0,11,15795,64,0,0,0,0,2,0,0,0,0,0,0,0,'Sister of Celebras - In Combat - Cast ''Throw'''),
(11794,0,1,0,0,0,100,0,5000,7000,7000,10000,0,11,14516,0,0,0,0,0,2,0,0,0,0,0,0,0,'Sister of Celebras - In Combat - Cast ''Strike''');

-- Thessala Hydra: had no AI and never used Thrash, Aqua Jet (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12207 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12207 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12207,0,0,0,0,0,100,0,2000,3200,9000,9100,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thessala Hydra - In Combat - Cast ''Thrash'''),
(12207,0,1,0,0,0,100,0,8000,13000,12000,16000,0,11,21790,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thessala Hydra - In Combat - Cast ''Aqua Jet''');

-- Corruptor: had no AI and never used Noxious Catalyst, Corruption (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12217 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12217 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12217,0,0,0,0,0,100,0,3000,6000,30000,35000,0,11,5413,0,0,0,0,0,2,0,0,0,0,0,0,0,'Corruptor - In Combat - Cast ''Noxious Catalyst'''),
(12217,0,1,0,0,0,100,0,7000,9000,15000,15000,0,11,21068,0,0,0,0,0,2,0,0,0,0,0,0,0,'Corruptor - In Combat - Cast ''Corruption''');

-- Barbed Lasher: had no AI and never used Thrash, Thorn Volley (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12219 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12219 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12219,0,0,0,0,0,100,0,2000,3200,9000,9100,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,'Barbed Lasher - In Combat - Cast ''Thrash'''),
(12219,0,1,0,0,0,100,0,8000,12000,14000,18000,0,11,21749,0,0,0,0,0,1,0,0,0,0,0,0,0,'Barbed Lasher - In Combat - Cast ''Thorn Volley''');

-- Constrictor Vine: had no AI and never used Thrash, Entangling Roots (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12220 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12220 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12220,0,0,0,0,0,100,0,2000,3200,9000,9100,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,'Constrictor Vine - In Combat - Cast ''Thrash'''),
(12220,0,1,0,0,0,100,0,2500,2500,15000,17500,0,11,11922,0,0,0,0,0,2,0,0,0,0,0,0,0,'Constrictor Vine - In Combat - Cast ''Entangling Roots''');

-- Cavern Lurker: had no AI and never used Knockdown (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12223 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12223 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12223,0,0,0,0,0,100,0,8000,12000,9000,12000,0,11,11428,0,0,0,0,0,2,0,0,0,0,0,0,0,'Cavern Lurker - In Combat - Cast ''Knockdown''');

-- Cavern Shambler: had no AI and never used Wild Regeneration, Knockdown (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12224 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12224 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12224,0,0,0,2,0,100,0,0,70,21000,21000,0,11,7948,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cavern Shambler - Between 0-70% Health - Cast ''Wild Regeneration'''),
(12224,0,1,0,9,0,100,0,0,5,7000,12000,0,11,16790,0,0,0,0,0,2,0,0,0,0,0,0,0,'Cavern Shambler - Within 0-5 Range - Cast ''Knockdown''');

-- Deeprot Stomper: had no AI and never used War Stomp, Strike (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=13141 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=13141 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(13141,0,0,0,0,0,100,0,6000,10000,17000,19000,0,11,11876,0,0,0,0,0,1,0,0,0,0,0,0,0,'Deeprot Stomper - In Combat - Cast ''War Stomp'''),
(13141,0,1,0,0,0,100,0,5000,7000,7000,9000,0,11,13446,0,0,0,0,0,2,0,0,0,0,0,0,0,'Deeprot Stomper - In Combat - Cast ''Strike''');

-- Subterranean Diemetradon: had no AI and never used Sonic Burst (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=13323 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=13323 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(13323,0,0,0,0,0,100,0,4000,7000,14000,18000,0,11,8281,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Diemetradon - In Combat - Cast ''Sonic Burst''');

-- ---------- map 409 ----------
-- Core Hound: had no AI and never used Serrated Bite (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11671 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=11671 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11671,0,0,0,0,0,100,0,5000,8000,16000,20000,0,11,19771,0,0,0,0,0,2,0,0,0,0,0,0,0,'Core Hound - In Combat - Cast ''Serrated Bite''');

-- Flame Imp: had no AI and never used Fire Nova; the listed 20203 is the level-80 version of Onyxia's Lair (3063-3937 damage), 20602 grows with the level of the caster (spell and timers from AzerothCore)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11669 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=11669 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11669,0,0,0,0,0,100,0,5000,15000,4000,7000,0,11,20602,0,0,0,0,0,1,0,0,0,0,0,0,0,'Flame Imp - In Combat - Cast ''Fire Nova''');

-- Lava Elemental: had no AI and never used Pyroclast Barrage (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12076 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12076 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12076,0,0,0,0,0,100,0,8000,12000,18000,22000,0,11,19641,0,0,0,0,0,2,0,0,0,0,0,0,0,'Lava Elemental - In Combat - Cast ''Pyroclast Barrage''');

-- Lava Reaver: had no AI and never used Cleave, Strike (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12100 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12100 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12100,0,0,0,0,0,100,0,5000,7000,8000,11000,0,11,19642,0,0,0,0,0,2,0,0,0,0,0,0,0,'Lava Reaver - In Combat - Cast ''Cleave'''),
(12100,0,1,0,0,0,100,0,3000,5000,5000,7000,0,11,19644,0,0,0,0,0,2,0,0,0,0,0,0,0,'Lava Reaver - In Combat - Cast ''Strike''');

-- Lava Surger: had no AI and never used Surge (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12101 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12101 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12101,0,0,0,0,0,100,0,5000,9000,13000,16000,0,11,25787,0,0,0,0,0,5,40,0,0,0,0,0,0,'Lava Surger - In Combat - Cast ''Surge''');

-- ---------- map 469 ----------
-- Blackwing Legionnaire: had no AI and never used Cleave, Strike, Dragonbane (estimate: timers); Dragonbane only works on dragonkin: its target is Razorgore while a player controls him
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12416 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12416 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12416,0,0,0,0,0,100,0,4000,7000,7000,9000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,'Blackwing Legionnaire - In Combat - Cast ''Cleave'''),
(12416,0,1,0,0,0,100,0,5000,7000,4000,6000,0,11,15580,0,0,0,0,0,2,0,0,0,0,0,0,0,'Blackwing Legionnaire - In Combat - Cast ''Strike'''),
(12416,0,2,0,0,0,100,0,5000,8000,10000,15000,0,11,23967,0,0,0,0,0,19,12435,5,0,0,0,0,0,'Blackwing Legionnaire - In Combat - Cast ''Dragonbane''');

-- Blackwing Mage: had no AI and never used Fireball, Arcane Explosion (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12420 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12420 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12420,0,0,0,0,0,100,0,0,0,3400,4700,0,11,17290,64,0,0,0,0,2,0,0,0,0,0,0,0,'Blackwing Mage - In Combat - Cast ''Fireball'''),
(12420,0,1,0,9,0,100,0,0,8,9000,15000,0,11,22271,0,0,0,0,0,1,0,0,0,0,0,0,0,'Blackwing Mage - Within 0-8 Range - Cast ''Arcane Explosion''');

-- Death Talon Dragonspawn: had no AI and never used Cleave, Strike, Dragonbane (estimate: timers); Dragonbane only works on dragonkin: its target is Razorgore while a player controls him
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12422 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12422 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12422,0,0,0,0,0,100,0,4000,7000,7000,9000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,'Death Talon Dragonspawn - In Combat - Cast ''Cleave'''),
(12422,0,1,0,0,0,100,0,5000,7000,4000,6000,0,11,15580,0,0,0,0,0,2,0,0,0,0,0,0,0,'Death Talon Dragonspawn - In Combat - Cast ''Strike'''),
(12422,0,2,0,0,0,100,0,5000,8000,10000,15000,0,11,23967,0,0,0,0,0,19,12435,5,0,0,0,0,0,'Death Talon Dragonspawn - In Combat - Cast ''Dragonbane''');

-- Blackwing Taskmaster: had no AI and never used Shadow Shock, Circle of Healing (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12458 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12458 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12458,0,0,0,0,0,100,0,5000,6000,12000,13000,0,11,17289,0,0,0,0,0,2,0,0,0,0,0,0,0,'Blackwing Taskmaster - In Combat - Cast ''Shadow Shock'''),
(12458,0,1,0,0,0,100,0,9000,12000,18000,22000,0,11,22458,0,0,0,0,0,1,0,0,0,0,0,0,0,'Blackwing Taskmaster - In Combat - Cast ''Circle of Healing''');

-- Chromatic Drakonid: had no AI and never used Brood Power: Black (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14302 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=14302 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14302,0,0,0,0,0,100,0,12000,12000,20000,20000,0,11,22560,0,0,0,0,0,2,0,0,0,0,0,0,0,'Chromatic Drakonid - In Combat - Cast ''Brood Power: Black''');

-- Blackwing Guardsman: had no AI and never used Cleave, Strike, Dragonbane (estimate: timers); Dragonbane only works on dragonkin: its target is Razorgore while a player controls him
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14456 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=14456 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14456,0,0,0,0,0,100,0,4000,7000,7000,9000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,'Blackwing Guardsman - In Combat - Cast ''Cleave'''),
(14456,0,1,0,0,0,100,0,5000,7000,4000,6000,0,11,15580,0,0,0,0,0,2,0,0,0,0,0,0,0,'Blackwing Guardsman - In Combat - Cast ''Strike'''),
(14456,0,2,0,0,0,100,0,5000,8000,10000,15000,0,11,23967,0,0,0,0,0,19,12435,5,0,0,0,0,0,'Blackwing Guardsman - In Combat - Cast ''Dragonbane''');

-- Bone Construct: had no AI and never used Exploit Weakness (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14605 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=14605 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14605,0,0,0,67,0,100,0,3900,6900,0,0,0,11,8355,0,0,0,0,0,2,0,0,0,0,0,0,0,'Bone Construct - On Behind Target - Cast ''Exploit Weakness''');

-- ---------- map 509 ----------
-- Hive'Zara Collector: had no AI and never used Deafening Screech, Web Spray (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15319 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15319 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15319,0,0,0,0,0,100,0,5000,8000,17000,25000,0,11,3589,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hive''Zara Collector - In Combat - Cast ''Deafening Screech'''),
(15319,0,1,0,9,0,100,0,0,20,14000,18000,0,11,12252,0,0,0,0,0,2,0,0,0,0,0,0,0,'Hive''Zara Collector - Within 0-20 Range - Cast ''Web Spray''');

-- Hive'Zara Soldier: had no AI and never used Retaliation, Venom Spit (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15320 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15320 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15320,0,0,0,0,0,100,0,12000,21000,25000,35000,0,11,22857,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hive''Zara Soldier - In Combat - Cast ''Retaliation'''),
(15320,0,1,0,0,0,100,0,4000,8000,12000,16000,0,11,25497,0,0,0,0,0,5,30,0,0,0,0,0,0,'Hive''Zara Soldier - In Combat - Cast ''Venom Spit''');

-- Hive'Zara Wasp: had no AI and never used Itch (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15325 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15325 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15325,0,0,0,0,0,100,0,5000,8000,12000,15000,0,11,25185,0,0,0,0,0,5,40,0,0,0,0,0,0,'Hive''Zara Wasp - In Combat - Cast ''Itch''');

-- Hive'Zara Stinger: only used melee attacks. He charges at players, first at those with the catalyst that follows on the Itch of a wasp (script, timers from AzerothCore)
UPDATE `creature_template` SET `ScriptName`='npc_hivezara_stinger' WHERE `entry`=15327 AND `AIName`='';

-- Flesh Hunter: had no AI and never used Thrash, Poison Bolt (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15335 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15335 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15335,0,0,0,0,0,100,0,2000,3200,9000,9100,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,'Flesh Hunter - In Combat - Cast ''Thrash'''),
(15335,0,1,0,0,0,100,0,6000,9000,14000,18000,0,11,25424,0,0,0,0,0,5,45,0,0,0,0,0,0,'Flesh Hunter - In Combat - Cast ''Poison Bolt''');

-- Hive'Zara Tail Lasher: had no AI and never used Poison (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15336 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15336 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15336,0,0,0,0,0,100,0,3000,6000,15000,20000,0,11,25645,0,0,0,0,0,2,0,0,0,0,0,0,0,'Hive''Zara Tail Lasher - In Combat - Cast ''Poison''');

-- Swarmguard Needler: had no AI and never used Cleave (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15344 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15344 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15344,0,0,0,0,0,100,0,5000,8000,12000,15000,0,11,40504,0,0,0,0,0,2,0,0,0,0,0,0,0,'Swarmguard Needler - In Combat - Cast ''Cleave''');

-- Shrieker Scarab: had no AI and never used Berserker Charge, Piercing Shriek (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15461 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15461 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15461,0,0,0,0,0,100,0,4000,8000,15000,20000,0,11,22886,0,0,0,0,0,5,40,0,0,0,0,0,0,'Shrieker Scarab - In Combat - Cast ''Berserker Charge'''),
(15461,0,1,0,9,0,100,0,0,8,12000,16000,0,11,26379,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shrieker Scarab - Within 0-8 Range - Cast ''Piercing Shriek''');

-- Canal Frenzy: had no AI and never used Pierce Armor (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15505 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15505 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15505,0,0,0,0,0,100,0,3000,5000,11000,11000,0,11,12097,0,0,0,0,0,2,0,0,0,0,0,0,0,'Canal Frenzy - In Combat - Cast ''Pierce Armor''');

-- ---------- map 509/531 ----------
-- Qiraji Swarmguard: had no AI and never used Sundering Cleave (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15343 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15343 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15343,0,0,0,0,0,100,0,3000,5000,9000,12000,0,11,25174,0,0,0,0,0,2,0,0,0,0,0,0,0,'Qiraji Swarmguard - In Combat - Cast ''Sundering Cleave''');

-- ---------- map 531 ----------
-- Qiraji Scarab: had no AI and never used Pierce Armor, Acid Spit (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15316 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15316 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15316,0,0,0,0,0,100,0,3000,6000,45000,45000,0,11,6016,0,0,0,0,0,2,0,0,0,0,0,0,0,'Qiraji Scarab - In Combat - Cast ''Pierce Armor'''),
(15316,0,1,0,0,0,100,0,6000,9000,28000,32000,0,11,26050,0,0,0,0,0,2,0,0,0,0,0,0,0,'Qiraji Scarab - In Combat - Cast ''Acid Spit''');

-- Qiraji Scorpion: had no AI and never used Pierce Armor, Acid Spit (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15317 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15317 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15317,0,0,0,0,0,100,0,3000,6000,45000,45000,0,11,6016,0,0,0,0,0,2,0,0,0,0,0,0,0,'Qiraji Scorpion - In Combat - Cast ''Pierce Armor'''),
(15317,0,1,0,0,0,100,0,6000,9000,28000,32000,0,11,26050,0,0,0,0,0,2,0,0,0,0,0,0,0,'Qiraji Scorpion - In Combat - Cast ''Acid Spit''');

-- ---------- map 249 ----------
-- Onyxian Whelp: had no AI and never used Pyroblast (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11262 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=11262 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11262,0,0,0,0,0,100,0,3000,8000,14000,18000,0,11,20228,0,0,0,0,0,2,0,0,0,0,0,0,0,'Onyxian Whelp - In Combat - Cast ''Pyroblast''');

-- ---------- map 534 ----------
-- The other defenders of Mount Hyjal use their skills, these three only had melee attacks (estimate: timers of the same skills of Severed Druid 3799, Darnassian Druid 16331, Rageclaw 7318)
-- Druid of the Talon: had no AI and never used Wrath, Faerie Fire (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=3794 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=3794 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3794,0,0,0,0,0,100,0,0,0,3400,4700,0,11,9739,64,0,0,0,0,2,0,0,0,0,0,0,0,'Druid of the Talon - In Combat - Cast ''Wrath'''),
(3794,0,1,0,0,0,100,0,3000,7000,30000,35000,0,11,25602,0,0,0,0,0,2,0,0,0,0,0,0,0,'Druid of the Talon - In Combat - Cast ''Faerie Fire''');

-- Druid of the Claw: had no AI and never used Bear Form, Rejuvenation (estimate: timers and health); Rejuvenation cannot be cast in bear form, so he heals himself before he changes
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=3795 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=3795 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3795,0,0,0,2,0,100,1,0,80,0,0,0,11,32131,0,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Claw - Between 0-80% Health - Cast ''Rejuvenation'' (No Repeat)'),
(3795,0,1,0,2,0,100,1,0,50,0,0,0,11,7090,0,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Claw - Between 0-50% Health - Cast ''Bear Form'' (No Repeat)');

-- Dryad: had no AI and never used Throw Spear (estimate: timers)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=17944 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=17944 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(17944,0,0,0,9,0,100,0,8,40,6000,9000,0,11,31772,0,0,0,0,0,2,0,0,0,0,0,0,0,'Dryad - Within 8-40 Range - Cast ''Throw Spear''');
