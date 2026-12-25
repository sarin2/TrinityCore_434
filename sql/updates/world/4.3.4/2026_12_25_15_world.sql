-- Skills of summoned elite creatures

-- Thel'zan the Duskbringer: the waypoint start on spawn left him passive for good, so in the fight he had no victim: no melee, no Frostbolt, no Frostbolt Volley.
-- He becomes aggressive when the dialogue is over.

DELETE FROM `smart_scripts` WHERE `entryorguid`=2738300 AND `source_type`=9 AND `id` IN (22,23);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2738300,9,22,0,0,0,100,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thel zan the Duskbringer - Script - Set Reactstate Aggressive'),
(2738300,9,23,0,0,0,100,0,0,0,0,0,49,0,0,0,0,0,0,21,100,0,0,0,0,0,0,'Thel zan the Duskbringer - Script - Attack');

-- Har'koa (Convocation at Zol'Heb): passive after her waypoint start, she never attacked the Prophet of Akali (no melee, Swipe or Rake).
-- Har'koa's Challenge had no target condition and hit herself. Quenching Mist (heals allies, removes Flickering Flames) was cast by the Prophet.

DELETE FROM `smart_scripts` WHERE `entryorguid`=2905000 AND `source_type`=9 AND `id` IN (6,7,8,9);

DELETE FROM `smart_scripts` WHERE `entryorguid`=29050 AND `source_type`=0 AND `id` IN (8);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2905000,9,6,0,0,0,100,0,2000,2000,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Har''koa - On Script - Set Reactstate Aggressive'),
(2905000,9,7,0,0,0,100,0,0,0,0,0,49,0,0,0,0,0,0,19,29028,50,0,0,0,0,0,'Har''koa - On Script - Start Attacking'),
(2905000,9,8,0,0,0,100,0,0,0,0,0,11,53029,0,0,0,0,0,19,29028,50,0,0,0,0,0,'Har''koa - On Script - Cast ''Har''koa''s Challenge'''),
(2905000,9,9,0,0,0,100,0,0,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Har''koa - On Script - Set Home Position'),
(29050,0,8,0,0,0,100,0,10000,12000,12000,15000,11,53350,0,0,0,0,0,1,0,0,0,0,0,0,0,'Har''koa - In Combat - Cast ''Quenching Mist''');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=53029;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,53029,0,0,31,0,3,29028,0,0,0,0,'','Har''koa''s Challenge - Target the Prophet of Akali');

-- Icestorm: passive after the waypoint start of his script, he never used melee attacks

UPDATE `smart_scripts` SET `action_param6`=2 WHERE `entryorguid`=2628700 AND `source_type`=9 AND `id`=1 AND `action_type`=53;

-- Attacks that were cast on the creature itself (always failed): Steeljaw (Cleave), Torgg Thundertotem (Earth Shock), Gezzarak (first Warped Armor), Xorothian Dreadsteed (Berserker Charge)

UPDATE `smart_scripts` SET `target_type`=2 WHERE `source_type`=0 AND ((`entryorguid`=25359 AND `id`=3) OR (`entryorguid`=27716 AND `id`=3) OR (`entryorguid`=23163 AND `id`=1)) AND `target_type`=1;

UPDATE `smart_scripts` SET `target_type`=7 WHERE `source_type`=0 AND `entryorguid`=14502 AND `id`=0 AND `target_type`=1;

-- Conqueror Krenna: Fixate and Pummel used timer values as id of the spell that has to be cast by the victim, so they were never used

DELETE FROM `smart_scripts` WHERE `entryorguid`=27727 AND `source_type`=0 AND `id` IN (2,3);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(27727,0,2,0,13,0,100,0,14000,17000,0,0,11,12555,0,0,0,0,0,2,0,0,0,0,0,0,0,'Conqueror Krenna - Victim Casting - Cast ''Pummel'' (Phase 1)'),
(27727,0,3,0,0,0,100,0,3000,6000,6000,11000,11,34719,0,0,0,0,0,2,0,0,0,0,0,0,0,'Conqueror Krenna - In Combat - Cast ''Fixate'' (Phase 1)');

-- Summoned Blackhand Veteran: Shield Bash was aimed at a player who is not the victim, always out of range

UPDATE `smart_scripts` SET `target_type`=2 WHERE `source_type`=0 AND `entryorguid`=10681 AND `id`=3 AND `target_type`=6;

-- Bash'ir Inquisitor: Spell Reflection was the version of the player warriors (needs a stance and a shield), Dual Wield a spell that teaches the player skill,
-- Charge a version that fails in melee range. The replacements are the spells listed in his own template; dual wield as creature flag.

DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=23414 AND `id`=0;

UPDATE `smart_scripts` SET `action_param1`=39574 WHERE `source_type`=0 AND `entryorguid`=23414 AND `id`=1 AND `action_param1`=35570;

