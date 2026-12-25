-- Creature skills of the Wrath of the Lich King dungeons

-- Utgarde Keep: Proto-Drake Handler 'Unholy Rage' (43664, 59694) had no condition for its nearby entry target and
-- picked the handler itself. It belongs on the Enslaved Proto-Drakes.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup` IN (1,2,3) AND `SourceEntry` IN (43664,59694);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,43664,0,0,31,0,3,24083,0,0,0,0,'','Unholy Rage - target Enslaved Proto-Drake'),
(13,3,59694,0,0,31,0,3,24083,0,0,0,0,'','Unholy Rage - target Enslaved Proto-Drake');

-- Utgarde Keep: the Ticking Time Bomb (32246) never exploded. The explosion hung on a periodic aura that only reaches
-- enemies, and the bomb never despawned because the row needed combat. The tooltip gives 4 seconds.
DELETE FROM `smart_scripts` WHERE `entryorguid`=32246 AND `source_type`=0 AND `id` IN (1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(32246,0,1,0,60,0,100,513,5500,5500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ticking Time Bomb - On Update - Despawn Instant (No Repeat)'),
(32246,0,2,0,60,0,100,513,4000,4000,0,0,0,11,59687,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ticking Time Bomb - On Update - Cast ''Explode'' (No Repeat)');

-- Utgarde Pinnacle: Ymirjar Flesh Hunter never used 'Aimed Shot' in heroic mode, its row was linked to a normal mode row.
UPDATE `smart_scripts` SET `link`=0 WHERE `entryorguid`=26670 AND `source_type`=0 AND `id`=18;
UPDATE `smart_scripts` SET `event_type`=0 WHERE `entryorguid`=26670 AND `source_type`=0 AND `id`=19;

-- Utgarde Pinnacle: the left half of Skadi's 'Freezing Cloud' (47574) had no target condition, unlike the right half
-- (47594). Players became casters of the cloud.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=47574;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,47574,0,0,31,0,3,28351,0,0,0,0,'','Freezing Cloud (left) - target Flame Breath Trigger (Skadi)');

-- Casters that threw a single bolt and then only fought in melee: the row that leaves the "out of mana" phase had no
-- phase mask and cancelled the casting phase as well.
-- Azure Magus (Nexus), Drakkari Shaman (Drak'Tharon Keep), Azure Ley-Whelp (Oculus)
UPDATE `smart_scripts` SET `event_phase_mask`=2 WHERE `source_type`=0 AND ((`entryorguid`=26722 AND `id`=12) OR (`entryorguid`=26639 AND `id`=12) OR (`entryorguid`=27636 AND `id`=12));

-- The Nexus: Crystalline Frayer evaded as soon as it was attacked, because the row that ends the seed pod (85-100% health)
-- had no phase mask. 'Aura of Regeneration' belongs to the seed pod as well and was cast twice in normal, never in heroic mode.
-- The immune seed pod has to be passive, it would leave combat and stay immune forever otherwise.
UPDATE `smart_scripts` SET `event_phase_mask`=1 WHERE `entryorguid`=26793 AND `source_type`=0 AND `id`=7;
UPDATE `smart_scripts` SET `link`=0, `event_phase_mask`=1 WHERE `entryorguid`=26793 AND `source_type`=0 AND `id`=2;
UPDATE `smart_scripts` SET `event_type`=2, `event_phase_mask`=1, `event_flags`=4, `event_param1`=0, `event_param2`=100, `event_param3`=3800, `event_param4`=5000,
`comment`='Crystalline Frayer - Between 0-100% Health - Cast ''Aura of Regeneration'' (Heroic Dungeon)' WHERE `entryorguid`=26793 AND `source_type`=0 AND `id`=3;
UPDATE `smart_scripts` SET `link`=10 WHERE `entryorguid`=26793 AND `source_type`=0 AND `id`=6;
UPDATE `smart_scripts` SET `link`=11 WHERE `entryorguid`=26793 AND `source_type`=0 AND `id`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=26793 AND `source_type`=0 AND `id` IN (10,11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(26793,0,10,0,61,0,100,512,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crystalline Frayer - Between 1-35% Health - Set Reactstate Passive (No Repeat) (Dungeon)'),
(26793,0,11,0,61,0,100,512,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crystalline Frayer - Between 85-100% Health - Set Reactstate Aggressive (No Repeat) (Dungeon)');
-- Without a target condition the aura healed and protected the attacking players. It is meant for nearby allies
-- (estimate: the crystalline creatures of the garden).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup` IN (3,7) AND `SourceEntry` IN (52067,57056);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,52067,0,0,31,0,3,26793,0,0,0,0,'','Aura of Regeneration - target Crystalline Frayer'),
(13,3,52067,0,1,31,0,3,26782,0,0,0,0,'','Aura of Regeneration - target Crystalline Keeper'),
(13,3,52067,0,2,31,0,3,26792,0,0,0,0,'','Aura of Regeneration - target Crystalline Protector'),
(13,3,52067,0,3,31,0,3,28231,0,0,0,0,'','Aura of Regeneration - target Crystalline Tender'),
(13,7,57056,0,0,31,0,3,26793,0,0,0,0,'','Aura of Regeneration - target Crystalline Frayer'),
(13,7,57056,0,1,31,0,3,26782,0,0,0,0,'','Aura of Regeneration - target Crystalline Keeper'),
(13,7,57056,0,2,31,0,3,26792,0,0,0,0,'','Aura of Regeneration - target Crystalline Protector'),
(13,7,57056,0,3,31,0,3,28231,0,0,0,0,'','Aura of Regeneration - target Crystalline Tender');

