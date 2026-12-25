-- Creature skills of outdoor elites and bosses: Northrend and Cataclysm zones

-- Outdoor elites, rares and quest enemies of Northrend and the Cataclysm zones

-- Mindless Ghoul (27712): cast 'Rotting Touch' on itself, the spell only hits players and failed every time. It hits its victim now.
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=27712 AND `source_type`=0 AND `id`=0 AND `link`=0;

-- Ruby Guardian (27725): asked for its victim out of combat, so 'Summon Frigid Ghoul' was never cast. The spell places the ghoul next to its caster.
UPDATE `smart_scripts` SET `target_type`=1 WHERE `entryorguid`=27725 AND `source_type`=0 AND `id`=1 AND `link`=0;

-- Father Jhadras (31191): the range of 40 yards stood in the power type filter, no target ever matched and 'Holy Smite' was never cast.
UPDATE `smart_scripts` SET `target_param1`=40, `target_param3`=0 WHERE `entryorguid`=31191 AND `source_type`=0 AND `id`=1 AND `link`=0;

-- Threat list and victim are already gone when a creature dies, so these death actions never reached anybody.
-- Morbidus (30698): kill credit for 'The Flesh Giant Champion', same cast as for Thrym (29895)
UPDATE `smart_scripts` SET `action_type`=11, `target_type`=7 WHERE `entryorguid`=30698 AND `source_type`=0 AND `id`=7 AND `link`=0;
-- Hulking Horror (31411): kill credit for 'Establishing Superiority'
UPDATE `smart_scripts` SET `target_type`=27 WHERE `entryorguid`=31411 AND `source_type`=0 AND `id`=2 AND `link`=0;
-- Redfang and Frostpaw furbolgs: killing one tribe makes the other tribe friendly to the killer for five minutes
UPDATE `smart_scripts` SET `target_type`=27 WHERE `source_type`=0 AND `link`=0 AND `event_type`=6 AND `action_type`=11 AND `action_param1` IN (47033,47034)
 AND ((`entryorguid`=26356 AND `id`=16) OR (`entryorguid`=26357 AND `id`=3) OR (`entryorguid`=26428 AND `id`=12) OR (`entryorguid`=26434 AND `id`=16) OR (`entryorguid`=26436 AND `id`=2));

-- Onslaught Darkweaver (29614): a triggered cast of 'Summon Succubus' asks for the soul shard and always failed.
UPDATE `smart_scripts` SET `action_param2`=0 WHERE `entryorguid`=2961400 AND `source_type`=9 AND `id`=0 AND `link`=0;

-- Attacks that look for the nearest target of a list had no list and hit their own caster.
-- 55715 Torn Earth (Earthen Elite), 55811 Throw Boulder (Iron Sentinel), 56103 Jormungar Fangs (Infesting Jormungar): nearest living enemy
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (55715,55811,56103);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,55715,0,0,34,0,1,3,0,0,0,0,'','Torn Earth - target is hostile to the caster'),
(13,3,55715,0,0,36,0,0,0,0,0,0,0,'','Torn Earth - target is alive'),
(13,1,55811,0,0,34,0,1,3,0,0,0,0,'','Throw Boulder - target is hostile to the caster'),
(13,1,55811,0,0,36,0,0,0,0,0,0,0,'','Throw Boulder - target is alive'),
(13,1,56103,0,0,34,0,1,3,0,0,0,0,'','Jormungar Fangs - target is hostile to the caster'),
(13,1,56103,0,0,36,0,0,0,0,0,0,0,'','Jormungar Fangs - target is alive');

-- Thorim (30399): the knock back of 'Lightning Fury' threw Thorim himself instead of Loken, the condition covered only the first two effects.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=56694;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,56694,0,0,31,0,3,30396,0,0,0,0,'','Lightning Fury - target Loken');

