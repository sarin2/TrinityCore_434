-- Creature skills of outdoor elites and bosses: Eastern Kingdoms

-- Tharil'zun, Omasum Blighthoof: 'Death Grip' (79894) is a dummy without a script and never pulled its target
DELETE FROM `spell_script_names` WHERE `spell_id`=79894 AND `ScriptName`='spell_dk_death_grip_initial';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(79894,'spell_dk_death_grip_initial');

-- Araj the Summoner: 'Summon Berserkers' (83701) summoned nobody (estimate: three berserkers per cast)
DELETE FROM `spell_script_names` WHERE `spell_id`=83701 AND `ScriptName`='spell_araj_summon_berserkers';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(83701,'spell_araj_summon_berserkers');
-- The Stickbone Berserkers have to join the fight (estimate: range of 50 yards)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=44329 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=44329 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44329,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,50,0,0,0,0,0,0,'Stickbone Berserker - On Just Summoned - Start Attacking');

-- Infernus, Unbound Fire Elemental, Twilight Retainer, Grolvitar: 'Rush of Flame' (75025) left no burning ground behind
DELETE FROM `spell_script_names` WHERE `spell_id`=75025 AND `ScriptName`='spell_gen_rush_of_flame';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(75025,'spell_gen_rush_of_flame');

-- Teracula, Myzerian: 'Rupture Line' (89932, 90078) did nothing at all (estimate: one eruption every 4 yards)
DELETE FROM `spell_script_names` WHERE `spell_id` IN (89932,90078) AND `ScriptName`='spell_gen_rupture_line';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(89932,'spell_gen_rupture_line'),
(90078,'spell_gen_rupture_line');

-- Casts on death or respawn without a target type (the type was written to target_param1), they were never cast
-- Araj the Summoner, Carrion Devourer, Cult-Sworn Pugilist, Death's Step Miscreation, Blacksmith Verringtan, Hill Fawn
UPDATE `smart_scripts` SET `target_type`=1, `target_param1`=0 WHERE `source_type`=0 AND `event_type`=6 AND `action_type`=11 AND `target_type`=0 AND `link`=0 AND
((`entryorguid`=1852 AND `id`=3 AND `action_param1`=18661) OR
(`entryorguid`=8605 AND `id`=1 AND `action_param1`=17197) OR
(`entryorguid`=44444 AND `id`=1 AND `action_param1`=86180) OR
(`entryorguid`=45444 AND `id`=0 AND `action_param1`=83021) OR
(`entryorguid`=47792 AND `id`=1 AND `action_param1`=83021) OR
(`entryorguid`=48187 AND `id`=2 AND `action_param1`=90686));
-- Ardo Dirtpaw: 'Plague Cloud' was meant for the victim, which is already gone at that moment, use the killer
UPDATE `smart_scripts` SET `target_type`=7, `target_param1`=0 WHERE `entryorguid`=711 AND `source_type`=0 AND `id`=1 AND `link`=0 AND `action_param1`=3256;
-- Shadril: 'Acid Cloud' needs an enemy as target, use the killer
UPDATE `smart_scripts` SET `target_type`=7, `target_param1`=0 WHERE `entryorguid`=45156 AND `source_type`=0 AND `id`=1 AND `link`=0 AND `action_param1`=86071;
-- Cylina Darkheart: her imp was never summoned
UPDATE `smart_scripts` SET `target_type`=1, `target_param1`=0 WHERE `entryorguid`=6374 AND `source_type`=0 AND `id`=0 AND `link`=0 AND `action_param1`=11939;
-- High Tinker Mekkatorque: explosion of the Irradiator 3000 image was never shown (visual only)
UPDATE `smart_scripts` SET `target_type`=1 WHERE `entryorguid`=4231700 AND `source_type`=9 AND `id` IN (36,37) AND `link`=0 AND `action_type`=86 AND `target_type`=0;

-- Blackrock Worg Captain: 'Hunter's Mark' on aggro, the creature has no victim yet when the aggro event runs, use the invoker
UPDATE `smart_scripts` SET `target_type`=7 WHERE `entryorguid`=43341 AND `source_type`=0 AND `id`=0 AND `link`=0 AND `action_param1`=80016;

-- Razormaw Matriarch: 'Fatal Bite' only works on targets below 20% health but was tied to her own health, timers as for the other creatures with this spell (estimate)
UPDATE `smart_scripts` SET `event_type`=12, `event_flags`=0, `event_param1`=0, `event_param2`=20, `event_param3`=9000, `event_param4`=13000, `comment`='Razormaw Matriarch - Victim Between 0-20% Health - Cast ''Fatal Bite''' WHERE `entryorguid`=1140 AND `source_type`=0 AND `id`=2 AND `link`=0;

-- Hill Fawn: 'Fawnplode' has an entry target without conditions and would hit every creature around, restrict it to players (estimate)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=3 AND `SourceEntry`=90686;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,90686,0,0,31,0,4,0,0,0,0,0,'','Fawnplode - target must be a player');

-- Lord Hiram Creed: 'Consuming Darkness' (109196) triggered its ground effect on himself, which always failed
DELETE FROM `spell_script_names` WHERE `spell_id`=109196 AND `ScriptName`='spell_fangs_consuming_darkness';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(109196,'spell_fangs_consuming_darkness');

-- Script rows limited to dungeon difficulties, such rows are never loaded outdoors where these creatures fight (the Rockchewer also lives in Uldaman)
-- Defender of the Light, Korfax, Commander Eligor Dawnbringer, Rayne, Rimblat Earthshatter, Warrior of the Frozen Wastes, Spotlight, Stonevault Rockchewer
UPDATE `smart_scripts` SET `event_flags`=`event_flags`&~30 WHERE `source_type`=0 AND `event_flags`&30 AND `entryorguid` IN (29174,29176,29177,29181,29182,29206,15631,4851);

-- Heals for wounded friends were cast at creatures within 0 yards instead of the wounded one, use the invoker of the event
-- Defender of the Light, Commander Eligor Dawnbringer, Rayne, Rimblat Earthshatter
UPDATE `smart_scripts` SET `target_type`=7 WHERE `source_type`=0 AND `event_type`=74 AND `action_type`=11 AND `target_type`=9 AND `target_param1`=0 AND `target_param3`=0 AND `link`=0 AND `entryorguid` IN (29174,29177,29181,29182);

-- Kurzen Medicine Man: 3359 is 'Drink Potion' and only heals himself, but it depended on the health of friends and was cast at creatures within 0 yards
UPDATE `smart_scripts` SET `event_type`=2, `event_param1`=0, `event_param2`=30, `event_param3`=19900, `event_param4`=28900, `event_param5`=0, `target_type`=1, `comment`='Kurzen Medicine Man - Between 0-30% Health - Cast ''Drink Potion''' WHERE `entryorguid`=940 AND `source_type`=0 AND `id`=0 AND `link`=0 AND `action_param1`=3359;

-- Hearthglen Crusader, Tirisfal Crusader (battle for Light's Hope, 'An End To All Things...'): 'Arrow Assault' (53349) hits an area and has no unit as explicit target,
-- so these conditions on the explicit target could never be met and no arrow dealt damage. The rows of type 13 already limit the area damage to the same creatures
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=53349;

-- Blackrock Guard: he carries two daggers and casts 'Mutilate' (60850), but was not marked as dual-wielding (CREATURE_FLAG_EXTRA_USE_OFFHAND_ATTACK, 0x800),
-- so the off-hand half of the spell (32321) always dealt 0 damage and he never struck with the second dagger. Same mark as Ghastly Worker (47183) with the same skill
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|0x800 WHERE `entry`=7013;
