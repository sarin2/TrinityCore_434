-- Creature skills used on the wrong target

-- Attacks that creatures cast on themselves instead of on their victim: the spell needs an enemy, so the cast always failed
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=22880 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=41053 AND `target_type`=1; -- Shadowmoon Champion: 'Whirling Blade' (No Repeat) (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=6907 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=6268 AND `target_type`=1; -- Eric "The Swift": 'Rushing Charge' (No Repeat) (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=7327 AND `source_type`=0 AND `id`=2 AND `action_type`=11 AND `action_param1`=6268 AND `target_type`=1; -- Withered Warrior: 'Rushing Charge' (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=4302 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=17143 AND `target_type`=1; -- Scarlet Champion: 'Holy Strike' (No Repeat) (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=9056 AND `source_type`=0 AND `id`=3 AND `action_type`=11 AND `action_param1`=13953 AND `target_type`=1; -- Fineous Darkvire: 'Holy Strike' (Phase 1) (No Repeat) (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=23237 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=41230 AND `target_type`=1; -- Bonechewer Blood Prophet: 'Prophecy of Blood' (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=10464 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=17105 AND `target_type`=1; -- Wailing Banshee: 'Banshee Curse' (Phase 1) (No Repeat) (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=18632 AND `source_type`=0 AND `id`=2 AND `action_type`=11 AND `action_param1`=7160 AND `target_type`=1; -- Cabal Executioner: 'Execute' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=18635 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=33480 AND `target_type`=1; -- Cabal Deathsworn: 'Black Cleave' (Phase 1) (No Repeat) (Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=18635 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=38226 AND `target_type`=1; -- Cabal Deathsworn: 'Black Cleave' (Phase 1) (No Repeat) (Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=19209 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=33480 AND `target_type`=1; -- Summoned Cabal Deathsworn: 'Black Cleave' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=19209 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=38226 AND `target_type`=1; -- Summoned Cabal Deathsworn: 'Black Cleave' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=19529 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=9080 AND `target_type`=1; -- Stormspire Nexus-Guard: 'Hamstring' (No Repeat) (Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=11465 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=22414 AND `target_type`=1; -- Warpwood Stomper: 'Lightning Bolt'
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=13280 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=22421 AND `target_type`=1; -- Hydrospawn: 'Massive Geyser' (Phase 1) (No Repeat) (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=4511 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=6268 AND `target_type`=1; -- Agam'ar: 'Rushing Charge' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=27734 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=52496 AND `target_type`=1; -- Crypt Fiend: 'Crypt Scarabs' (Phase 1) (No Repeat) (Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=9034 AND `source_type`=0 AND `id`=2 AND `action_type`=11 AND `action_param1`=15232 AND `target_type`=1; -- Hate'rel: 'Shadow Bolt' (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=24683 AND `source_type`=0 AND `id`=2 AND `action_type`=11 AND `action_param1`=44475 AND `target_type`=1; -- Sunblade Mage Guard: 'Magic Dampening Field' (No Repeat) (Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=29350 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=53437 AND `target_type`=1; -- Torseg the Exiled: 'Backbreaker'
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=28580 AND `source_type`=0 AND `id`=6 AND `action_type`=11 AND `action_param1`=61507 AND `target_type`=1; -- Hardened Steel Skycaller: 'Disengage' (Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=29820 AND `source_type`=0 AND `id`=4 AND `action_type`=11 AND `action_param1`=55798 AND `target_type`=1; -- Drakkari God Hunter: 'Flare' (Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=31098 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=15496 AND `target_type`=1; -- Terrifying Abomination: 'Cleave'
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=30284 AND `source_type`=0 AND `id`=3 AND `action_type`=11 AND `action_param1`=19134 AND `target_type`=1; -- Bonegrinder: 'Frightening Shout' (Phase 1) (No Repeat) (Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=9817 AND `source_type`=0 AND `id`=3 AND `action_type`=11 AND `action_param1`=7068 AND `target_type`=1; -- Blackhand Dreadweaver: 'Veil of Shadow' (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=15391 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=19134 AND `target_type`=1; -- Captain Qeez: 'Frightening Shout' (No Repeat) (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=15392 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=25471 AND `target_type`=1; -- Captain Tuubid: 'Attack Order' (No Repeat) (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=11445 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=22574 AND `target_type`=1; -- Gordok Captain: 'Dark Strike' (No Repeat) (Normal Dungeon)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=32377 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=50271 AND `target_type`=1; -- Perobas the Bloodthirster: 'Tendon Rip' (Phase 1) (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=10641 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=78808 AND `target_type`=1; -- Branch Snapper: 'Sunbeam'
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=47387 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=6268 AND `target_type`=1; -- Harakiss the Infestor: 'Rushing Charge' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=47386 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=6268 AND `target_type`=1; -- Ainamiss the Hive Queen: 'Rushing Charge' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=10196 AND `source_type`=0 AND `id`=2 AND `action_type`=11 AND `action_param1`=11971 AND `target_type`=1; -- General Colbatann: 'Sunder Armor'
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=3058 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=6268 AND `target_type`=1; -- Arra'chea: 'Rushing Charge' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=3068 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=6268 AND `target_type`=1; -- Mazzranache: 'Rushing Charge' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=2215 AND `source_type`=0 AND `id`=3 AND `action_type`=11 AND `action_param1`=19134 AND `target_type`=1; -- High Executor Darthalia: 'Frightening Shout' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=43341 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=80016 AND `target_type`=1; -- Blackrock Worg Captain: Hunter's Mark on Aggro
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=2464 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=6253 AND `target_type`=1; -- Commander Aggro'gosh: 'Backhand'
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=41927 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=83088 AND `target_type`=1; -- Devious Great-Eel: Slimy Skin at 40% HP
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=47969 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=79566 AND `target_type`=1; -- Bound Torrent: Aqua Jet
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=6501 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=6268 AND `target_type`=1; -- Stegodon: 'Rushing Charge'
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=45922 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=88182 AND `target_type`=1; -- Empyrean Assassin: 'Vapor Form'
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=39931 AND `source_type`=0 AND `id`=3 AND `action_type`=11 AND `action_param1`=79825 AND `target_type`=1; -- Grove Tender: 'Summon Unstable Mushroom' (No Repeat)
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=21837 AND `source_type`=0 AND `id`=8 AND `action_type`=11 AND `action_param1`=22911 AND `target_type`=1; -- Summoned Wrath Hound: 
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=30471 AND `source_type`=0 AND `id`=3 AND `action_type`=11 AND `action_param1`=23262 AND `target_type`=1; -- Vargul Assailant: 'Demoralize'
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=25751 AND `source_type`=0 AND `id`=13 AND `action_type`=11 AND `action_param1`=16044 AND `target_type`=1; -- High Overlord Saurfang: 
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=31007 AND `source_type`=0 AND `id`=2 AND `action_type`=11 AND `action_param1`=59257 AND `target_type`=1; -- Azure Binder: 'Arcane Blast' (Heroic Dungeon)
-- Heals for wounded allies were cast on "any creature within 0 yards" instead of the ally that triggered the event
UPDATE `smart_scripts` SET `target_type`=7 WHERE `source_type`=0 AND `event_type`=74 AND `target_type`=9 AND `target_param1`=0 AND `target_param2`=0 AND `target_param3`=0;
-- Silvermoon Farstrider: Fake Swing at Target (needs a Practice Dummy as target)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (36802,36803);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,36802,0,0,31,0,3,18504,0,0,0,0,'','Fake Swing at Target - Target the practice dummy'),
(13,1,36803,0,0,31,0,3,18504,0,0,0,0,'','Fake Swing at Target - Target the practice dummy');
-- The client data makes these elites passive until their script wakes them up: they never fought back.
-- The black dragons (summoned, land first, like Obsidia 23282) and Redpath the Corrupted (Battle of Darrowshire)
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid` IN (23061,23261) AND `id` IN (7,8)) OR (`entryorguid`=23281 AND `id` IN (6,7)) OR (`entryorguid`=10938 AND `id`=5));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23061,0,7,8,34,0,100,0,8,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rivendark - On Point Reached - Set Reactstate Aggressive'),
(23061,0,8,0,61,0,100,0,0,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rivendark - On Point Reached - Set Home Position'),
(23261,0,7,8,34,0,100,0,8,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Furywing - On Point Reached - Set Reactstate Aggressive'),
(23261,0,8,0,61,0,100,0,0,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Furywing - On Point Reached - Set Home Position'),
(23281,0,6,7,34,0,100,0,8,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Insidion - On Point Reached - Set Reactstate Aggressive'),
(23281,0,7,0,61,0,100,0,0,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Insidion - On Point Reached - Set Home Position'),
(10938,0,5,0,11,0,100,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Redpath the Corrupted - On Respawn - Set Reactstate Aggressive');
-- Outdoor creatures whose rows carried the mark of a dungeon difficulty, such rows are never loaded outside of dungeons: Sandfury Blood Drinker
-- (Tanaris), Gordok Mauler (Thrash, Frenzy), Voidshrieker (choice of the magic school), Frostpaw Trapper, Grumbald One-Eye (Frost Nova)
UPDATE `smart_scripts` SET `event_flags`=`event_flags` & ~30 WHERE `source_type`=0 AND `entryorguid` IN (5649,11442,18870,26434,26681) AND (`event_flags` & 30)<>0;
-- Gahz'rilla (Zul'Farrak), Windroc Matriarch, Frostgore, Nancy Vishas: starting the waypoint path made them passive for good, they never fought back
UPDATE `smart_scripts` SET `action_param6`=2 WHERE `action_type`=53 AND `action_param6`=0 AND ((`source_type`=0 AND `entryorguid`=7273 AND `id`=4) OR (`source_type`=0 AND `entryorguid`=19055 AND `id`=0) OR (`source_type`=0 AND `entryorguid`=24173 AND `id`=2) OR (`source_type`=9 AND `entryorguid`=398400 AND `id`=5));
-- Darkmoon Faire, Ring Toss and Whack-a-Gnoll: the spell of the gossip option already takes the game token as its reagent, the row that removed
-- the token beforehand took a second one, or left nothing for the spell so that the game never started
UPDATE `smart_scripts` SET `action_type`=11,`action_param1`=101808,`action_param2`=0,`link`=2,`comment`='On gossip action 1 from menu 13012 selected - Self: Cast spell Ring Toss Gossip (101808) on Action invoker, takes the token as reagent' WHERE `entryorguid`=54485 AND `source_type`=0 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=54485 AND `source_type`=0 AND `id`=1;
UPDATE `smart_scripts` SET `link`=4 WHERE `entryorguid`=54601 AND `source_type`=0 AND `id`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=54601 AND `source_type`=0 AND `id`=3;
-- Dark Iron dwarves: Gift of Ragnaros is a weapon strike, it belongs to the victim and not to a random enemy at any distance
UPDATE `smart_scripts` SET `target_type`=2 WHERE `source_type`=0 AND `entryorguid` IN (1051,1052,1053,1054,6523) AND `action_type`=11 AND `action_param1`=7891 AND `target_type`=5;
-- Kezan Partygoer: every repetition moved the centre of the random movement, the guests would leave the party step by step
UPDATE `smart_scripts` SET `event_flags`=`event_flags`|1 WHERE `entryorguid`=35185 AND `source_type`=0 AND `id`=0;
-- Acherus Necromancer: the parameters (creature 28391 within 50 yards) belong to the target type "closest creature", the raised Initiate speaks this line
UPDATE `smart_scripts` SET `target_type`=19 WHERE `entryorguid`=12939100 AND `source_type`=9 AND `id`=11;
-- Casters whose row for "mana is back" had no phase mask: it fired right after the pull and ended the casting phase, so the main spell was cast once
-- and never again (i.e. Overseer Deathgaze, Warsong Shaman, Primalist Thurloga, Lokholar the Ice Lord). Ango'rosh Warlock uses the phases 3 and 4
UPDATE `smart_scripts` SET `event_phase_mask`=2 WHERE `source_type`=0 AND `event_type`=3 AND `event_phase_mask`=0 AND `action_type`=23 AND (
(`id`=9 AND `entryorguid` IN (16810,16948,18286,19136,19657,19830,20163,20887,21370,21649,21728,21911,22243,26336,26413,26607,26681,26770,27122,27289,27508,27678,27680,27805)) OR
(`id`=10 AND `entryorguid` IN (13236,13256,19593,19643,20135,21200,21385,26769,27259)) OR
(`id`=11 AND `entryorguid` IN (13096,13099,13540,13541,13542,13546,13547,13548)));
UPDATE `smart_scripts` SET `event_phase_mask`=8 WHERE `source_type`=0 AND `entryorguid`=19732 AND `id`=14 AND `event_type`=3 AND `event_phase_mask`=0;
-- Alterac Valley: every skill of these creatures carried the mark of a dungeon difficulty, but a battleground is no dungeon and never loads such rows
UPDATE `smart_scripts` SET `event_flags`=`event_flags` & ~30 WHERE `source_type`=0 AND (`event_flags` & 30)<>0 AND `entryorguid` IN (10991,11600,11604,11657,11675,11677,11837,11838,11840,13078,13079,13080,13081,13086,13087,13096,13098,13099,13180,13181,13236,13256,13317,13331,13332,13358,13359,13396,13397,13437,13439,13448,13534,13535,13536,13537,13538,13539,13540,13541,13542,13543,13544,13545,13546,13547,13548,13549,13550,13551,13552,13553,13554,13555,13556,13557,13959);