-- Scene spells that hit their own caster although the script names the target
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (54236,43066,45667,48115,48117,51396,51384,52791,52793,56567,49292);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,54236,0,0,31,0,3,28998,0,0,0,0,'','Touch of Death (The Lich King) - target Overlord Drakuru'),
(13,1,43066,0,0,31,0,3,23883,0,0,0,0,'','Cone of Cold visual (Winterskorn Guard) - target Forsaken Crossbowman'),
(13,1,45667,0,0,31,0,3,25244,0,0,0,0,'','Torch Corpse (Kvaldir Mist Lord) - target Warsong Marksman'),
(13,1,48115,0,0,31,0,3,27222,0,0,0,0,'','Shoot (Onslaught Footman) - target Archery Target'),
(13,1,48117,0,0,31,0,3,27223,0,0,0,0,'','Shoot (Onslaught Footman) - target Archery Target'),
(13,1,51396,0,0,31,0,3,28333,0,0,0,0,'','Pure Evil: Korfax''s Cleave - target ELM General Purpose Bunny'),
(13,1,51384,0,0,31,0,3,28333,0,0,0,0,'','Hammer of Wrath (Avenger Metz) - target ELM General Purpose Bunny'),
(13,1,52791,0,0,31,0,3,28408,0,0,0,0,'','Birthing Flame (Primordial Drake) - target Primordial Drake Egg'),
(13,1,52793,0,0,31,0,3,28408,0,0,0,0,'','Birthing Flame (Primordial Drake) - target Primordial Drake Egg'),
(13,1,56567,0,0,31,0,3,30122,0,0,0,0,'','Chilling Breath (Frost Giant Stormherald) - target Storm Peaks Anvil Bunny'), -- the three giants stand around it, 26 yards away
-- seven of the thirteen necromancers have such a bunny 6.7 yards in front of them, the spell reaches 15 yards
(13,1,49292,0,0,31,0,3,27369,0,0,0,0,'','Ruby Corruption (Frigid Necromancer) - target Necromantic Rune Bunny');

-- The bunny of 'Chilling Breath' stands inside Fjorn's Anvil, the anvil blocks the line of sight.
DELETE FROM `disables` WHERE `sourceType`=0 AND `entry`=56567;
INSERT INTO `disables` (`sourceType`,`entry`,`flags`,`params_0`,`params_1`,`comment`) VALUES (0,56567,64,'','','Ignore LOS for Chilling Breath');

-- Sapph (30956, 31161): 'Chains of Ice' triggers a spell that does not exist in this client, so the target was never slowed.
-- estimate: the script applies the Chains of Ice of another death knight (79899), slows by 95% and gives back 10% per second for 10 seconds
DELETE FROM `spell_script_names` WHERE `spell_id`=61077 AND `ScriptName`='spell_icecrown_chains_of_ice';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (61077,'spell_icecrown_chains_of_ice');

-- Effects that need a script and had none
DELETE FROM `spell_script_names` WHERE (`spell_id` IN (52205,60603) AND `ScriptName`='spell_gen_eject_passenger') OR (`spell_id` IN (63233,63825) AND `ScriptName`='spell_gen_break_shield')
 OR (`spell_id`=51009 AND `ScriptName`='spell_soul_deflection') OR (`spell_id`=61090 AND `ScriptName`='spell_icecrown_draw_soul') OR (`spell_id`=79899 AND `ScriptName`='spell_gen_chains_of_ice') OR (`spell_id`=50992 AND `ScriptName`='spell_soul_blast');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(52205,'spell_gen_eject_passenger'), -- Chillmaw never dropped her first bombardier
(60603,'spell_gen_eject_passenger'), -- Chillmaw never dropped her last bombardier
(63233,'spell_gen_break_shield'), -- Necrocution (Boneguard Scout) did not remove a stack of Defend
(63825,'spell_gen_break_shield'), -- Sundering Thrust (Boneguard Lieutenant) did not remove a stack of Defend
(50992,'spell_soul_blast'), -- Soul Blast (Prince Navarius, Prince Valanar) did 1 damage instead of 20% of the health
(51009,'spell_soul_deflection'), -- Soul Deflection (Prince Navarius, Prince Valanar) did not reflect any damage
(61090,'spell_icecrown_draw_soul'), -- Draw Soul (Baelok) did not heal its caster
(79899,'spell_gen_chains_of_ice'); -- Chains of Ice did not give back any speed

-- Baelok (30953, 31159) and Rokir (30954, 31160): the summoned Dancing Runeblade (32496) and Shambling Zombies (32499) stood still as long as nobody moved.
-- The summon properties of both spells carry the flag 'help when summoned in combat', so they attack at once.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (32496,32499) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (32496,32499) AND `source_type`=0 AND `id`=0 AND `link`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(32496,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,40,0,0,0,0,0,0,'Dancing Runeblade - On Just Summoned - Attack Closest Player'),
(32499,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,40,0,0,0,0,0,0,'Shambling Zombie - On Just Summoned - Attack Closest Player');

