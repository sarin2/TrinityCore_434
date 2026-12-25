-- Creature skills of the Cataclysm dungeons

-- Blight Beast: Aura of Dread (83970) of the Ozumat encounter was missing. In heroic mode the addon of the difficulty
-- entry is used, which had no auras at all (Blight Spray 83665 did not work there).
UPDATE `creature_template_addon` SET `auras`='83665 83970' WHERE `entry` IN (44841,49061);

-- Twilight Flame Caller: the visual tick of Call Flames (76336) has to launch the missile which deals the damage
DELETE FROM `spell_script_names` WHERE `spell_id`=76336 AND `ScriptName`='spell_brc_call_flames';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(76336,'spell_brc_call_flames');

-- Heroic mode uses the addon of the difficulty entry. The rows below had no auras, so these creatures lost permanent
-- abilities in heroic mode: Arcane Energy of the Spatial Anomaly, the infusions of the Void Lord, Burning Heat of the
-- Conflagrations, Thrash, Twisted Arcane, Body Slam, Fissure, the blade shield and Aftershock procs.
UPDATE `creature_template_addon` SET `auras`='74869 74880 72242' WHERE `entry`=49293; -- Spatial Anomaly
UPDATE `creature_template_addon` SET `auras`='77458 77470 77591' WHERE `entry`=49303; -- Void Lord
UPDATE `creature_template_addon` SET `auras`='75083 75077' WHERE `entry`=39995; -- Conflagration
UPDATE `creature_template_addon` SET `auras`='18950' WHERE `entry`=39988; -- Evolved Twilight Zealot
UPDATE `creature_template_addon` SET `auras`='8876' WHERE `entry`=48676; -- Ascended Windwalker
UPDATE `creature_template_addon` SET `auras`='79446' WHERE `entry`=48745; -- Azureborne Seer
UPDATE `creature_template_addon` SET `auras`='79446 76340' WHERE `entry`=48746; -- Azureborne Seer
UPDATE `creature_template_addon` SET `auras`='80222' WHERE `entry`=49661; -- Stonecore Bruiser
UPDATE `creature_template_addon` SET `auras`='81710' WHERE `entry`=49669; -- Unbound Earth Rager
UPDATE `creature_template_addon` SET `auras`='95184' WHERE `entry`=49321; -- Oathsworn Myrmidon, heroic version of 82671
UPDATE `creature_template_addon` SET `auras`='97987' WHERE `entry`=52957; -- Zandalari Juggernaut
-- visible states of the same kind
UPDATE `creature_template_addon` SET `auras`='76616' WHERE `entry`=49072; -- Erunak Stonespeaker
UPDATE `creature_template_addon` SET `auras`='76362' WHERE `entry`=49103; -- Unstable Corruption
UPDATE `creature_template_addon` SET `auras`='74780' WHERE `entry`=49292; -- Star Shard
UPDATE `creature_template_addon` SET `auras`='75864' WHERE `entry`=49299; -- Living Vine
UPDATE `creature_template_addon` SET `auras`='85654' WHERE `entry`=49624; -- High Priestess Azil
UPDATE `creature_template_addon` SET `auras`='45104' WHERE `entry`=52691; -- Hakkari Witch Doctor
UPDATE `creature_template_addon` SET `auras`='29266' WHERE `entry` IN (50277,50279); -- dead Naz'jar in the Throne of the Tides
-- The addon of a single spawn replaces the one of the template: these spawns lost their ability in both modes.
UPDATE `creature_addon` SET `auras`='75083 75077' WHERE `guid` IN (361775,361776); -- Conflagration
UPDATE `creature_addon` SET `auras`='80222' WHERE `guid` IN (340678,340693,340719,340732); -- Stonecore Bruiser
UPDATE `creature_addon` SET `auras`='81710' WHERE `guid`=340450; -- Unbound Earth Rager

-- Temple Fireshaper: Meteor has a range of 20 yards, most casts at a random target failed
UPDATE `smart_scripts` SET `target_param1`=20 WHERE `source_type`=0 AND `entryorguid` IN (48143,-322519) AND `action_type`=11 AND `action_param1` IN (84032,90023) AND `target_type`=5;

-- Faceless Watcher: had no abilities. The addon held Void Rip (76604), a spell of 3 seconds, as if it was permanent.
-- Ground Pound (76590) belongs to the same creature and was used by nothing. Timers are estimates.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=40936;
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=40936;
DELETE FROM `smart_scripts` WHERE `entryorguid`=40936 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`target_type`,`comment`) VALUES
(40936,0,0,0,0,0,100,0,8000,10000,24000,28000,11,76604,0,1,'Faceless Watcher - In Combat - Cast ''Void Rip'''),
(40936,0,1,0,0,0,100,0,12000,14000,24000,28000,11,76590,0,1,'Faceless Watcher - In Combat - Cast ''Ground Pound''');

-- Star Shard: had no abilities, Star Shock (74791) was used by nothing. Timers are estimates.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=40106;
DELETE FROM `smart_scripts` WHERE `entryorguid`=40106 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`target_type`,`comment`) VALUES
(40106,0,0,0,0,0,100,0,3000,5000,6000,8000,11,74791,0,2,'Star Shard - In Combat - Cast ''Star Shock''');

-- Stone Trogg Rock Flinger: had no abilities, Throw Rock (77389) was used by nothing. Timers are estimates.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=40252;
DELETE FROM `smart_scripts` WHERE `entryorguid`=40252 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`target_type`,`target_param1`,`target_param2`,`comment`) VALUES
(40252,0,0,0,0,0,100,0,3000,6000,8000,12000,11,77389,0,5,40,1,'Stone Trogg Rock Flinger - In Combat - Cast ''Throw Rock''');

-- Arcane Energy (74880): the periodic effect of the Spatial Anomaly releases Arcane Burst at full energy
DELETE FROM `spell_script_names` WHERE `spell_id`=74880 AND `ScriptName`='spell_hoo_arcane_energy';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(74880,'spell_hoo_arcane_energy');

-- Hostile creatures with a vehicle id and no AI got the passive VehicleAI: they stood still and never fought back
UPDATE `creature_template` SET `AIName`='AggressorAI' WHERE `entry` IN (40170,40668,54507) AND `AIName`='' AND `ScriptName`=''; -- Spatial Anomaly, Living Vine, Time-Twisted Scourge Beast

-- Lightning Lash (Minister of Air): the ticks of the channel are a dummy which has to cast 88963, they did no damage
DELETE FROM `spell_script_names` WHERE `spell_id` IN (87765,92778) AND `ScriptName`='spell_vp_lightning_lash';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(87765,'spell_vp_lightning_lash'),
(92778,'spell_vp_lightning_lash');

-- Skyfall (87850): the condition named the star of the Asaad encounter (52019), the stars around a Skyfall are 45932
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=87850;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,87850,0,0,31,0,3,45932,0,0,0,0,'','Skyfall targets Skyfall Star');

