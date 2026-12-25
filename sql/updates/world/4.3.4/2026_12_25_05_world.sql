-- Creature skills of the Burning Crusade raids

-- Karazhan: the Arcane Anomaly's Blink (29883) only has a dummy effect which has to teleport the caster to a random enemy.
-- Brittle Bones (32441) of the Skeletal Waiter is a dummy aura which has to rattle the target from time to time (interval and chance are estimates).
DELETE FROM `spell_script_names` WHERE `spell_id` IN (29883,32441) AND `ScriptName` IN ('spell_karazhan_blink','spell_karazhan_brittle_bones');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(29883,'spell_karazhan_blink'),
(32441,'spell_karazhan_brittle_bones');

-- Mana Warp: the second part of Warp Breach (37079) was limited to the second raid difficulty, which Karazhan does not have.
UPDATE `smart_scripts` SET `event_flags`=3 WHERE `entryorguid`=16530 AND `source_type`=0 AND `id`=1 AND `link`=0;

-- Phase Hound: Phasing Invisibility (32942) cannot be cast during combat, but its only event was a combat timer.
-- It is used outside of combat and ends with the pull, like the script of the Warp Stalker (18464) does it.
DELETE FROM `smart_scripts` WHERE `entryorguid`=16178 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`target_type`,`comment`) VALUES
(16178,0,0,0,11,0,100,2,0,0,0,0,11,32942,1,'Phase Hound - On Respawn - Cast ''Phasing Invisibility'' (Normal Dungeon)'),
(16178,0,1,0,4,0,100,2,0,0,0,0,28,32942,1,'Phase Hound - On Aggro - Remove Aura ''Phasing Invisibility'' (Normal Dungeon)'),
(16178,0,2,0,7,0,100,2,0,0,0,0,11,32942,1,'Phase Hound - On Evade - Cast ''Phasing Invisibility'' (Normal Dungeon)');