UPDATE `smart_scripts` SET `action_param1`=31534 WHERE `source_type`=0 AND `entryorguid`=23414 AND `id`=2 AND `action_param1`=23920;

UPDATE `creature_template` SET `flags_extra`=`flags_extra`|0x800 WHERE `entry`=23414;

-- Rezznik: Goblin Dragon Gun (channeled for 8 seconds) was repeated every 7.5 seconds, Explosive Sheep and Dark Iron Bomb never had a chance (estimate)

UPDATE `smart_scripts` SET `event_param3`=18000,`event_param4`=22000 WHERE `source_type`=0 AND `entryorguid`=16054 AND `id`=1 AND `action_param1`=27603;

-- Lefty: he used the single hit of his technique (no range of its own, always failed) instead of the aura that hits the victim five times. The heart explosion is in the scripts below (estimate: repeat time)

UPDATE `smart_scripts` SET `action_param1`=27672,`target_type`=1,`event_param1`=8000,`event_param2`=8000,`event_param3`=25000,`event_param4`=30000,`comment`='Five Finger Heart Explosion' WHERE `source_type`=0 AND `entryorguid`=16049 AND `id`=3 AND `action_param1` IN (27673,27672);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_brd_lefty_activate_secret_technique','spell_brd_lefty_five_fingered_technique');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(27672,'spell_brd_lefty_activate_secret_technique'),
(27673,'spell_brd_lefty_five_fingered_technique');

-- Avatar of Hakkar (Sunken Temple, quest The Blood God Hakkar): had no abilities. Same timers as the Shade of Hakkar, Shadow Word: Pain is an estimate.

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (8443) AND `ScriptName`='';

DELETE FROM `smart_scripts` WHERE `entryorguid`=8443 AND `source_type`=0 AND `id` IN (0,1,2,3);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8443,0,0,0,9,0,100,2,0,5,20000,25000,11,6607,0,0,0,0,0,2,0,0,0,0,0,0,0,'Avatar of Hakkar - Within 0-5 Range - Cast ''Lash'''),
(8443,0,1,0,0,0,100,2,6000,11000,21000,28000,11,12889,0,0,0,0,0,1,0,0,0,0,0,0,0,'Avatar of Hakkar - In Combat - Cast ''Curse of Tongues'''),
(8443,0,2,0,0,0,100,2,13000,17000,18000,24000,11,12888,1,0,0,0,0,6,0,0,0,0,0,0,0,'Avatar of Hakkar - In Combat - Cast ''Cause Insanity'''),
(8443,0,3,0,0,0,100,2,4000,8000,12000,16000,11,589,2,0,0,0,0,5,0,0,0,0,0,0,0,'Avatar of Hakkar - In Combat - Cast ''Shadow Word: Pain''');

-- Skettis descendants without abilities: Darkscreecher Akkarai (Shadow Bolt Volley, Frostbolt, Blink) and Karrog (Stomp, Focused Rage). Timers are estimates.

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (23161,23165) AND `ScriptName`='';

DELETE FROM `smart_scripts` WHERE `entryorguid`=23161 AND `source_type`=0 AND `id` IN (0,1,2);

DELETE FROM `smart_scripts` WHERE `entryorguid`=23165 AND `source_type`=0 AND `id` IN (0,1);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23161,0,0,0,0,0,100,0,2000,4000,5000,7000,11,40429,0,0,0,0,0,2,0,0,0,0,0,0,0,'Darkscreecher Akkarai - In Combat - Cast ''Frostbolt'''),
(23161,0,1,0,0,0,100,0,9000,12000,14000,18000,11,40428,0,0,0,0,0,1,0,0,0,0,0,0,0,'Darkscreecher Akkarai - In Combat - Cast ''Shadow Bolt Volley'''),
(23161,0,2,0,0,0,100,0,15000,20000,20000,25000,11,38981,0,0,0,0,0,1,0,0,0,0,0,0,0,'Darkscreecher Akkarai - In Combat - Cast ''Blink'''),
(23165,0,0,0,0,0,100,0,6000,9000,12000,16000,11,40488,0,0,0,0,0,1,0,0,0,0,0,0,0,'Karrog - In Combat - Cast ''Stomp'''),
(23165,0,1,0,0,0,100,0,18000,22000,40000,45000,11,40416,0,0,0,0,0,5,100,0,0,0,0,0,0,'Karrog - In Combat - Cast ''Focused Rage''');

-- Skeleton Mage (Battle for Mount Hyjal, raised by the necromancers): only used melee attacks. Timers like other caster trash (estimate).

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (17903) AND `ScriptName`='';