-- The Nexus: the crystal spikes of Ormorok (27099) grew but never erupted. They are summoned by a trap object, which does not
-- raise the 'Just Summoned' event their script was waiting for.
UPDATE `smart_scripts` SET `event_type`=11, `comment`='Crystal Spike - On Respawn - Run Script' WHERE `entryorguid`=27099 AND `source_type`=0 AND `id`=0;

-- Utgarde Pinnacle: abilities of the trash that needed a script
-- Beast's Mark: extra damage whenever a beast hits the target (trigger spell missing in the client data)
-- Fixate: the wolf never attacked its target. Blade Talons: the debuff has a range of 0 yards and always failed.
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_up_beasts_mark','spell_up_fixate','spell_up_blade_talons');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(48876,'spell_up_beasts_mark'),
(59237,'spell_up_beasts_mark'),
(49026,'spell_up_fixate'),
(49121,'spell_up_blade_talons'),
(61548,'spell_up_blade_talons');

-- The Oculus: 'Arcane Drain' of the Azure Spellbinder only weakened the target, the caster never got the stolen power (50537)
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_oculus_arcane_drain';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(50535,'spell_oculus_arcane_drain');

-- The Oculus: the heroic 'Thunderclap' (59217) of the Phantasmal Cloudscraper has no radius in the client data and never hit
-- anybody. Use the spell of the normal mode.
UPDATE `smart_scripts` SET `action_param1`=15588 WHERE `entryorguid`=27645 AND `source_type`=0 AND `id`=3 AND `action_type`=11;

-- Passive auras that only existed in normal mode. A creature takes its template auras from the entry of the current
-- difficulty, the heroic entries had none. Heroic versions of the spells are used where the client has one.
UPDATE `creature_template_addon` SET `auras`='51019' WHERE `entry`=31628; -- Arcane Beam (Varos, the beam did no damage at all)
UPDATE `creature_template_addon` SET `auras`='59609' WHERE `entry`=31661; -- Dragonflayer Metalworker, Flaming Weapon
UPDATE `creature_template_addon` SET `auras`='59143' WHERE `entry`=30967; -- Hardened Steel Reaver, Dulled Weapon
UPDATE `creature_template_addon` SET `auras`='61367' WHERE `entry`=30966; -- Hardened Steel Berserker, Windfury
UPDATE `creature_template_addon` SET `auras`='59140' WHERE `entry`=30964; -- Blistering Steamrager, Heat
UPDATE `creature_template_addon` SET `auras`='18950' WHERE `entry` IN (30981,31449); -- Titanium Vanguard, Ahn'kahar Watcher, Detection
UPDATE `creature_template_addon` SET `auras`='52097' WHERE `entry`=30973; -- Stormforged Lieutenant, Temporary Electrical Charge
UPDATE `creature_template_addon` SET `auras`='54134' WHERE `entry`=30778; -- Image of Arthas, visual
UPDATE `creature_template_addon` SET `auras`='54913' WHERE `entry`=30928; -- Drakkari Frenzy, Thrash
UPDATE `creature_template_addon` SET `auras`='56572' WHERE `entry`=31457; -- Eye of Taldaram, Shadow Aura
UPDATE `creature_template_addon` SET `auras`='31635' WHERE `entry`=31492; -- Azure Saboteur, Mana Shield visual
UPDATE `creature_template_addon` SET `auras`='68792' WHERE `entry`=37613; -- Forgemaster Garfrost, Saronite Boulder visual