-- Archimonde: the Soul Charges (32045, 32051, 32052) are cast by the killed player on a nearby creature, but nothing said on which one.
-- Without it no charge was ever collected and Unleash Soul was never used.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry` IN (32045,32051,32052);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,32045,0,0,31,0,3,17968,0,0,0,0,'','Soul Charge (yellow) - Target Archimonde'),
(13,1,32051,0,0,31,0,3,17968,0,0,0,0,'','Soul Charge (green) - Target Archimonde'),
(13,1,32052,0,0,31,0,3,17968,0,0,0,0,'','Soul Charge (red) - Target Archimonde');

-- Archimonde: the target of his channel on the World Tree (22418) was spawned thousands of yards outside of the raid.
-- He never channeled and never punished a fight too close to the tree (75 yards). The position is an estimate.
UPDATE `creature` SET `position_x`=5503.713,`position_y`=-3523.436,`position_z`=1608.781 WHERE `guid`=6747 AND `id`=22418;

-- ############ Serpentshrine Cavern (548) ############
-- Tidewalker Shaman, Greyheart Nether-Mage, Serpentshrine Lurker: the one-time casts at 0 ms on the victim were used up before
-- the creature had a victim (called for help or hit from afar), so Chain Lightning, Cone of Cold and Poison Bolt Volley never happened.
UPDATE `smart_scripts` SET `event_param1`=1000, `event_param2`=1000 WHERE `source_type`=0 AND `link`=0 AND ((`entryorguid`=21226 AND `id`=1) OR (`entryorguid`=21230 AND `id`=2) OR (`entryorguid`=21863 AND `id`=0));
-- Nether-Mage Blink, Rancid Mushroom, Initial/Rampant Infection: script effects without a script, nothing happened
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_serpentshrine_blink','spell_serpentshrine_rancid_mushroom','spell_serpentshrine_rampant_infection','spell_serpentshrine_infection_aura');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(38642,'spell_serpentshrine_blink'),
(38650,'spell_serpentshrine_rancid_mushroom'),
(39042,'spell_serpentshrine_rampant_infection'),
(39032,'spell_serpentshrine_infection_aura'),
(39042,'spell_serpentshrine_infection_aura');
-- Tidal Surge (Caribdis, Karathress): the caster knocked himself up and tried to freeze himself, each hit player has to do it
UPDATE `spell_scripts` SET `datalong2`=2 WHERE `id`=38358 AND `effIndex`=1 AND `command`=15 AND `datalong`=38353;
-- The Lurker Below: flagged as "water only" (0x40000), so every player on the platforms counted as unreachable: he was never engaged
-- and used none of his abilities. He is rooted anyway (0x100).
UPDATE `creature_template` SET `StaticFlags`=`StaticFlags` & ~0x40000 WHERE `entry`=21217;
-- Rancid Mushroom: a passive trigger never enters combat, so its Spore Cloud never came. It bursts after a second and is gone
-- when the cloud ends (20 s); the first second is an estimate.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=22250;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22250,0,0,0,60,0,100,1,1000,1000,0,0,0,11,38652,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rancid Mushroom - On Update - Cast \'Spore Cloud\' (No Repeat)'),
(22250,0,1,0,60,0,100,1,21000,21000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rancid Mushroom - On Update - Despawn (No Repeat)');

-- ############ The Eye (550) ############
-- Kael'thas: Nether Vapor was never summoned (script effect without a script), the clouds had no aura;
-- his Mind Control has no target limit and took the whole raid.
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_kael_summon_nether_vapor','spell_kael_mind_control');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(35865,'spell_kael_summon_nether_vapor'),
(36797,'spell_kael_mind_control');
UPDATE `creature_template_addon` SET `auras`='35858' WHERE `entry`=21002;
-- Tempest-Smith 'Power Up' and Crystalcore Mechanic 'Recharge' strengthen and repair golems. Both exclude the caster,
-- but were cast on the caster and always failed. Targets: the nearest Crystalcore Devastator and Crystalcore Sentinel.
UPDATE `smart_scripts` SET `target_type`=19, `target_param1`=20040, `target_param2`=100 WHERE `source_type`=0 AND `link`=0 AND `entryorguid`=20042 AND `id`=2 AND `action_param1`=37112;
UPDATE `smart_scripts` SET `target_type`=19, `target_param1`=20040, `target_param2`=100 WHERE `source_type`=0 AND `link`=0 AND `entryorguid`=20052 AND `id`=1 AND `action_param1`=37121;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `link`=0 AND ((`entryorguid`=20042 AND `id`=4) OR (`entryorguid`=20052 AND `id`=2));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20042,0,4,0,0,0,100,2,30000,30000,45000,65000,0,11,37112,0,0,0,0,0,19,20041,100,0,0,0,0,0,'Tempest-Smith - In Combat - Cast \'Power Up\' (Normal Dungeon)'),
(20052,0,2,0,1,0,100,2,15000,15000,20000,40000,0,11,37121,0,0,0,0,0,19,20041,100,0,0,0,0,0,'Crystalcore Mechanic - Out of Combat - Cast \'Recharge\' (Normal Dungeon)');
-- Kael'thas' weapons had no abilities at all. The spells are the block made for them in the client data
-- (36979-36991; 36982, 36983, 36985 and 36991 were already named in creature_template); all timers are estimates.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (21268,21269,21270,21271,21272,21273,21274) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (21268,21269,21270,21271,21272,21273,21274);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(21268,0,0,0,0,0,100,0,2000,4000,3000,4000,0,11,36980,0,0,0,0,0,2,0,0,0,0,0,0,0,'Netherstrand Longbow - In Combat - Cast \'Shoot\''),
(21268,0,1,0,0,0,100,0,5000,8000,12000,16000,0,11,36979,0,0,0,0,0,5,0,0,0,0,0,0,0,'Netherstrand Longbow - In Combat - Cast \'Multi-Shot\''),
(21269,0,0,0,0,0,100,0,5000,8000,15000,20000,0,11,36981,0,0,0,0,0,1,0,0,0,0,0,0,0,'Devastation - In Combat - Cast \'Whirlwind\''),
(21270,0,0,0,74,0,100,0,1,85,40,8000,12000,11,36983,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cosmic Infuser - On Friendly Between 1-85% Health - Cast \'Heal\''),
(21270,0,1,0,0,0,100,0,5000,9000,9000,14000,0,11,36985,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cosmic Infuser - In Combat - Cast \'Holy Nova\''),
(21271,0,0,0,0,0,100,0,4000,7000,8000,12000,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,'Infinity Blades - In Combat - Cast \'Thrash\''),
(21272,0,0,0,0,0,100,0,3000,5000,6000,9000,0,11,36991,0,0,0,0,0,2,0,0,0,0,0,0,0,'Warp Slicer - In Combat - Cast \'Rend\''),
(21273,0,0,0,0,0,100,0,4000,7000,8000,12000,0,11,36988,0,0,0,0,0,2,0,0,0,0,0,0,0,'Phaseshift Bulwark - In Combat - Cast \'Shield Bash\''),
(21274,0,0,0,0,0,100,0,1000,2000,3000,4000,0,11,36990,0,0,0,0,0,2,0,0,0,0,0,0,0,'Staff of Disintegration - In Combat - Cast \'Frostbolt\''),
(21274,0,1,0,9,0,100,0,0,10,12000,16000,0,11,36989,0,0,0,0,0,1,0,0,0,0,0,0,0,'Staff of Disintegration - Within 0-10 Range - Cast \'Frost Nova\'');

-- ===== Black Temple =====
-- Shade of Akama: the attackers of the last phase were neutral to Akama (faction 16). Their threat entry stayed offline,
-- so they stood next to him without ever using an ability. 1847 is the faction of the Ashtongue Defender of the same event.
UPDATE `creature_template` SET `faction`=1847 WHERE `entry` IN (23318,23523,23524);
-- Bonechewer Shield Disciple, Bonechewer Blood Prophet, Mutant War Hound: the template carried UNIT_FLAG_UNINTERACTIBLE of the
-- decorative corpses (which have their own flags in `creature`), so players could not target the living ones.
UPDATE `creature_template` SET `unit_flags`=64 WHERE `entry` IN (23236,23237);
UPDATE `creature_template` SET `unit_flags`=0 WHERE `entry`=23232;
-- Bonechewer Brawler, Bonechewer Blade Fury: two one-handed weapons and Dual Wield (30798), but no offhand attacks (CREATURE_FLAG_EXTRA_USE_OFFHAND_ATTACK).
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|0x800 WHERE `entry` IN (23222,23235);
-- Bonechewer Blood Prophet: there is no victim yet when the aggro event runs, so Prophecy of Blood failed with 'bad targets'.
UPDATE `smart_scripts` SET `target_type`=7 WHERE `entryorguid`=23237 AND `source_type`=0 AND `id`=0;
-- Shadowmoon Deathshaper: 40169 (Simon Game) is a typo for 41069 Shadow Bolt.
UPDATE `smart_scripts` SET `action_param1`=41069, `comment`='Shadowmoon Deathshaper - In Combat - Cast \'Shadow Bolt\' (Normal Dungeon)' WHERE `entryorguid`=22882 AND `source_type`=0 AND `id`=0;
-- Coilskar General: Free Friend was cast on himself on a timer. It frees an ally from crowd control.
UPDATE `smart_scripts` SET `event_type`=15, `event_param1`=50, `event_param2`=10000, `event_param3`=15000, `event_param4`=0, `event_chance`=100, `target_type`=7, `comment`='Coilskar General - On Friendly Crowd Controlled - Cast \'Free Friend\' (Normal Dungeon)' WHERE `entryorguid`=22873 AND `source_type`=0 AND `id`=1;
-- Sisters of Pain and Pleasure never bound themselves together (Shared Bonds, spell and conditions exist). On aggro: estimate.
-- Kick, Shield Bash, Wing Clip and Frenzy are spells of these creatures in creature_template that were never used. All timers are estimates.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=22956 AND `id`=4) OR (`entryorguid`=22964 AND `id`=3) OR (`entryorguid`=22959 AND `id`=1) OR (`entryorguid`=23236 AND `id`=2) OR (`entryorguid`=23018 AND `id`=5) OR (`entryorguid`=23222 AND `id`=2));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22956,0,4,0,4,0,100,0,0,0,0,0,0,11,41362,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sister of Pain - On Aggro - Cast \'Shared Bonds\''),
(22964,0,3,0,4,0,100,0,0,0,0,0,0,11,41362,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sister of Pleasure - On Aggro - Cast \'Shared Bonds\''),
(22959,0,1,0,0,0,100,0,8000,12000,12000,18000,0,11,41395,0,0,0,0,0,2,0,0,0,0,0,0,0,'Spellbound Attendant - In Combat - Cast \'Kick\''),
(23236,0,2,0,0,0,100,0,8000,12000,15000,20000,0,11,41197,0,0,0,0,0,2,0,0,0,0,0,0,0,'Bonechewer Shield Disciple - In Combat - Cast \'Shield Bash\''),
(23018,0,5,0,9,0,100,0,0,5,10000,15000,0,11,32908,0,0,0,0,0,2,0,0,0,0,0,0,0,'Shadowmoon Houndmaster - Within 0-5 Range - Cast \'Wing Clip\''),
(23222,0,2,0,2,0,100,1,0,30,0,0,0,11,8269,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bonechewer Brawler - Between 0-30% Health - Cast \'Frenzy\'');
-- Raise Dead (41071): the entry targets had no conditions, so the spell raised skeletons from living players. Only dead creatures are valid.
-- Fixate (40085, Harpooner's Mark): only Dragon Turtles attack the marked target.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (41071,40085);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,41071,0,0,31,0,3,0,0,0,0,0,'','Raise Dead - Target creature'),
(13,7,41071,0,0,36,0,0,0,0,1,0,0,'','Raise Dead - Target must be dead'),
(13,1,40085,0,0,31,0,3,22885,0,0,0,0,'','Fixate - Target Dragon Turtle');
-- Shared Bonds (41362): without a condition for the caster each sister bound herself to herself.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=41362 AND `ConditionTarget`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,41362,0,0,31,1,3,22964,0,0,0,0,'','Shared Bonds - Caster Sister of Pleasure'),
(13,1,41362,0,1,31,1,3,22956,0,0,0,0,'','Shared Bonds - Caster Sister of Pain');
-- Spell effects that only do something in a script: Summon Shadowfiends, Bloodbolt, Free Friend, Harpooner's Mark, Fixate, Raise Dead (one skeleton per corpse),
-- Curse of the Bleakheart (stun every 5 seconds with a chance of 20%: estimate), Skeleton Shot, Shared Bonds
DELETE FROM `spell_script_names` WHERE `spell_id` IN (39649,41072,40081,40084,40892,41071,41170,41171,41362);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(39649,'spell_black_temple_trigger_effect_value'),
(41072,'spell_black_temple_trigger_effect_value'),
(40081,'spell_coilskar_general_free_friend'),
(40084,'spell_coilskar_harpooner_mark'),
(40892,'spell_dragonmaw_wyrmcaller_fixate'),
(41071,'spell_shadowmoon_deathshaper_raise_dead'),
(41170,'spell_illidari_heartseeker_curse_of_the_bleakheart'),
(41171,'spell_illidari_heartseeker_skeleton_shot'),
(41362,'spell_sister_of_pain_shared_bonds');

-- ===== Sunwell Plateau =====
-- Felmyst: CREATURE_FLAG_EXTRA_TRIGGER made the boss invisible, passive and not selectable, the encounter could not be fought.
UPDATE `creature_template` SET `flags_extra`=`flags_extra`&~0x80 WHERE `entry`=25038;
-- Shadowsword Soulbinder: the summons had targets that do not exist at that moment (party of the attacker, threat list out of combat).
UPDATE `smart_scripts` SET `target_type`=1 WHERE `entryorguid`=25373 AND `source_type`=0 AND `id` IN (3,4);
-- Chaos Gazer: Drain Life was tried once in the first moment of the fight, when there is no second target yet. The first timer is an estimate.
UPDATE `smart_scripts` SET `event_flags`=2, `event_param1`=10000, `event_param2`=10000 WHERE `entryorguid`=25595 AND `source_type`=0 AND `id`=3;
-- Spell effects that only do something in a script: Blink, Cataclysm Breath, Burn (spreads to players within 2 yards), Stomp (removes Burn)
DELETE FROM `spell_script_names` WHERE `spell_id` IN (46573,46292,45151,45185);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(46573,'spell_sunblade_arch_mage_blink'),
(46292,'spell_cataclysm_hound_cataclysm_breath'),
(45151,'spell_brutallus_burn_spread'),
(45185,'spell_brutallus_stomp');
-- Entropius: Negative Energy (46289) picks its target in a script, which casts the damage spell 46285. One target per second is an estimate.
DELETE FROM `spell_script_names` WHERE `spell_id`=46289;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(46289,'spell_entropius_negative_energy');
-- Karazhan, Magtheridon's Lair, Serpentshrine and The Eye trash: abilities that the creatures know (creature_template.spell1-8) but that no script used.
-- All timers are estimates, modelled on the other abilities of the same creatures.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND (`entryorguid`,`id`) IN ((16389,2),(16410,2),(16411,4),(16424,3),(16424,4),(16459,9),(16471,5),(16595,2),(18829,6),(21220,1),(21220,2),(21220,3),(21301,1),(21227,3),(21230,12),(21232,1),(20041,3));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16389,0,2,0,0,0,100,2,3000,6000,6000,9000,0,11,29618,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spectral Apprentice - In Combat - Cast ''Searing Brand'''),
(16410,0,2,0,0,0,100,2,4000,6000,15000,18000,0,11,29578,0,0,0,0,0,2,0,0,0,0,0,0,0,'Spectral Retainer - In Combat - Cast ''Rend'''),
(16411,0,4,0,0,0,100,2,5000,8000,12000,16000,0,11,29667,0,0,0,0,0,2,0,0,0,0,0,0,0,'Spectral Chef - In Combat - Cast ''Hamstring'''),
(16424,0,3,0,9,0,100,2,5,30,2000,3000,0,11,29575,0,0,0,0,0,2,0,0,0,0,0,0,0,'Spectral Sentry - Within 5-30 Range - Cast ''Shoot'''),
(16424,0,4,0,0,0,100,2,6000,9000,9000,12000,0,11,29576,0,0,0,0,0,5,0,0,0,0,0,0,0,'Spectral Sentry - In Combat - Cast ''Multi-Shot'''),
(16459,0,9,0,2,0,100,2,0,50,15000,20000,0,11,29505,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wanton Hostess - Between 0-50% Health - Cast ''Banshee Shriek'''),
(16471,0,5,0,0,0,100,2,9000,12000,18000,24000,0,11,29661,0,0,0,0,0,6,0,0,0,0,0,0,0,'Skeletal Usher - In Combat - Cast ''Magnetic Pull'''),
(16595,0,2,0,0,0,100,2,6000,9000,10000,15000,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fleshbeast - In Combat - Cast ''Thrash'''),
(18829,0,6,0,0,0,100,2,10000,15000,25000,30000,0,11,30530,0,0,0,0,0,6,0,0,0,0,0,0,0,'Hellfire Warder - In Combat - Cast ''Fear'''),
(21220,0,1,0,14,0,100,2,40000,40,12000,15000,0,11,38580,0,0,0,0,0,7,0,0,0,0,0,0,0,'Coilfang Priestess - Friendly Missing 40000 Health - Cast ''Greater Heal'''),
(21220,0,2,0,0,0,100,2,1000,2000,4000,6000,0,11,38582,0,0,0,0,0,2,0,0,0,0,0,0,0,'Coilfang Priestess - In Combat - Cast ''Holy Smite'''),
(21220,0,3,0,0,0,100,2,5000,8000,10000,15000,0,11,38585,0,0,0,0,0,5,0,0,0,0,0,0,0,'Coilfang Priestess - In Combat - Cast ''Holy Fire'''),
(21301,0,1,0,0,0,100,2,5000,8000,12000,15000,0,11,38591,0,0,0,0,0,2,0,0,0,0,0,0,0,'Coilfang Shatterer - In Combat - Cast ''Shatter Armor'''),
(21227,0,3,0,0,0,100,2,6000,9000,12000,18000,0,11,39061,0,0,0,0,0,6,0,0,0,0,0,0,0,'Tidewalker Harpooner - In Combat - Cast ''Impale'''),
(21230,0,12,0,0,2,100,2,5000,8000,12000,16000,0,11,38633,0,0,0,0,0,1,0,0,0,0,0,0,0,'Greyheart Nether-Mage - In Combat - Cast ''Arcane Volley'' (Phase 2)'),
(21232,0,1,0,4,0,100,3,0,0,0,0,0,11,42459,0,0,0,0,0,1,0,0,0,0,0,0,0,'Greyheart Skulker - On Aggro - Cast ''Dual Wield'''),
(20041,0,3,0,0,0,100,2,8000,12000,15000,20000,0,11,39425,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crystalcore Sentinel - In Combat - Cast ''Trample''');
-- Greyheart Nether-Mage: he chooses one of three schools (random phase), but no spell was bound to a phase, every mage used all of them.
-- With only one school the fire mage needs a filler like the Frostbolt of the frost mage (timers are estimates).
UPDATE `smart_scripts` SET `event_phase_mask`=1 WHERE `entryorguid`=21230 AND `source_type`=0 AND `id` IN (1,2,3);
UPDATE `smart_scripts` SET `event_phase_mask`=2 WHERE `entryorguid`=21230 AND `source_type`=0 AND `id` IN (4,5);
UPDATE `smart_scripts` SET `event_phase_mask`=4 WHERE `entryorguid`=21230 AND `source_type`=0 AND `id` IN (8,9,10,11);
UPDATE `smart_scripts` SET `event_param3`=3000, `event_param4`=6400 WHERE `entryorguid`=21230 AND `source_type`=0 AND `id`=8;
UPDATE `smart_scripts` SET `event_param3`=12000, `event_param4`=16000 WHERE `entryorguid`=21230 AND `source_type`=0 AND `id`=9;
-- Bloodwarder Marshal: used the single hit that his Whirlwind (36132) triggers every second instead of the Whirlwind itself.
UPDATE `smart_scripts` SET `action_param1`=36132 WHERE `entryorguid`=20035 AND `source_type`=0 AND `id`=1;
-- Crimson Hand Blood Knight: Hammer of Wrath waited for a target with exactly 20% health, Renew went to every creature next to him
-- instead of the wounded ally, and Cleanse searched for a controlled ally within 0 yards. Radius and timer of Cleanse are estimates.
UPDATE `smart_scripts` SET `event_param1`=0, `event_param2`=20, `comment`='Crimson Hand Blood Knight - Target Between 0-20% Health - Cast \'Hammer of Wrath\' (Phase 1) (No Repeat)' WHERE `entryorguid`=20049 AND `source_type`=0 AND `id`=1 AND `link`=0;
UPDATE `smart_scripts` SET `target_type`=7 WHERE `entryorguid`=20049 AND `source_type`=0 AND `id`=4 AND `link`=0;
UPDATE `smart_scripts` SET `event_param1`=30, `event_param2`=15000, `event_param3`=15000 WHERE `entryorguid`=20049 AND `source_type`=0 AND `id`=5 AND `link`=0;
-- Phantom Attendant: Kick interrupts the caster, but it was used on a random other player.
UPDATE `smart_scripts` SET `target_type`=7 WHERE `entryorguid`=16406 AND `source_type`=0 AND `id`=3 AND `link`=0;
-- Hellfire Warder: six of the twelve have a script of their own (guid) that replaces the one of the entry, so they lacked the added Fear.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `id`=7 AND `entryorguid` IN (-90985,-90986,-90987,-91247,-91248,-91249);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-90985,0,7,0,0,0,100,2,10000,15000,25000,30000,0,11,30530,0,0,0,0,0,6,0,0,0,0,0,0,0,'Hellfire Warder - In Combat - Cast ''Fear'''),
(-90986,0,7,0,0,0,100,2,10000,15000,25000,30000,0,11,30530,0,0,0,0,0,6,0,0,0,0,0,0,0,'Hellfire Warder - In Combat - Cast ''Fear'''),
(-90987,0,7,0,0,0,100,2,10000,15000,25000,30000,0,11,30530,0,0,0,0,0,6,0,0,0,0,0,0,0,'Hellfire Warder - In Combat - Cast ''Fear'''),
(-91247,0,7,0,0,0,100,2,10000,15000,25000,30000,0,11,30530,0,0,0,0,0,6,0,0,0,0,0,0,0,'Hellfire Warder - In Combat - Cast ''Fear'''),
(-91248,0,7,0,0,0,100,2,10000,15000,25000,30000,0,11,30530,0,0,0,0,0,6,0,0,0,0,0,0,0,'Hellfire Warder - In Combat - Cast ''Fear'''),
(-91249,0,7,0,0,0,100,2,10000,15000,25000,30000,0,11,30530,0,0,0,0,0,6,0,0,0,0,0,0,0,'Hellfire Warder - In Combat - Cast ''Fear''');
-- Serpentshrine Sporebat: used the Charge of low level creatures (22120: weapon damage + 75, no stun) instead of its own one (38461 in creature_template: about 3000 damage and stun).
UPDATE `smart_scripts` SET `action_param1`=38461 WHERE `entryorguid`=21246 AND `source_type`=0 AND `id`=0 AND `link`=0 AND `action_type`=11 AND `action_param1` IN (22120,38461);
-- Greater Earthbind Totem (Fathom-Guard Tidalvess): a totem is never in combat, so its combat timer never ran and nobody was slowed.
UPDATE `smart_scripts` SET `event_type`=60, `comment`='Greater Earthbind Totem - On Update - Cast \'Earthbind\'' WHERE `entryorguid`=22486 AND `source_type`=0 AND `id`=0 AND `link`=0;
-- Felmyst: Fog of Corruption consists of two auras. The second one (healing, speed, immunity) has no duration and has to end with the charm.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=45717 AND `spell_effect`=45726 AND `type`=2;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(45717,45726,2,'Felmyst - Fog of Corruption');