-- Stonecore Bruiser: the action list with Body Slam was started with an out of combat timer and never ran in combat
UPDATE `smart_scripts` SET `action_param2`=1 WHERE `entryorguid`=42692 AND `source_type`=0 AND `id`=0 AND `action_type`=80;
-- Body Slam requires an aura (80186) which only existed on the original server, so it has to be cast as a triggered spell
UPDATE `smart_scripts` SET `action_param2`=2 WHERE `entryorguid`=4269200 AND `source_type`=9 AND `id` IN (0,1,2) AND `action_type`=11 AND `action_param1`=80180;

-- Zul'Aman only exists in heroic difficulty: rows limited to difficulty 0 never ran (Amani'shi Scout, Amani Elder Lynx)
UPDATE `smart_scripts` SET `event_flags`=`event_flags` & ~2 WHERE `source_type`=0 AND `entryorguid` IN (23586,24530) AND (`event_flags` & 30)=2;

-- Zul'Gurub: Hazza'rah (Cache of Madness) had neither AIName nor ScriptName and therefore only used melee attacks.
UPDATE `creature_template` SET `ScriptName`='boss_hazzarah' WHERE `entry`=52271;
UPDATE `creature_template` SET `ScriptName`='npc_hazzarah_nightmare_illusion' WHERE `entry`=52284;
DELETE FROM `spell_script_names` WHERE `spell_id`=96654 AND `ScriptName`='spell_hazzarah_sleep';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (96654,'spell_hazzarah_sleep');

-- Peroth'arn (Well of Eternity): Corrupting Touch (108101) has a range of 0 yards, every proc of 104939 failed with "out of range"
DELETE FROM `spell_script_names` WHERE `spell_id`=104939 AND `ScriptName`='spell_perotharn_corrupting_touch';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (104939,'spell_perotharn_corrupting_touch');

-- Earthen Ring shamans (Hour of Twilight): Earthen Ring Instakill (107772) had no target conditions, every melee hit dealt
-- 100000 damage to the shaman himself. It has to hit the faceless ones which emerge on the way down.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=107772;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,107772,0,0,31,0,3,54632,0,0,0,0,'','Earthen Ring Instakill targets Faceless Brute'),
(13,1,107772,0,0,36,0,0,0,0,0,0,0,'','Earthen Ring Instakill targets living creatures'),
(13,1,107772,0,1,31,0,3,54633,0,0,0,0,'','Earthen Ring Instakill targets Faceless Shadow Weaver'),
(13,1,107772,0,1,36,0,0,0,0,0,0,0,'','Earthen Ring Instakill targets living creatures'),
(13,1,107772,0,2,31,0,3,54686,0,0,0,0,'','Earthen Ring Instakill targets Shadow Borer'),
(13,1,107772,0,2,36,0,0,0,0,0,0,0,'','Earthen Ring Instakill targets living creatures');

-- Twilight Assassin (Hour of Twilight): Garrote (range 5 yards) was cast at the moment of aggro, when the victim is still far away.
-- It is used once as soon as the victim is in melee range now.
UPDATE `smart_scripts` SET `event_type`=9,`event_flags`=1,`event_param1`=0,`event_param2`=2,`event_param3`=0,`event_param4`=0,`comment`='Twilight Assassin - Within 0-2 Range - Cast ''Garrote'' (No Repeat)' WHERE `entryorguid`=55106 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=102925;

-- Heroic variants of spells whose script was only bound to the normal version
-- Isiset: Arcane Barrage of the Celestial Familiars hit all players at once, looking away did not protect against Supernova, Veil of Sky reflected nothing
-- Stonecore trash: jumping did not protect against Quake
DELETE FROM `spell_script_names` WHERE (`spell_id`=89886 AND `ScriptName`='spell_isiset_arcane_barrage') OR (`spell_id`=90758 AND `ScriptName`='spell_isiset_supernova')
 OR (`spell_id` IN (90760,90761,90762) AND `ScriptName`='spell_isiset_veil_of_sky') OR (`spell_id`=92631 AND `ScriptName`='spell_sc_quake');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(89886,'spell_isiset_arcane_barrage'),
(90758,'spell_isiset_supernova'),
(90760,'spell_isiset_veil_of_sky'),
(90761,'spell_isiset_veil_of_sky'),
(90762,'spell_isiset_veil_of_sky'),
(92631,'spell_sc_quake');