-- Tribunal of Ages: the glare is described for one target but reaches every enemy in 80 yd; the channel of Searing Gaze
-- (effect 0, entry target without a condition) belongs to the eyes of Abedneum (estimate)
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_hos_glare_of_the_tribunal';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(50988,'spell_hos_glare_of_the_tribunal'),
(59870,'spell_hos_glare_of_the_tribunal');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (51136,59867);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,51136,0,0,31,0,3,30899,0,0,0,0,'','Searing Gaze - channel target Abedneum'),
(13,1,59867,0,0,31,0,3,30899,0,0,0,0,'','Searing Gaze - channel target Abedneum');

-- Dark Rune Elementalist: 'Summon Air Elemental' (1.5 s cast) started on reset and was interrupted after 1 s by the
-- Lightning Shield row, so the elemental never appeared. It lives 20 s, therefore it is summoned in combat (timer estimate).
UPDATE `smart_scripts` SET `event_type`=0,`event_flags`=7,`event_param1`=1000,`event_param2`=3000,`event_param3`=0,`event_param4`=0,`comment`='Dark Rune Elementalist - In Combat - Cast ''Summon Air Elemental'' (No Repeat) (Dungeon)' WHERE `entryorguid`=27962 AND `source_type`=0 AND `id`=0 AND `link`=0;

-- Krystallus: nothing turned the players into stone, so Ground Slam and Shatter had no real effect
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_krystallus_petrifying_grip';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (50836,'spell_krystallus_petrifying_grip');

-- Anub'ar Prime Guard: 'Drain Power' only weakened the enemies, the caster got nothing (effect 2 had no script);
-- heroic mode used the weaker normal version
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_anub_ar_prime_guard_drain_power';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(54314,'spell_anub_ar_prime_guard_drain_power'),
(59354,'spell_anub_ar_prime_guard_drain_power');
UPDATE `smart_scripts` SET `event_flags`=3,`comment`='Anub''ar Prime Guard - 0-5 Range - Cast ''Drain Power'' (No Repeat) (Normal Dungeon)' WHERE `entryorguid`=29128 AND `source_type`=0 AND `id`=2 AND `link`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=29128 AND `source_type`=0 AND `id`=3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`target_type`,`comment`) VALUES
(29128,0,3,0,9,0,100,5,0,5,0,0,11,59354,33,1,'Anub''ar Prime Guard - 0-5 Range - Cast ''Drain Power'' (No Repeat) (Heroic Dungeon)');

-- Difficulty pairs that were the wrong way round, normal mode got the stronger version:
-- Acid Splash of the Skittering Infectors (52446: 200 per second, 59363: 500 per second) and
-- Lava Burn of Lavanthor (59594: 1942 damage and lava with 786 per second, 54249: 3792 and 1572 per second)
UPDATE `spelldifficulty_dbc` SET `spellid0`=52446,`spellid1`=59363 WHERE `id`=59363;
UPDATE `spelldifficulty_dbc` SET `spellid0`=59594,`spellid1`=54249 WHERE `id`=54249;
-- The rule 'cannot hit Krik'thir' existed for one version of Acid Splash only
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=59363;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,59363,0,0,31,0,3,28684,0,1,0,0,'','Spell Acid Splash cannot hit Krik''thir the Gatewatcher (28684)');