-- North Sea Kraken (34925): is passive and has no victim, so the spell that gives the 'Kraken Tooth' (starts quest 14095 'Identifying the Remains') reached nobody. The kraken has no loot either.
-- The spell can be cast while dead: every player within its range of 150 yards gets the tooth when the kraken dies. 'Whirl' is a self cast and asked for the victim too.
UPDATE `smart_scripts` SET `link`=0, `event_type`=6, `event_flags`=512, `event_param1`=0, `event_param2`=0, `action_param2`=2, `target_type`=18, `target_param1`=150, `comment`='North Sea Kraken - On Just Died - Cast ''Kraken Death Tooth Explosion - Create Tooth''' WHERE `entryorguid`=34925 AND `source_type`=0 AND `id`=2;
UPDATE `smart_scripts` SET `event_type`=2, `event_flags`=1, `event_param1`=1, `event_param2`=6, `comment`='North Sea Kraken - Between 1-6% Health - Die' WHERE `entryorguid`=34925 AND `source_type`=0 AND `id`=3;
UPDATE `smart_scripts` SET `target_type`=1 WHERE `entryorguid`=34925 AND `source_type`=0 AND `id`=5 AND `link`=0;

-- Akali (28952, quest 12721 'Rampage'): the static flag 'sessile' (0x100) kept him rooted after his four chains were broken. 'Charge' failed every time and he could not walk to the Prophet of Akali.
-- Before the chains are broken he is immune to everybody and does not move anyway.
UPDATE `creature_template` SET `StaticFlags`=`StaticFlags` & ~0x100 WHERE `entry`=28952;
-- The subduers killed him seconds before the prophet arrived, so 'Submission' and 'Drain Power' were never cast. He can't die now until the prophet has drained him.
-- When the subduers let go of him he went home instead of to the prophet, so evading is off from 'Submission' until he dies.
-- 'Drain Power' says that Akali dies at the end of the channel, its last hit (52860) kills him. He has to die to respawn in his chains.
DELETE FROM `smart_scripts` WHERE (`entryorguid`=28952 AND `source_type`=0 AND `id` BETWEEN 27 AND 31) OR (`entryorguid`=2895201 AND `source_type`=9 AND `id`=4 AND `link`=0);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(28952,0,27,0,4,0,100,512,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Akali - On Aggro - Set Invincibility Hp 1'),
(28952,0,28,0,8,0,100,512,52859,0,0,0,0,117,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Akali - On Spellhit ''Submission'' - Disable Evade'),
(28952,0,29,0,8,0,100,512,52860,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Akali - On Spellhit ''Rampage: Drain Power Effect'' - Die'),
(28952,0,30,31,6,0,100,512,0,0,0,0,0,117,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Akali - On Just Died - Enable Evade'),
(28952,0,31,0,61,0,100,512,0,0,0,0,0,42,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Akali - On Just Died - Reset Invincibility Hp');
-- Prophet of Akali (28996): 'Submission' is an endless channel, 'Drain Power' waited for its end for ever. It interrupts the channel now.
UPDATE `smart_scripts` SET `action_param2`=1 WHERE `entryorguid`=2899601 AND `source_type`=9 AND `id`=1 AND `link`=0;

-- Action lists that start when the creature is summoned lose their action invoker: the first update of the creature resets its script. Everything aimed at the summoner did nothing. The target is the summoner itself now (23).
-- 28785 Spirit of Quetz'lun: 'Reclaim Power'. 28948 Malmortis: kill credit for quest 12710 'Disclosure'. 29861 Stormforged Eradicator: 'Summon Frostborn Axemaster'. 30274 Freed Crusader: 'Blessing of Kings' and 'Holy Light'.
-- 29863 Persistence: walks to its summoner. 29775 Archivist Mechaton: attacks its summoner. 24021 bunny: 'Ley Line Beam' to its summoner.
UPDATE `smart_scripts` SET `target_type`=23 WHERE `source_type`=9 AND `link`=0 AND `target_type`=7 AND ((`entryorguid`=2878500 AND `id`=2) OR (`entryorguid`=2894800 AND `id`=3) OR (`entryorguid`=2986100 AND `id`=0) OR (`entryorguid`=3027400 AND `id` IN (0,2)) OR (`entryorguid`=2986300 AND `id`=0) OR (`entryorguid`=2977500 AND `id`=8) OR (`entryorguid`=2402100 AND `id`=0));
UPDATE `smart_scripts` SET `target_type`=23 WHERE `entryorguid`=28948 AND `source_type`=0 AND `id`=1 AND `link`=0;