DELETE FROM `smart_scripts` WHERE `entryorguid`=17903 AND `source_type`=0 AND `id` IN (0);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(17903,0,0,0,0,0,100,0,0,1000,3400,4800,11,31618,64,0,0,0,0,2,0,0,0,0,0,0,0,'Skeleton Mage - In Combat CMC - Cast ''Shadow Bolt''');

-- Plagued Guardian (Noth the Plaguebringer): had no abilities. Arcane Explosion per difficulty, timers like the Plagued Champion and the Plagued Warrior.

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (16981) AND `ScriptName`='';

DELETE FROM `smart_scripts` WHERE `entryorguid`=16981 AND `source_type`=0 AND `id` IN (0,1,2);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16981,0,0,0,0,0,100,2,4000,8000,11000,14000,11,54890,0,0,0,0,0,1,0,0,0,0,0,0,0,'Plagued Guardian - In Combat - Cast ''Arcane Explosion'' (10-man)'),
(16981,0,1,0,0,0,100,4,4000,8000,11000,14000,11,54891,0,0,0,0,0,1,0,0,0,0,0,0,0,'Plagued Guardian - In Combat - Cast ''Arcane Explosion'' (25-man)'),
(16981,0,2,0,0,0,100,6,7000,9000,7000,9000,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,'Plagued Guardian - In Combat - Cast ''Cleave''');

-- Skra'gath (Ring of Blood): Piercing Shadow and Dark Shriek were missing. Timers are estimates.

DELETE FROM `smart_scripts` WHERE `entryorguid`=18401 AND `source_type`=0 AND `id` IN (5,6);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18401,0,5,0,0,0,100,0,3000,5000,18000,22000,11,16429,0,0,0,0,0,2,0,0,0,0,0,0,0,'Skra''gath - In Combat - Cast ''Piercing Shadow'''),
(18401,0,6,0,0,0,100,0,9000,10000,14000,18000,11,32322,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skra''gath - In Combat - Cast ''Dark Shriek''');

-- Sian-Rotam: Frenzy was missing (30% health as for most other creatures with this spell)

DELETE FROM `smart_scripts` WHERE `entryorguid`=10741 AND `source_type`=0 AND `id` IN (3);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10741,0,3,0,2,0,100,1,0,30,0,0,11,3019,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sian-Rotam - Between 0-30% Health - Cast ''Frenzy'' (No Repeat)');

-- Hemet Nesingwary (Sholazar Basin): Arcane Shot looks for the nearest target of a condition that did not exist, he shot himself. Only hostile targets now.

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=51742;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,51742,0,0,34,0,1,3,0,0,0,0,'','Arcane Shot - Target hostile to the caster');

DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_karrog_focused_rage';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(40416,'spell_karrog_focused_rage');

-- General Lightsbane: Death and Decay had its timers in the distance fields of a range event (3000 to 5000 yards), so it was never cast

DELETE FROM `smart_scripts` WHERE `entryorguid`=29851 AND `source_type`=0 AND `id` IN (9);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(29851,0,9,0,0,0,100,0,3000,5000,10000,15000,11,60160,0,0,0,0,0,2,0,0,0,0,0,0,0,'General Lightsbane - In Combat - Cast ''Death and Decay''');

-- Lava Spawn (Molten Core): both rows existed twice, the double Fireball kept a spell in progress all the time and Split never happened.
-- Every spawn splits once, so that the number stays limited (each one lives for a minute; how the original limits them is not known).

DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=12265 AND `id` IN (1,3);

UPDATE `smart_scripts` SET `event_flags`=1 WHERE `source_type`=0 AND `entryorguid`=12265 AND `id`=2 AND `action_param1`=19569;

-- Korv: his Earthbind Totem was an out-of-combat event, but he attacks in the moment he is summoned

DELETE FROM `smart_scripts` WHERE `entryorguid`=16053 AND `source_type`=0 AND `id` IN (0);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16053,0,0,0,0,0,100,1,0,0,0,0,11,15786,2,0,0,0,0,1,0,0,0,0,0,0,0,'Korv - In Combat - Cast ''Earthbind Totem'' (No Repeat)');

-- Baron Sablemane (Showdown): his intro ended with an attack on himself, so he stood next to Goc without fighting and never used Fireball or Chains of Ice

UPDATE `smart_scripts` SET `target_type`=19,`target_param1`=20555,`target_param2`=100 WHERE `source_type`=9 AND `entryorguid`=2247300 AND `id`=10 AND `action_type`=49;

-- Baron Sablemane: when his transformation spell is interrupted the fallback only changed the model; he stayed where he was. (Flame Breath reaches 10 yards and still misses Goc: both models are so large that he stops further away)

UPDATE `smart_scripts` SET `link`=10 WHERE `source_type`=0 AND `entryorguid`=22473 AND `id`=9 AND `link`=0;