-- Gundrak
-- Surge of the Drakkari Elemental had no damage, Mojo Volley hit everybody instead of two targets (tooltip)
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_drakkari_elemental_surge','spell_drakkari_elemental_mojo_volley');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(54801,'spell_drakkari_elemental_surge'),
(54847,'spell_drakkari_elemental_mojo_volley'),
(59452,'spell_drakkari_elemental_mojo_volley');
-- Gal'darah's Rhino Spirits used the heroic charge (59823) in normal mode
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_gal_darah_stampede_charge';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(55220,'spell_gal_darah_stampede_charge'),
(59823,'spell_gal_darah_stampede_charge');
-- Slad'ran: killing the snakes around a wrapped player did not free the player
UPDATE `creature_template` SET `ScriptName`='npc_slad_ran_snake_wrap' WHERE `entry`=29742;

-- Forge of Souls
-- Devourer of Souls: 'Unleashed Souls' never brought a single soul (the triggered summon failed with 'out of range')
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_devourer_of_souls_unleashed_souls';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68967,'spell_devourer_of_souls_unleashed_souls');
-- Soulguard Animator: 'Soul Sickness' did not stun a target that was not dispelled;
-- Soulguard Bonecaster: a used up 'Shield of Bones' did not shatter (both described in the tooltips)
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_forge_of_souls_soul_sickness','spell_forge_of_souls_shield_of_bones');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(69131,'spell_forge_of_souls_soul_sickness'),
(69069,'spell_forge_of_souls_shield_of_bones'),
(70207,'spell_forge_of_souls_shield_of_bones');
-- Soulguard Adept: 'Shadow Mend' was cast on the enemy and always failed, it heals an injured ally (40% is an estimate)
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=40,`event_param3`=40,`event_param4`=18000,`event_param5`=22000,`target_type`=7,
`comment`='Soulguard Adept - On Friendly Between 0-40% Health - Cast ''Shadow Mend'' (Normal Dungeon)' WHERE `entryorguid`=36620 AND `source_type`=0 AND `id`=6 AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=74,`event_param1`=0,`event_param2`=40,`event_param3`=40,`event_param4`=18000,`event_param5`=22000,`target_type`=7,
`comment`='Soulguard Adept - On Friendly Between 0-40% Health - Cast ''Shadow Mend'' (Heroic Dungeon)' WHERE `entryorguid`=36620 AND `source_type`=0 AND `id`=7 AND `link`=0;
-- Devourer of Souls: two of his three faces had a combat reach of 0, so the beam of 'Wailing Souls' was 0 yards wide and never hit
-- (same size as the first face 30148, the three models have the same scale)
UPDATE `creature_model_info` SET `BoundingRadius`=0.248,`CombatReach`=6.4 WHERE `DisplayID` IN (30149,30150);

-- Pit of Saron
-- Plagueborn Horror (Blight Bomb) and Stonespine Gargoyle (Stoneform): the ability only started at exactly 15% / 10% health,
-- a hit that jumped over that single percent skipped it for good
UPDATE `smart_scripts` SET `event_param1`=0,`comment`='Plagueborn Horror - Between 0-15% Health - Cast ''Blight Bomb'' (No Repeat) (Dungeon)' WHERE `entryorguid`=36879 AND `source_type`=0 AND `id`=3 AND `link`=0;
UPDATE `smart_scripts` SET `event_param1`=0,`comment`='Stonespine Gargoyle - Between 0-10% Health - Cast ''Stoneform'' (No Repeat) (Dungeon)' WHERE `entryorguid`=36896 AND `source_type`=0 AND `id`=2 AND `link`=0;
-- Plagueborn Horror: the rope to the new Scourge Package has to come from the package (its target is the summoner), the horror itself always failed;
-- the first package comes on reset, the next one when that is gone after 120 seconds
UPDATE `smart_scripts` SET `event_param1`=120000,`event_param2`=120000 WHERE `entryorguid`=36879 AND `source_type`=0 AND `id`=4 AND `link`=5;
UPDATE `smart_scripts` SET `action_type`=86,`action_param1`=69702,`action_param2`=2,`action_param3`=9,`action_param4`=30887,`action_param5`=0,`action_param6`=4,`target_type`=1,`target_param1`=0,`target_param2`=0,`target_param3`=0,
`comment`='Plagueborn Horror - Out of Combat - Cross Cast ''Rope'' (Scourge Package)' WHERE `entryorguid`=36879 AND `source_type`=0 AND `id`=5 AND `link`=0;

