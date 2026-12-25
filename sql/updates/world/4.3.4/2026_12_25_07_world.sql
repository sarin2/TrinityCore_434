-- Creature skills of the Wrath of the Lich King raids (Naxxramas, Vault of Archavon, Onyxia, Trial of the Crusader)

-- Onyxia: her Flame Breath triggers spell 22904, which turns a placed ancient blade (179561) into the lootable Ancient Heated Blade (179562).
-- Without target conditions the nearest object of any kind was used, so every breath left a lootable chest behind.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=22904;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,22904,0,0,31,0,5,179561,0,0,0,0,'','Heat the ancient blade - Unfired blade placed by a player');

-- Necro Knight (16165): Blink (28391) only had a dummy effect without a script, the creature never moved. The script teleports it to a random enemy.
DELETE FROM `spell_script_names` WHERE `spell_id`=28391 AND `ScriptName`='spell_naxx_necro_knight_blink';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (28391,'spell_naxx_necro_knight_blink');

-- Death Knight (16146): Hysteria and the healing Death Coil can not be cast on the caster itself, every cast failed. Use the Death Knight Captain (16145) of the pack.
UPDATE `smart_scripts` SET `target_type`=19,`target_param1`=16145,`target_param2`=30,`target_param3`=0 WHERE `entryorguid`=16146 AND `source_type`=0 AND `id` IN (0,3) AND `link`=0;

-- Plague Slime (16243): the row of the red slime had no phase, so every slime became red one second after it got its random color.
UPDATE `smart_scripts` SET `event_phase_mask`=1 WHERE `entryorguid`=16243 AND `source_type`=0 AND `id`=4 AND `link`=0;

-- Embalming Slime (16024): Embalming Cloud was only cast out of combat, so nobody was ever hurt by it. Also cast it in combat (timer is an estimate).
DELETE FROM `smart_scripts` WHERE `entryorguid`=16024 AND `source_type`=0 AND `id`=1 AND `link`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`target_type`,`comment`) VALUES
(16024,0,1,0,0,0,100,6,1000,3000,3000,5000,11,28322,1,'Embalming Slime - In Combat - Cast ''Embalming Cloud'' (Dungeon)');

-- Power Spark (30084, 25 player 32187): spawns in the air outside of the platform but could not fly. It fell into the void below the portal and never reached Malygos.
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (30084,32187);
INSERT INTO `creature_template_movement` (`CreatureId`,`HoverInitiallyEnabled`,`GravityInitiallyDisabled`,`Random`,`InteractionPauseTimer`) VALUES
(30084,NULL,1,0,NULL),
(32187,NULL,1,0,NULL);

-- Vesperon (30449): Twilight Torment (57948, 58853) triggered its area aura once per raid member, so everybody got one stack (+75% shadow damage taken) for each player of the raid.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (57948,58853) AND `ScriptName`='spell_obsidian_sanctum_twilight_torment';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(57948,'spell_obsidian_sanctum_twilight_torment'),
(58853,'spell_obsidian_sanctum_twilight_torment');

-- Archavon the Stone Watcher (31125): the shards of Rock Shards (58678) were cast by the target instead of Archavon and never hit anybody.
DELETE FROM `spell_script_names` WHERE `spell_id`=58678 AND `ScriptName`='spell_archavon_rock_shards_channel';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(58678,'spell_archavon_rock_shards_channel');

-- Flame Warder (35143): Meteor Fists (66808, 68160) has a proc chance of 0 in the client data, so the fists never dealt their damage. Koralon's version (66725, 68161) has 100.
UPDATE `spell_proc` SET `Chance`=100 WHERE `SpellId` IN (66808,68160);

-- Halion, 25 player heroic: Summon Living Ember (75881) had no effect row, so the Living Embers (40683) of the meteor strike never appeared.
DELETE FROM `spelleffect_dbc` WHERE `Id`=155921;
INSERT INTO `spelleffect_dbc` (`Id`,`Effect`,`EffectChainAmplitude`,`EffectMiscValue`,`EffectMiscValueB`,`EffectImplicitTargetA`,`SpellID`,`EffectIndex`,`Comment`) VALUES
(155921,28,1,40683,64,18,75881,0,'Summon Living Ember EFFECT_0');

-- Spawn Living Embers (75880) shall only pick the flames of the meteor strike (40055), not any creature near the Living Inferno.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=75880;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,75880,0,0,31,0,3,40055,0,0,0,0,'','Spawn Living Embers can only target Meteor Strike flames');

-- Onyxian Lair Guard (36561): cast the damage spell of Ignite Weapon (68960, triggered by melee hits) instead of the aura 68959; almost always failed with "out of range".
-- The spells triggered by the aura (68960, 68963) have range 0 as well, they only hit after a spell range correction in SpellMgr.cpp.
UPDATE `smart_scripts` SET `action_param1`=68959, `target_type`=1 WHERE `entryorguid`=36561 AND `source_type`=0 AND `id`=1 AND `link`=0;

-- Trial of the Crusader, faction champions: Earth Shield (66063), Disengage (65869) and the recovering speed of Chains of Ice (66020) are dummy effects without a script and did nothing.
-- Retaliation (65932) never struck back, it uses the script of the warrior spell.
DELETE FROM `spell_script_names` WHERE (`spell_id`=66063 AND `ScriptName`='spell_toc_earth_shield') OR (`spell_id`=65869 AND `ScriptName`='spell_toc_disengage') OR (`spell_id`=66020 AND `ScriptName`='spell_toc_chains_of_ice') OR (`spell_id`=65932 AND `ScriptName`='spell_warr_retaliation');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66063,'spell_toc_earth_shield'),
(65869,'spell_toc_disengage'),
(66020,'spell_toc_chains_of_ice'),
(65932,'spell_warr_retaliation');

-- Broln Stouthorn (34455) and Shaabad (34463): Stormstrike and Lava Lash use the off-hand weapon, but the shamans were not allowed to attack with it (0 damage).
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|2048 WHERE `entry` IN (34455,35680,35681,35682,34463,35734,35735,35736);

-- Totems of the enhancement shamans: Healing Stream Totem (34686) and Searing Totem (34687) had no spell.
UPDATE `creature_template` SET `spell1`=65994 WHERE `entry`=34686;
UPDATE `creature_template` SET `spell1`=65998 WHERE `entry`=34687;

-- Trial of the Crusader, Anub'arak: Impale of the Pursuing Spikes ignored Permafrost on 25 man and heroic, the script was only bound to the 10 man id
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_impale' AND `spell_id` IN (67858,67859,67860);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(67858,'spell_impale'),
(67859,'spell_impale'),
(67860,'spell_impale');