DELETE FROM `smart_scripts` WHERE `entryorguid`=22473 AND `source_type`=0 AND `id` IN (10);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22473,0,10,0,61,0,100,0,0,0,0,0,21,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Baron Sablemane - IC Phase2 no repeat - Allow movements');

-- The Conquest Pit (quests 12427 to 12430): the four opponents are summoned immune to players and nothing removed the flag, so no fight started and the quest chain could not be completed.
-- They now become attackable three seconds after they were summoned (the delay is an estimate).

DELETE FROM `smart_scripts` WHERE `entryorguid`=27715 AND `source_type`=0 AND `id` IN (8);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(27715,0,8,0,1,0,100,1,3000,3000,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ironhide - Out of Combat - Remove Flag Immune To Players (No Repeat)');

DELETE FROM `smart_scripts` WHERE `entryorguid`=27716 AND `source_type`=0 AND `id` IN (9);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(27716,0,9,0,1,0,100,1,3000,3000,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Torgg Thundertotem - Out of Combat - Remove Flag Immune To Players (No Repeat)');

DELETE FROM `smart_scripts` WHERE `entryorguid`=27717 AND `source_type`=0 AND `id` IN (9);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(27717,0,9,0,1,0,100,1,3000,3000,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rustblood - Out of Combat - Remove Flag Immune To Players (No Repeat)');

DELETE FROM `smart_scripts` WHERE `entryorguid`=27718 AND `source_type`=0 AND `id` IN (9);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(27718,0,9,0,1,0,100,1,3000,3000,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Horgrenn Hellcleave - Out of Combat - Remove Flag Immune To Players (No Repeat)');

-- Terokk (Terokk's Downfall): summoned immune to players and nothing removed the flag, so he could not be attacked at all (the delay of three seconds is an estimate)

DELETE FROM `smart_scripts` WHERE `entryorguid`=21838 AND `source_type`=0 AND `id` IN (7,8);

INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(21838,0,7,8,1,0,100,1,3000,3000,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Terokk - Out of Combat - Remove Flag Immune To Players (No Repeat)'),
(21838,0,8,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Terokk - Out of Combat - Attack Start (No Repeat)');

-- The Battle of Darrowshire (quest 27390): these lists run on Captain Redpath or Davil Crokford themselves, but their rows searched for the closest creature with the same entry, and that search leaves out the searching creature.
-- Redpath stayed invisible, never walked or spoke, was not replaced by his corrupted form, and Marduk the Black (spell 18650) never appeared. The rows now address the creature that runs the list.

UPDATE `smart_scripts` SET `target_type`=1,`target_param1`=0,`target_param2`=0 WHERE `source_type`=9 AND `entryorguid`=1093701 AND `id` IN (0,11) AND `target_type`=19 AND `target_param1`=10945;

UPDATE `smart_scripts` SET `target_type`=1,`target_param1`=0,`target_param2`=0 WHERE `source_type`=9 AND `entryorguid`=1093800 AND `id` IN (4) AND `target_type`=19 AND `target_param1`=10945;

UPDATE `smart_scripts` SET `target_type`=1,`target_param1`=0,`target_param2`=0 WHERE `source_type`=9 AND `entryorguid`=1094400 AND `id` IN (0,12) AND `target_type`=19 AND `target_param1`=10945;

UPDATE `smart_scripts` SET `target_type`=1,`target_param1`=0,`target_param2`=0 WHERE `source_type`=9 AND `entryorguid`=1094600 AND `id` IN (9,10,11,18,19,20,21) AND `target_type`=19 AND `target_param1`=10937;

UPDATE `smart_scripts` SET `action_param3`=1,`action_param4`=0,`action_param5`=0,`target_type`=1,`target_param1`=0,`target_param2`=0 WHERE `source_type`=9 AND `entryorguid`=1094600 AND `id`=16 AND `action_type`=86 AND `action_param1`=18650;

-- Same event: Redpath now walks to his waypoint fifty yards away, so the last rows need the search range of 100 yards that the other rows already use

UPDATE `smart_scripts` SET `target_param2`=100 WHERE `source_type`=9 AND `entryorguid`=1094600 AND `id` IN (23,24,25) AND `target_type`=19 AND `target_param2`=40;

-- The Conquest Pit (12427 to 12431): only the player with the killing blow got the credit of these group quests. The party of the killer now gets it, as in the Ring of Blood and the Amphitheater of Anguish

UPDATE `smart_scripts` SET `target_type`=16 WHERE `source_type`=0 AND `event_type`=6 AND `action_type`=15 AND `target_type`=7 AND ((`entryorguid`=27715 AND `id`=5) OR (`entryorguid` IN (27716,27717,27718) AND `id`=6) OR (`entryorguid`=27727 AND `id`=8));