-- Ahn'kahet
-- Triple Slash hit the attacker instead of his victim and always failed, Shadow Sickle threw no blades (the client data has no spell to trigger),
-- Shadow Blast made 50 / 80 damage instead of 50% / 80% of the maximum health
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_ahnkahet_triple_slash','spell_ahnkahet_shadow_sickle','spell_ahnkahet_shadow_blast');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(56643,'spell_ahnkahet_triple_slash'),
(56702,'spell_ahnkahet_shadow_sickle'),
(59103,'spell_ahnkahet_shadow_sickle'),
(56698,'spell_ahnkahet_shadow_blast'),
(59102,'spell_ahnkahet_shadow_blast');
-- Eye of Taldaram: Shadowfury on death needs no victim (a dead creature has none, so it was never cast)
UPDATE `smart_scripts` SET `target_type`=1 WHERE `entryorguid`=30285 AND `source_type`=0 AND `id` IN (5,6) AND `link`=0;
-- Deep Crawler: Fatal Sting needs a low health of the caster (client data and tooltip), the script waited for a low health of the target
UPDATE `smart_scripts` SET `event_type`=2,`comment`='Deep Crawler - Between 0-20% Health - Cast ''Fatal Sting'' (Normal Dungeon)' WHERE `entryorguid`=30279 AND `source_type`=0 AND `id`=3 AND `link`=0;
UPDATE `smart_scripts` SET `event_type`=2,`comment`='Deep Crawler - Between 0-20% Health - Cast ''Fatal Sting'' (Heroic Dungeon)' WHERE `entryorguid`=30279 AND `source_type`=0 AND `id`=4 AND `link`=0;
-- Healthy Mushroom of Amanitar: marked as a trigger and therefore not selectable, nobody could destroy it to get 'Potent Fungus'
UPDATE `creature_template` SET `flags_extra`=`flags_extra`&~128 WHERE `entry` IN (30391,31461);
-- Beam of the Jedoga Controllers: without a target rule it hit the nearest unit, also players; the sister spell 60342 has such a rule for Prince Taldaram
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=56312;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,56312,0,0,31,0,3,29310,0,0,0,0,'','Beam Visual target Jedoga Shadowseeker');

-- Trial of the Champion
-- Grand champions: Lightning Arrows never charged the arrows, Earth Shield and Hex of Mending had no effect (dummy auras without a script);
-- Eadric: the achievement 'The Faceroller' was never granted when his own hammer defeats him
-- (Hex of Mending heals the enemies by the amount of the original heal: estimate, the client data has no amount)
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_toc5_lightning_arrows','spell_toc5_earth_shield','spell_toc5_hex_of_mending','spell_eadric_hammer_of_the_righteous_return');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66083,'spell_toc5_lightning_arrows'),
(67530,'spell_toc5_earth_shield'),
(67534,'spell_toc5_hex_of_mending'),
(66905,'spell_eadric_hammer_of_the_righteous_return');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=68197;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68197,0,0,32,0,144,0,0,0,0,0,'','Eadric Achievement - Target players');
-- Hunters of the grand champions: Disengage had only the visual part, the leap (68339) was not linked like it is for the same spells 57635 and 61507
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=68340;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES (68340,68339,0,'Disengage');
-- Risen Champion (ghouls of the Black Knight): had no script and therefore never used Leap and Claw, the raised announcer has it
UPDATE `creature_template` SET `ScriptName`='npc_risen_ghoul' WHERE `entry`=35590;

-- The Oculus, Ley-Guardian Eregos (heroic): the Planar Anomalies are summoned by the players. The boss never got to know
-- them, so they stood still and never exploded. They have their own script now.
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_planar_anomaly' WHERE `entry`=30879;

-- Twisted Visages of Herald Volazj: the copies of the players had no script and only hit in melee. They use the class spells which the client
-- has for them (57589-57832) now (timers and the assignment to the classes: estimate)
UPDATE `creature_template` SET `ScriptName`='npc_twisted_visage' WHERE `entry`=30625;