-- ---------------------------------------------------------------------------------------------------------
-- Trash of the Cataclysm dungeons without any AI: these creatures only used melee attacks.
-- The skills are the ones listed for them in 4.x (warcraft.wiki.gg, spell texts naming the creature, SpellDifficulty rows of
-- the dungeon); the original timers, health limits and target choices are not known: all timers below are an ESTIMATE,
-- copied from the namesakes with AI or from comparable creatures.
-- ---------------------------------------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `ScriptName`='' AND `entry` IN (39405,40290,39626,39909,40291,40448,40306,39954,40270,39870,40268,39873,41095,40272,40273,39414,39415,39392,40943,40935,40634,41139,40023,45097,3869,3870,3865,23596,23581,23580,23542,23582,24179,24180,24549,24374,24065,24047,24138,23774,23584,24217,52079,52392,52422,52405,52440,52414,52438,52442,54543,54552,54553,54585,54550,54923,54920,54687,54690,54693,54691,55654,54589,56579,54612,55503,55559);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (39405,40290,39626,39909,40291,40448,40306,39954,40270,39870,40268,39873,41095,40272,40273,39414,39415,39392,40943,40935,40634,41139,40023,45097,3869,3870,3865,23596,23581,23580,23542,23582,24179,24180,24549,24374,24065,24047,24138,23774,23584,24217,52079,52392,52422,52405,52440,52414,52438,52442,54543,54552,54553,54585,54550,54923,54920,54687,54690,54693,54691,55654,54589,56579,54612,55503,55559);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=44896 AND `id`>=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
-- Crimsonborne Seer (39405): Corrupted Flame, Blazing Twilight Shield
(39405,0,0,0,0,0,100,0,3000,5000,12000,15000,0,11,76332,0,0,0,0,0,5,30,1,0,0,0,0,0,'Crimsonborne Seer - In Combat - Cast \'Corrupted Flame\''),
(39405,0,1,0,74,0,100,0,0,80,40,16000,20000,11,76314,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crimsonborne Seer - On Friendly Between 0-80% Health - Cast \'Blazing Twilight Shield\''),
-- Crimsonborne Seer (40290): Corrupted Flame, Blazing Twilight Shield
(40290,0,0,0,0,0,100,0,3000,5000,12000,15000,0,11,76332,0,0,0,0,0,5,30,1,0,0,0,0,0,'Crimsonborne Seer - In Combat - Cast \'Corrupted Flame\''),
(40290,0,1,0,74,0,100,0,0,80,40,16000,20000,11,76314,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crimsonborne Seer - On Friendly Between 0-80% Health - Cast \'Blazing Twilight Shield\''),
-- Crimsonborne Warlord (39626): Disarming Blaze, Empowering Twilight
(39626,0,0,0,0,0,100,0,5000,8000,15000,18000,0,11,76679,0,0,0,0,0,2,0,0,0,0,0,0,0,'Crimsonborne Warlord - In Combat - Cast \'Disarming Blaze\''),
(39626,0,1,0,0,0,100,0,10000,14000,22000,26000,0,11,76685,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crimsonborne Warlord - In Combat - Cast \'Empowering Twilight\''),
-- Azureborne Warlord (39909): Azure Blast, Conjure Twisted Visage
(39909,0,0,0,0,0,100,0,8000,11000,18000,22000,0,11,76620,0,0,0,0,0,1,0,0,0,0,0,0,0,'Azureborne Warlord - In Combat - Cast \'Azure Blast\''),
(39909,0,1,0,0,0,100,0,3000,5000,20000,24000,0,11,76626,0,0,0,0,0,1,0,0,0,0,0,0,0,'Azureborne Warlord - In Combat - Cast \'Conjure Twisted Visage\''),
-- Azureborne Seer (40291): the skills of the other Azureborne Seer (39855)
(40291,0,0,0,0,0,100,0,2000,4500,9000,11000,0,11,76369,0,0,0,0,0,2,0,0,0,0,0,0,0,'Azureborne Seer - In Combat - Cast \'Twilight Bolt\''),
(40291,0,1,0,2,0,100,1,0,20,0,0,0,11,76370,1,0,0,0,0,2,0,0,0,0,0,0,0,'Azureborne Seer - Between 0-20% Health - Cast \'Warped Twilight\' (No Repeat)'),
(40291,0,2,0,2,0,100,1,0,40,0,0,0,11,76340,1,0,0,0,0,1,0,0,0,0,0,0,0,'Azureborne Seer - Between 0-40% Health - Cast \'Twisted Arcane\' (No Repeat)'),
-- Twilight Enforcer (40448): the skills of the other Twilight Enforcer (39956)
(40448,0,0,0,9,0,100,0,0,5,15000,16000,0,11,76411,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Enforcer - Within 0-5 Range - Cast \'Meat Grinder\''),
-- Twilight Armsmaster (40306): the skills of the other Twilight Armsmaster (41073)
(40306,0,0,0,9,0,100,0,0,5,8000,11000,0,11,76727,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Armsmaster - Within 0-5 Range - Cast \'Mortal Strike\''),
(40306,0,1,0,0,0,100,0,5000,7000,15000,18000,0,11,76729,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Armsmaster - In Combat - Cast \'Flurry of Blows\''),
-- Twilight Shadow Weaver (39954): Shadow Bolt, heroic: Shadow Weave and Summon Felhunter
(39954,0,0,0,0,0,100,0,0,0,3400,4700,0,11,76416,64,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Shadow Weaver - In Combat - Cast \'Shadow Bolt\''),
(39954,0,1,0,0,0,100,4,7000,10000,14000,18000,0,11,90673,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Shadow Weaver - In Combat - Cast \'Shadow Weave\' (Heroic Dungeon)'),
(39954,0,2,0,1,0,100,5,3000,5000,0,0,0,11,76418,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Shadow Weaver - Out of Combat - Cast \'Summon Felhunter\' (No Repeat) (Heroic Dungeon)'),
-- Twilight Thundercaller (40270): Chain Lightning, Overcharge, Summon Thunder Spirit
(40270,0,0,0,0,0,100,0,0,0,3400,4700,0,11,76578,64,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Thundercaller - In Combat - Cast \'Chain Lightning\''),
(40270,0,1,0,0,0,100,0,6000,9000,12000,15000,0,11,76579,0,0,0,0,0,5,40,1,0,0,0,0,0,'Twilight Thundercaller - In Combat - Cast \'Overcharge\''),
(40270,0,2,0,1,0,100,1,3000,5000,0,0,0,11,75096,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Thundercaller - Out of Combat - Cast \'Summon Thunder Spirit\' (No Repeat)'),
-- Twilight Firecatcher (39870): Molten Blast, Flame Conduit, Summon Burning Ember
(39870,0,0,0,0,0,100,0,0,0,3400,4700,0,11,76765,64,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Firecatcher - In Combat - Cast \'Molten Blast\''),
(39870,0,1,0,0,0,100,0,8000,11000,16000,20000,0,11,76766,0,0,0,0,0,5,25,1,0,0,0,0,0,'Twilight Firecatcher - In Combat - Cast \'Flame Conduit\''),
(39870,0,2,0,1,0,100,1,3000,5000,0,0,0,11,74551,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Firecatcher - Out of Combat - Cast \'Summon Burning Ember\' (No Repeat)'),
-- Twilight War-Mage (40268): Fire Enchant or Ice Enchant, Polymorph
(40268,0,0,0,4,0,100,0,0,0,0,0,0,30,1,2,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight War-Mage - On Aggro - Set Random Phase (1 or 2)'),
(40268,0,1,0,0,1,100,1,500,1000,0,0,0,11,76822,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight War-Mage - In Combat - Cast \'Fire Enchant\' (No Repeat)'),
(40268,0,2,0,0,2,100,1,500,1000,0,0,0,11,76823,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight War-Mage - In Combat - Cast \'Ice Enchant\' (No Repeat)'),
(40268,0,3,0,0,0,100,0,7000,10000,18000,22000,0,11,76826,0,0,0,0,0,6,30,1,0,0,0,0,0,'Twilight War-Mage - In Combat - Cast \'Polymorph\''),
-- Twilight Wyrmcaller (39873): Summon Twilight Drake, Feed Pet
(39873,0,0,0,1,0,100,1,3000,5000,0,0,0,11,76802,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Wyrmcaller - Out of Combat - Cast \'Summon Twilight Drake\' (No Repeat)'),
(39873,0,1,0,0,0,100,0,5000,8000,20000,25000,0,11,76816,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Wyrmcaller - In Combat - Cast \'Feed Pet\''),
-- Twilight Drake (41095): Twilight Breath
(41095,0,0,0,0,0,100,0,4000,6000,10000,14000,0,11,76817,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Drake - In Combat - Cast \'Twilight Breath\''),
-- Ascended Rockbreaker (40272): Rock Smash, Petrified Skin, Absorb Fire
(40272,0,0,0,0,0,100,0,4000,6000,12000,15000,0,11,76779,0,0,0,0,0,5,15,1,0,0,0,0,0,'Ascended Rockbreaker - In Combat - Cast \'Rock Smash\''),
(40272,0,1,0,0,0,100,0,7000,10000,14000,18000,0,11,76792,0,0,0,0,0,2,0,0,0,0,0,0,0,'Ascended Rockbreaker - In Combat - Cast \'Petrified Skin\''),
(40272,0,2,0,0,0,100,1,10000,14000,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Rockbreaker - In Combat - Set Event Phase 1 (No Repeat)'),
(40272,0,3,0,75,1,100,1,0,39892,15,1000,0,11,76068,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Rockbreaker - On Creature In Range - Cast \'Absorb Fire\' (No Repeat)'),
-- Ascended Waterlasher (40273): Water Spout, Focused Geyser, Absorb Thunder
(40273,0,0,0,4,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Waterlasher - On Aggro - Set Event Phase 1'),
(40273,0,1,0,0,3,100,0,3000,4000,20000,20000,0,11,76794,0,0,0,0,0,5,40,1,0,0,0,0,0,'Ascended Waterlasher - In Combat - Cast \'Water Spout\''),
(40273,0,2,0,0,3,100,0,13000,14000,20000,20000,0,11,76797,0,0,0,0,0,2,0,0,0,0,0,0,0,'Ascended Waterlasher - In Combat - Cast \'Focused Geyser\''),
(40273,0,3,0,0,1,100,1,18000,19000,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Waterlasher - In Combat - Set Event Phase 2 (No Repeat)'),
(40273,0,4,5,75,2,100,1,0,40269,20,1000,0,11,76095,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Waterlasher - On Creature In Range - Cast \'Absorb Thunder\' (No Repeat)'),
(40273,0,5,0,61,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Waterlasher - Linked - Set Event Phase 3'),
(40273,0,6,0,0,4,100,1,10500,10500,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Waterlasher - In Combat - Set Event Phase 1 (No Repeat)'),
(40273,0,7,0,32,4,100,0,1,100000000,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Waterlasher - On Damaged - Set Event Phase 1'),
-- Ascended Windwalker (39414): Windwalk, Absorb Water
(39414,0,0,0,4,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Windwalker - On Aggro - Set Event Phase 1'),
(39414,0,1,0,0,3,100,0,5000,8000,14000,18000,0,11,76557,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Windwalker - In Combat - Cast \'Windwalk\''),
(39414,0,2,0,0,1,100,1,10000,14000,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Windwalker - In Combat - Set Event Phase 2 (No Repeat)'),
(39414,0,3,4,75,2,100,1,0,39961,15,1000,0,11,76029,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Windwalker - On Creature In Range - Cast \'Absorb Water\' (No Repeat)'),
(39414,0,4,0,61,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Windwalker - Linked - Set Event Phase 3'),
(39414,0,5,0,0,4,100,1,10500,10500,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Windwalker - In Combat - Set Event Phase 1 (No Repeat)'),
(39414,0,6,0,32,4,100,0,1,100000000,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ascended Windwalker - On Damaged - Set Event Phase 1'),
-- Ascended Flameseeker (39415): Confounding Flames, Erupting Fire
(39415,0,0,0,0,0,100,0,7000,10000,18000,22000,0,11,76514,0,0,0,0,0,5,20,1,0,0,0,0,0,'Ascended Flameseeker - In Combat - Cast \'Confounding Flames\''),
(39415,0,1,0,0,0,100,0,4000,6000,10000,13000,0,11,76517,0,0,0,0,0,5,40,1,0,0,0,0,0,'Ascended Flameseeker - In Combat - Cast \'Erupting Fire\''),
-- Faceless Corruptor (39392): Siphon Essence, Umbral Mending
(39392,0,0,0,0,0,100,0,4000,6000,14000,18000,0,11,75755,0,0,0,0,0,5,20,1,0,0,0,0,0,'Faceless Corruptor - In Combat - Cast \'Siphon Essence\''),
(39392,0,1,0,2,0,100,0,0,60,20000,25000,0,11,79467,0,0,0,0,0,1,0,0,0,0,0,0,0,'Faceless Corruptor - Between 0-60% Health - Cast \'Umbral Mending\''),
-- Gilgoblin Aquamage (40943): Water Bolt, Tsunami
(40943,0,0,0,0,0,100,0,0,0,3400,4700,0,11,76535,64,0,0,0,0,2,0,0,0,0,0,0,0,'Gilgoblin Aquamage - In Combat - Cast \'Water Bolt\''),
(40943,0,1,0,0,0,100,0,8000,11000,15000,19000,0,11,76560,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gilgoblin Aquamage - In Combat - Cast \'Tsunami\''),
-- Gilgoblin Hunter (40935): Poisoned Spear, Backstab
(40935,0,0,0,0,0,100,0,2000,4000,10000,13000,0,11,76516,0,0,0,0,0,5,80,1,0,0,0,0,0,'Gilgoblin Hunter - In Combat - Cast \'Poisoned Spear\''),
(40935,0,1,0,67,0,100,0,6000,9000,0,0,0,11,76520,0,0,0,0,0,2,0,0,0,0,0,0,0,'Gilgoblin Hunter - On Behind Target - Cast \'Backstab\''),
-- Naz'jar Tempest Witch (40634): the skills of the summoned Naz'jar Tempest Witch (44404)
(40634,0,0,0,0,0,100,0,1000,2000,2500,2500,0,11,75813,64,0,0,0,0,2,0,0,0,0,0,0,0,'Naz\'jar Tempest Witch - In Combat - Cast \'Chain Lightning\''),
(40634,0,1,0,0,0,100,0,14000,16000,14000,16000,0,11,75992,0,0,0,0,0,5,60,1,0,0,0,0,0,'Naz\'jar Tempest Witch - In Combat - Cast \'Lightning Surge\''),
-- Naz'jar Spiritmender (41139): the skills of the summoned Naz'jar Spiritmender (41096)
(41139,0,0,0,0,0,100,0,1500,1500,2400,2400,0,11,76815,64,0,0,0,0,2,0,0,0,0,0,0,0,'Naz\'jar Spiritmender - In Combat - Cast \'Wrath\''),
(41139,0,1,0,0,0,100,0,22000,23000,14000,15000,0,11,76820,0,0,0,0,0,5,50,1,0,0,0,0,0,'Naz\'jar Spiritmender - In Combat - Cast \'Hex\''),
(41139,0,2,0,2,0,100,0,0,50,5000,5000,0,11,76813,0,0,0,0,0,1,0,0,0,0,0,0,0,'Naz\'jar Spiritmender - Between 0-50% Health - Cast \'Healing Wave\''),
-- Defiled Earth Rager (40023): Bludgeoning Strike, Meteor
(40023,0,0,0,0,0,100,0,4000,6000,10000,13000,0,11,76716,0,0,0,0,0,2,0,0,0,0,0,0,0,'Defiled Earth Rager - In Combat - Cast \'Bludgeoning Strike\''),
(40023,0,1,0,0,0,100,0,9000,12000,18000,22000,0,11,76717,0,0,0,0,0,5,60,1,0,0,0,0,0,'Defiled Earth Rager - In Combat - Cast \'Meteor\''),
-- Oathsworn Tamer (45097): Feral Spirit Link
(45097,0,0,0,0,0,100,0,4000,6000,40000,45000,0,11,84230,0,0,0,0,0,1,0,0,0,0,0,0,0,'Oathsworn Tamer - In Combat - Cast \'Feral Spirit Link\''),
-- Pygmy Brute (44896): Impale, Shockwave
(44896,0,1,0,0,0,100,0,4000,7000,14000,18000,0,11,83783,0,0,0,0,0,5,60,1,0,0,0,0,0,'Pygmy Brute - In Combat - Cast \'Impale\''),
(44896,0,2,0,0,0,100,0,9000,12000,16000,20000,0,11,83785,0,0,0,0,0,1,0,0,0,0,0,0,0,'Pygmy Brute - In Combat - Cast \'Shockwave\''),
-- Lesser Gargoyle (3869): Gargoyle Strike
(3869,0,0,0,0,0,100,0,2000,4000,8000,11000,0,11,91611,0,0,0,0,0,2,0,0,0,0,0,0,0,'Lesser Gargoyle - In Combat - Cast \'Gargoyle Strike\''),
-- Stone Sleeper (3870): Fear
(3870,0,0,0,0,0,100,0,6000,9000,16000,20000,0,11,30615,0,0,0,0,0,5,20,1,0,0,0,0,0,'Stone Sleeper - In Combat - Cast \'Fear\''),
-- Shadow Charger (3865): Charge, Fear
(3865,0,0,0,0,0,100,0,5000,8000,15000,18000,0,11,91309,0,0,0,0,0,28,45,1,0,0,0,0,0,'Shadow Charger - In Combat - Cast \'Charge\''),
(3865,0,1,0,0,0,100,0,7000,10000,20000,24000,0,11,29321,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shadow Charger - In Combat - Cast \'Fear\''),
-- Amani'shi Flame Caster (23596): Fireball Volley, Fire Blast, Blazing Haste
(23596,0,0,0,0,0,100,0,3000,5000,12000,15000,0,11,43240,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Flame Caster - In Combat - Cast \'Fireball Volley\''),
(23596,0,1,0,0,0,100,0,1000,2000,7000,10000,0,11,43245,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Flame Caster - In Combat - Cast \'Fire Blast\''),
(23596,0,2,0,2,0,100,1,0,40,0,0,0,11,43242,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Flame Caster - Between 0-40% Health - Cast \'Blazing Haste\' (No Repeat)'),
-- Amani'shi Medicine Man (23581): Lightning Bolt, Chain Heal, Healing Ward, Protective Ward
(23581,0,0,0,0,0,100,0,0,0,3400,4700,0,11,97474,64,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Medicine Man - In Combat - Cast \'Lightning Bolt\''),
(23581,0,1,0,74,0,100,0,0,75,40,8000,11000,11,42477,0,0,0,0,0,7,0,0,0,0,0,0,0,'Amani\'shi Medicine Man - On Friendly Between 0-75% Health - Cast \'Chain Heal\''),
(23581,0,2,0,0,0,100,0,8000,11000,35000,40000,0,11,42376,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Medicine Man - In Combat - Cast \'Healing Ward\''),
(23581,0,3,0,0,0,100,0,18000,22000,35000,40000,0,11,42478,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Medicine Man - In Combat - Cast \'Protective Ward\''),
-- Amani'shi Warbringer (23580): Cleave, Dismount Bear, Frenzy, Furious Roar
(23580,0,0,0,0,0,100,0,4000,6000,8000,11000,0,11,43273,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Warbringer - In Combat - Cast \'Cleave\''),
(23580,0,1,2,2,0,100,1,0,50,0,0,0,11,43274,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Warbringer - Between 0-50% Health - Cast \'Dismount Bear\' (No Repeat)'),
(23580,0,2,0,61,0,100,0,0,0,0,0,0,43,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Warbringer - Linked - Dismount'),
(23580,0,3,0,2,0,100,1,0,30,0,0,0,11,40743,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Warbringer - Between 0-30% Health - Cast \'Frenzy\' (No Repeat)'),
(23580,0,4,0,0,0,100,0,9000,12000,25000,30000,0,11,42496,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Warbringer - In Combat - Cast \'Furious Roar\''),
-- Amani'shi Axe Thrower (23542): Throw Axe, Axe Volley, Knockdown, Raptor Strike
(23542,0,0,0,0,0,100,0,2000,4000,8000,11000,0,11,42332,0,0,0,0,0,28,40,1,0,0,0,0,0,'Amani\'shi Axe Thrower - In Combat - Cast \'Throw Axe\''),
(23542,0,1,0,0,0,100,0,8000,11000,20000,25000,0,11,42359,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Axe Thrower - In Combat - Cast \'Axe Volley\''),
(23542,0,2,0,0,0,100,0,5000,8000,14000,18000,0,11,35011,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Axe Thrower - In Combat - Cast \'Knockdown\''),
(23542,0,3,0,0,0,100,0,3000,5000,8000,10000,0,11,31566,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Axe Thrower - In Combat - Cast \'Raptor Strike\''),
-- Amani'shi Tribesman (23582): Cyclone Strike, Kick
(23582,0,0,0,0,0,100,0,5000,8000,13000,16000,0,11,42495,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Tribesman - In Combat - Cast \'Cyclone Strike\''),
(23582,0,1,0,0,0,100,0,3000,5000,10000,14000,0,11,36033,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Tribesman - In Combat - Cast \'Kick\''),
-- Amani'shi Wind Walker (24179): Lightning Bolt, Frost Shock, Chain Heal
(24179,0,0,0,0,0,100,0,0,0,3400,4700,0,11,43526,64,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Wind Walker - In Combat - Cast \'Lightning Bolt\''),
(24179,0,1,0,0,0,100,0,5000,8000,12000,15000,0,11,43524,0,0,0,0,0,5,20,1,0,0,0,0,0,'Amani\'shi Wind Walker - In Combat - Cast \'Frost Shock\''),
(24179,0,2,0,74,0,100,0,0,70,40,10000,14000,11,43527,0,0,0,0,0,7,0,0,0,0,0,0,0,'Amani\'shi Wind Walker - On Friendly Between 0-70% Health - Cast \'Chain Heal\''),
-- Amani'shi Protector (24180): Mortal Strike, Piercing Howl, Cleave
(24180,0,0,0,0,0,100,0,4000,6000,10000,13000,0,11,43529,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Protector - In Combat - Cast \'Mortal Strike\''),
(24180,0,1,0,0,0,100,0,7000,10000,16000,20000,0,11,43530,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Protector - In Combat - Cast \'Piercing Howl\''),
(24180,0,2,0,0,0,100,0,3000,5000,7000,9000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Protector - In Combat - Cast \'Cleave\''),
-- Amani'shi Tempest (24549): Chain Lightning, Thunderclap
(24549,0,0,0,0,0,100,0,2000,4000,8000,11000,0,11,97496,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Tempest - In Combat - Cast \'Chain Lightning\''),
(24549,0,1,0,0,0,100,0,7000,10000,14000,18000,0,11,44033,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Tempest - In Combat - Cast \'Thunderclap\''),
-- Amani'shi Berserker (24374): Charge, Frenzy, Mighty Blow
(24374,0,0,0,0,0,100,0,2000,4000,45000,50000,0,11,97557,0,0,0,0,0,28,80,1,0,0,0,0,0,'Amani\'shi Berserker - In Combat - Cast \'Charge\''),
(24374,0,1,0,2,0,100,1,0,40,0,0,0,11,28747,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani\'shi Berserker - Between 0-40% Health - Cast \'Frenzy\' (No Repeat)'),
(24374,0,2,0,0,0,100,0,4000,6000,7000,9000,0,11,43673,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Berserker - In Combat - Cast \'Mighty Blow\''),
-- Amani'shi Handler (24065): Electrified Net, Tranquilizing Poison
(24065,0,0,0,0,0,100,0,5000,8000,15000,19000,0,11,43362,0,0,0,0,0,5,35,1,0,0,0,0,0,'Amani\'shi Handler - In Combat - Cast \'Electrified Net\''),
(24065,0,1,0,0,0,100,0,3000,5000,12000,16000,0,11,43364,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani\'shi Handler - In Combat - Cast \'Tranquilizing Poison\''),
-- Amani Crocolisk (24047): Infected Bite, Tail Swipe
(24047,0,0,0,0,0,100,0,3000,5000,9000,12000,0,11,43353,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani Crocolisk - In Combat - Cast \'Infected Bite\''),
(24047,0,1,0,0,0,100,0,7000,10000,14000,18000,0,11,43352,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani Crocolisk - In Combat - Cast \'Tail Swipe\''),
-- Tamed Amani Crocolisk (24138): Infected Bite, Tail Swipe
(24138,0,0,0,0,0,100,0,3000,5000,9000,12000,0,11,43353,0,0,0,0,0,2,0,0,0,0,0,0,0,'Tamed Amani Crocolisk - In Combat - Cast \'Infected Bite\''),
(24138,0,1,0,0,0,100,0,7000,10000,14000,18000,0,11,43352,0,0,0,0,0,2,0,0,0,0,0,0,0,'Tamed Amani Crocolisk - In Combat - Cast \'Tail Swipe\''),
-- Amani'shi Trainer (23774): Incite Frenzy, Sleep
(23774,0,0,0,0,0,100,0,5000,8000,20000,25000,0,11,43292,0,0,0,0,0,19,23834,40,0,0,0,0,0,'Amani\'shi Trainer - In Combat - Cast \'Incite Frenzy\''),
(23774,0,1,0,0,0,100,0,8000,11000,18000,22000,0,11,20989,0,0,0,0,0,6,30,1,0,0,0,0,0,'Amani\'shi Trainer - In Combat - Cast \'Sleep\''),
-- Amani Bear (23584): Crunch Armor, Enrage
(23584,0,0,0,0,0,100,0,4000,6000,10000,13000,0,11,42747,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani Bear - In Combat - Cast \'Crunch Armor\''),
(23584,0,1,0,2,0,100,1,0,40,0,0,0,11,42745,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani Bear - Between 0-40% Health - Cast \'Enrage\' (No Repeat)'),
-- Amani Bear Mount (24217): Crunch Armor of the Amani Bear, joins the fight after its rider dismounted (faction 44 is neutral)
(24217,0,0,0,0,0,100,0,4000,6000,10000,13000,0,11,42747,0,0,0,0,0,2,0,0,0,0,0,0,0,'Amani Bear Mount - In Combat - Cast \'Crunch Armor\''),
(24217,0,1,2,54,0,100,0,0,0,0,0,0,2,1890,0,0,0,0,0,1,0,0,0,0,0,0,0,'Amani Bear Mount - On Just Summoned - Set Faction 1890'),
(24217,0,2,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Amani Bear Mount - Linked - Start Attacking Closest Player'),
-- Gurubashi Bloodrager (52079): Bloody Strike
(52079,0,0,0,0,0,100,0,3000,5000,8000,11000,0,11,77558,0,0,0,0,0,2,0,0,0,0,0,0,0,'Gurubashi Bloodrager - In Combat - Cast \'Bloody Strike\''),
-- Gurubashi Master Chef (52392): Fish Slap, Full of Meat
(52392,0,0,0,0,0,100,0,3000,5000,10000,13000,0,11,79554,0,0,0,0,0,2,0,0,0,0,0,0,0,'Gurubashi Master Chef - In Combat - Cast \'Fish Slap\''),
(52392,0,1,0,0,0,100,0,10000,13000,20000,25000,0,11,81252,0,0,0,0,0,2,0,0,0,0,0,0,0,'Gurubashi Master Chef - In Combat - Cast \'Full of Meat\''),
-- Kaulema the Mover (52422): Mortal Strike
(52422,0,0,0,0,0,100,0,4000,6000,9000,12000,0,11,17547,0,0,0,0,0,2,0,0,0,0,0,0,0,'Kaulema the Mover - In Combat - Cast \'Mortal Strike\''),
-- Mor'Lek the Dismantler (52405): Frenzy
(52405,0,0,0,2,0,100,0,0,50,15000,20000,0,11,81173,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mor\'Lek the Dismantler - Between 0-50% Health - Cast \'Frenzy\''),
-- Gub (52440): Frenzy
(52440,0,0,0,2,0,100,0,0,50,15000,20000,0,11,81173,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gub - Between 0-50% Health - Cast \'Frenzy\''),
-- Tor-Tun (52414): Harden
(52414,0,0,0,0,0,100,0,6000,9000,25000,30000,0,11,79840,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tor-Tun - In Combat - Cast \'Harden\''),
-- Mortaxx (52438): Shadow Bolt Volley
(52438,0,0,0,0,0,100,0,4000,6000,9000,12000,0,11,17228,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mortaxx - In Combat - Cast \'Shadow Bolt Volley\''),
-- Florawing Hive Queen (52442): Venom Sting, Stinger Rage
(52442,0,0,0,0,0,100,0,3000,5000,10000,13000,0,11,5416,0,0,0,0,0,2,0,0,0,0,0,0,0,'Florawing Hive Queen - In Combat - Cast \'Venom Sting\''),
(52442,0,1,0,0,0,100,0,8000,11000,15000,19000,0,11,34392,0,0,0,0,0,1,0,0,0,0,0,0,0,'Florawing Hive Queen - In Combat - Cast \'Stinger Rage\''),
-- Time-Twisted Drake (54543): Flame Breath, Enrage
(54543,0,0,0,0,0,100,0,4000,6000,11000,14000,0,11,102135,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Drake - In Combat - Cast \'Flame Breath\''),
(54543,0,1,0,0,0,100,0,12000,15000,25000,30000,0,11,102134,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Drake - In Combat - Cast \'Enrage\''),
-- Time-Twisted Breaker (54552): Break Armor, Rupture Ground
(54552,0,0,0,0,0,100,0,4000,6000,9000,12000,0,11,102132,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Breaker - In Combat - Cast \'Break Armor\''),
(54552,0,1,0,0,0,100,0,10000,13000,20000,24000,0,11,102124,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Breaker - In Combat - Cast \'Rupture Ground\''),
-- Time-Twisted Seer (54553): Sear Flesh, Call Flames
(54553,0,0,0,0,0,100,0,2000,4000,8000,11000,0,11,102158,0,0,0,0,0,2,0,0,0,0,0,0,0,'Time-Twisted Seer - In Combat - Cast \'Sear Flesh\''),
(54553,0,1,0,0,0,100,0,10000,13000,22000,26000,0,11,102156,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Seer - In Combat - Cast \'Call Flames\''),
-- Call Flames (54585): the search for the nearby flames
(54585,0,0,0,54,0,100,0,0,0,0,0,0,11,102153,0,0,0,0,0,1,0,0,0,0,0,0,0,'Call Flames - On Just Summoned - Cast \'Call Flames\''),
-- Undying Flame (54550): movement to the Time-Twisted Seer that calls them
(54550,0,0,0,8,0,100,0,102153,0,5000,5000,0,69,0,0,0,2,0,0,7,0,0,0,0,0,0,0,'Undying Flame - On Spellhit - Move To Invoker (Contact Distance 2)'),
-- Infinite Warden (54923): Void Strike, Void Shield
(54923,0,0,0,0,0,100,0,3000,5000,8000,11000,0,11,102598,0,0,0,0,0,2,0,0,0,0,0,0,0,'Infinite Warden - In Combat - Cast \'Void Strike\''),
(54923,0,1,0,0,0,100,0,9000,12000,20000,24000,0,11,102599,0,0,0,0,0,1,0,0,0,0,0,0,0,'Infinite Warden - In Combat - Cast \'Void Shield\''),
-- Infinite Suppressor (54920): Arcane Wave, Temporal Vortex
(54920,0,0,0,0,0,100,0,0,1000,4500,6000,0,11,102601,64,0,0,0,0,2,0,0,0,0,0,0,0,'Infinite Suppressor - In Combat - Cast \'Arcane Wave\''),
(54920,0,1,0,0,0,100,0,8000,11000,18000,22000,0,11,102600,0,0,0,0,0,5,45,1,0,0,0,0,0,'Infinite Suppressor - In Combat - Cast \'Temporal Vortex\''),
-- Time-Twisted Footman (54687): Thunderclap, Shield Bash, Shield Wall
(54687,0,0,0,0,0,100,0,4000,6000,12000,15000,0,11,101820,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Footman - In Combat - Cast \'Thunderclap\''),
(54687,0,1,0,0,0,100,0,7000,10000,14000,18000,0,11,101817,0,0,0,0,0,2,0,0,0,0,0,0,0,'Time-Twisted Footman - In Combat - Cast \'Shield Bash\''),
(54687,0,2,0,0,0,100,0,10000,13000,18000,22000,0,11,101811,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Footman - In Combat - Cast \'Shield Wall\''),
-- Time-Twisted Priest (54690): Power Word: Shield, Fountain of Light
(54690,0,0,0,2,0,100,0,0,80,30000,35000,0,11,102409,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Priest - Between 0-80% Health - Cast \'Power Word: Shield\''),
(54690,0,1,0,0,0,100,0,6000,9000,35000,40000,0,11,102405,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Priest - In Combat - Cast \'Fountain of Light\''),
-- Time-Twisted Rifleman (54693): Shoot, Multi-Shot
(54693,0,0,0,0,0,100,0,0,1000,3000,4000,0,11,102410,64,0,0,0,0,2,0,0,0,0,0,0,0,'Time-Twisted Rifleman - In Combat - Cast \'Shoot\''),
(54693,0,1,0,0,0,100,0,7000,10000,12000,16000,0,11,102411,0,0,0,0,0,2,0,0,0,0,0,0,0,'Time-Twisted Rifleman - In Combat - Cast \'Multi-Shot\''),
-- Time-Twisted Sorceress (54691): Arcane Blast, Blink
(54691,0,0,0,0,0,100,0,0,1000,3500,4500,0,11,101816,64,0,0,0,0,2,0,0,0,0,0,0,0,'Time-Twisted Sorceress - In Combat - Cast \'Arcane Blast\''),
(54691,0,1,0,0,0,100,0,9000,12000,18000,22000,0,11,101812,0,0,0,0,0,1,0,0,0,0,0,0,0,'Time-Twisted Sorceress - In Combat - Cast \'Blink\''),
-- Corrupted Arcanist (55654): Arcane Annihilation, Infinite Mana
(55654,0,0,0,0,0,100,0,0,1000,3500,4500,0,11,107865,64,0,0,0,0,2,0,0,0,0,0,0,0,'Corrupted Arcanist - In Combat - Cast \'Arcane Annihilation\''),
(55654,0,1,0,3,0,100,0,0,10,15000,20000,0,11,107880,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corrupted Arcanist - Between 0-10% Mana - Cast \'Infinite Mana\''),
-- Enchanted Highmistress (54589): Fireball, Firebomb
(54589,0,0,0,0,0,100,0,0,1000,3400,4700,0,11,102265,64,0,0,0,0,2,0,0,0,0,0,0,0,'Enchanted Highmistress - In Combat - Cast \'Fireball\''),
(54589,0,1,0,0,0,100,0,6000,9000,12000,16000,0,11,102263,0,0,0,0,0,5,45,1,0,0,0,0,0,'Enchanted Highmistress - In Combat - Cast \'Firebomb\''),
-- Enchanted Highmistress (56579): Frostbolt, Blizzard
(56579,0,0,0,0,0,100,0,0,1000,3400,4700,0,11,102266,64,0,0,0,0,2,0,0,0,0,0,0,0,'Enchanted Highmistress - In Combat - Cast \'Frostbolt\''),
(56579,0,1,0,0,0,100,0,7000,10000,18000,22000,0,11,102267,0,0,0,0,0,5,30,1,0,0,0,0,0,'Enchanted Highmistress - In Combat - Cast \'Blizzard\''),
-- Eternal Champion (54612): Shimmering Strike, Queen's Blade
(54612,0,0,0,0,0,100,0,2000,4000,5000,7000,0,11,102257,0,0,0,0,0,1,0,0,0,0,0,0,0,'Eternal Champion - In Combat - Cast \'Shimmering Strike\''),
(54612,0,1,0,0,0,100,0,5000,7000,8000,11000,0,11,102260,0,0,0,0,0,2,0,0,0,0,0,0,0,'Eternal Champion - In Combat - Cast \'Queen\'s Blade\''),
-- Legion Demon (55503): Strike Fear, Crushing Leap
(55503,0,0,0,0,0,100,0,4000,6000,16000,20000,0,11,103913,0,0,0,0,0,1,0,0,0,0,0,0,0,'Legion Demon - In Combat - Cast \'Strike Fear\''),
(55503,0,1,0,0,0,100,0,8000,11000,15000,19000,0,11,108479,0,0,0,0,0,1,0,0,0,0,0,0,0,'Legion Demon - In Combat - Cast \'Crushing Leap\''),
-- Crystalline Elemental (55559): Impale
(55559,0,0,0,0,0,100,0,2000,4000,9000,12000,0,11,104019,0,0,0,0,0,5,50,1,0,0,0,0,0,'Crystalline Elemental - In Combat - Cast \'Impale\'');
-- Empowering Flames (41045): the circle of Empowering Twilight had no effect
UPDATE `creature_template_addon` SET `auras`='76692' WHERE `entry`=41045;
-- Fissure (41091): the fissure of Rock Smash did no damage
UPDATE `creature_template_addon` SET `auras`='76785' WHERE `entry`=41091;
-- Amani Healing Ward (23757): the Healing Ward did not heal
UPDATE `creature_template_addon` SET `auras`='42375' WHERE `entry`=23757;
-- Amani Protective Ward (23822): the Protective Ward did not protect
UPDATE `creature_template_addon` SET `auras`='42480' WHERE `entry`=23822;
-- Ruptured Ground (54566): the ruptured ground did no damage
UPDATE `creature_template_addon` SET `auras`='102128' WHERE `entry`=54566;
-- Fountain of Light (54795): the Fountain of Light did not heal
UPDATE `creature_template_addon` SET `auras`='102406' WHERE `entry`=54795;
-- Helpers of these skills: ground effects which nobody can select, attack or be attacked by
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|0x2000000,`AIName`='NullCreatureAI' WHERE `entry` IN (41045,41091,54566) AND `ScriptName`='';
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|0x2000000 WHERE `entry`=54585;
-- Skills with an entry target need the entry: Feed Pet (Twilight Drake), Absorb Water/Fire/Thunder and the buffs they give (they kill
-- the enslaved elemental), Call Flames (Undying Flame)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (76816,90872,76029,76036,76068,76095,76097,102153);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,76816,0,0,31,0,3,41095,0,0,0,0,'','Feed Pet - Target Twilight Drake'),
(13,1,76816,0,0,36,0,0,0,0,0,0,0,'','Feed Pet - Target is alive'),
(13,3,90872,0,0,31,0,3,41095,0,0,0,0,'','Feed Pet (heroic) - Target Twilight Drake'),
(13,3,90872,0,0,36,0,0,0,0,0,0,0,'','Feed Pet (heroic) - Target is alive'),
(13,1,76029,0,0,31,0,3,39961,0,0,0,0,'','Absorb Water - Target Enslaved Water Spirit'),
(13,1,76029,0,0,36,0,0,0,0,0,0,0,'','Absorb Water - Target is alive'),
(13,2,76036,0,0,31,0,3,39961,0,0,0,0,'','Water Infused Blades - Kills Enslaved Water Spirit'),
(13,7,76068,0,0,31,0,3,39892,0,0,0,0,'','Absorb Fire - Target Enslaved Burning Ember'),
(13,7,76068,0,0,36,0,0,0,0,0,0,0,'','Absorb Fire - Target is alive'),
(13,1,76095,0,0,31,0,3,40269,0,0,0,0,'','Absorb Thunder - Target Enslaved Thunder Spirit'),
(13,1,76095,0,0,36,0,0,0,0,0,0,0,'','Absorb Thunder - Target is alive'),
(13,2,76097,0,0,31,0,3,40269,0,0,0,0,'','Lightning Cloud - Kills Enslaved Thunder Spirit'),
(13,1,102153,0,0,31,0,3,54550,0,0,0,0,'','Call Flames - Target Undying Flame');
-- Meat Grinder is followed by Dizzy, Windwalk rushes to every enemy nearby, Conjure Twisted Visage summons a visage every 0.5 sec, Shadow Weave hits everybody in front of the caster
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_grim_batol_conjure_twisted_visage','spell_grim_batol_meat_grinder','spell_grim_batol_windwalk','spell_grim_batol_shadow_weave');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(76411,'spell_grim_batol_meat_grinder'),
(90665,'spell_grim_batol_meat_grinder'),
(76557,'spell_grim_batol_windwalk'),
(76626,'spell_grim_batol_conjure_twisted_visage'),
(90695,'spell_grim_batol_conjure_twisted_visage'),
(90673,'spell_grim_batol_shadow_weave');
-- Undying Flame (End Time): the tick of the fire (102056) is a dummy which has to apply Scorch (102057), the flames did no damage at all
DELETE FROM `spell_script_names` WHERE `spell_id`=102056 AND `ScriptName`='spell_end_time_scorch';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(102056,'spell_end_time_scorch');
-- Hour of Twilight, Thrall 54971: his aura triggers the dummy 108436 every 3 sec, which was sent to every creature of the map and
-- did nothing. It selects Archbishop Benedictus and starts Lava Burst (108442, 2.5 sec cast, no threat).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=108436;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,108436,0,0,31,0,3,54938,0,0,0,0,'','Lava Burst - Target Archbishop Benedictus');
DELETE FROM `spell_script_names` WHERE `spell_id`=108436 AND `ScriptName`='spell_benedictus_thrall_lava_burst';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(108436,'spell_benedictus_thrall_lava_burst');
-- Corrupted Lightning Totem 24224: the one of Daakara is summoned as a real totem, which never has a threat list or a victim in the
-- core, so his Lightning (43301) never started. It is cast every 2-4 sec (unchanged timer) on the nearest player within its range of
-- 30 yards, no matter if the totem is in combat. The totem of Halazzi uses the same row.
UPDATE `smart_scripts` SET `event_type`=60,`target_type`=25,`target_param1`=30,`target_param2`=1,`comment`='Corrupted Lightning Totem - On Update - Cast \'Lightning\'' WHERE `entryorguid`=24224 AND `source_type`=0 AND `id`=0 AND `link`=0;
-- Corborus 43438: while he is submerged Rock Borers emerge at the location of a random player (Dungeon Journal). Summon Beetle (82190)
-- had no script and reached every player each second, so a group of five got 130 Rock Borers per phase instead of 26.
DELETE FROM `spell_script_names` WHERE `spell_id`=82190 AND `ScriptName`='spell_corborus_summon_beetle';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(82190,'spell_corborus_summon_beetle');
-- Temple Runecaster 48140 and Zandalari Hierophant 52958: Rune of Healing, Hallowed Ground and Ancient Guardian used the SmartAI target
-- 'closest friendly', whose core check rejects every creature, so they were never cast even with an injured ally next to the caster.
-- They now use the event for an injured ally (range and repeat timers unchanged, the limit of 80% health is an estimate).
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=80,`event_param3`=30,`event_param4`=33000,`event_param5`=35000,`target_type`=7,`target_param1`=0,`comment`='Temple Runecaster - On Friendly Between 0-80% Health - Cast \'Rune of Healing\'' WHERE `entryorguid`=48140 AND `source_type`=0 AND `id`=2 AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=80,`event_param3`=20,`event_param4`=22000,`event_param5`=23000,`target_type`=7,`target_param1`=0,`comment`='Zandalari Hierophant - On Friendly Between 0-80% Health - Cast \'Hallowed Ground\'' WHERE `entryorguid`=52958 AND `source_type`=0 AND `id`=1 AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=80,`event_param3`=20,`event_param4`=30000,`event_param5`=31000,`target_type`=7,`target_param1`=0,`comment`='Zandalari Hierophant - On Friendly Between 0-80% Health (Phase 2) - Cast \'Ancient Guardian\'' WHERE `entryorguid`=52958 AND `source_type`=0 AND `id`=6 AND `link`=0;
