-- Creature skills of the Burning Crusade dungeons

-- Burning Crusade 5-player dungeons: creature skills

-- The Black Morass: these scripts pick phase 1 in two of three pulls, but the rows of that phase carry the mask of phase 2
UPDATE `smart_scripts` SET `event_phase_mask`=1 WHERE `entryorguid`=17835 AND `source_type`=0 AND `id` IN (4,5,6,7,8);
UPDATE `smart_scripts` SET `event_phase_mask`=1 WHERE `entryorguid`=17839 AND `source_type`=0 AND `id` IN (2,3,4);
UPDATE `smart_scripts` SET `event_phase_mask`=1 WHERE `entryorguid`=18994 AND `source_type`=0 AND `id` IN (1,2,3);

-- Infinite Chronomancer: same shift, the phases 1 (frost) and 3 (arcane) are picked, 2 and 4 are their "out of mana" phases. It never cast a spell.
UPDATE `smart_scripts` SET `event_phase_mask`=1 WHERE `entryorguid`=17892 AND `source_type`=0 AND `id` BETWEEN 5 AND 16;
UPDATE `smart_scripts` SET `event_phase_mask`=2 WHERE `entryorguid`=17892 AND `source_type`=0 AND `id`=17;
UPDATE `smart_scripts` SET `event_phase_mask`=4 WHERE `entryorguid`=17892 AND `source_type`=0 AND `id` BETWEEN 18 AND 29;
UPDATE `smart_scripts` SET `event_phase_mask`=8 WHERE `entryorguid`=17892 AND `source_type`=0 AND `id`=30;
-- The heroic opening Frostbolt and Arcane Bolt were chained behind the normal ones (cast in normal mode, never in heroic mode)
UPDATE `smart_scripts` SET `link`=0 WHERE `entryorguid`=17892 AND `source_type`=0 AND `id` IN (6,19);
UPDATE `smart_scripts` SET `link`=8, `event_type`=4, `event_flags`=5, `target_type`=7, `comment`='Infinite Chronomancer - On Aggro - Cast ''Frostbolt'' (No Repeat) (Heroic Dungeon)' WHERE `entryorguid`=17892 AND `source_type`=0 AND `id`=7;
UPDATE `smart_scripts` SET `link`=21, `event_type`=4, `event_flags`=5, `target_type`=7, `comment`='Infinite Chronomancer - On Aggro - Cast ''Arcane Bolt'' (No Repeat) (Heroic Dungeon)' WHERE `entryorguid`=17892 AND `source_type`=0 AND `id`=20;

-- Shattered Hand Sentry: Charge was tried once in the first moment of the fight, before the creature had a victim, and was lost. Now it is used once as soon as the victim is 8-25 yards away.
UPDATE `smart_scripts` SET `event_type`=9, `event_param1`=8, `event_param2`=25, `event_param3`=0, `event_param4`=0, `comment`='Shattered Hand Sentry - Within 8-25 Range - Cast ''Charge'' (No Repeat) (Dungeon)' WHERE `entryorguid`=16507 AND `source_type`=0 AND `id`=0;

-- Sunblade Mage Guard: Magic Dampening Field was lost for the same reason
UPDATE `smart_scripts` SET `event_param1`=500, `event_param2`=500 WHERE `entryorguid`=24683 AND `source_type`=0 AND `id`=2;

-- Shattered Hand Assassin, Cabal Assassin: Cheap Shot needs stealth, which the first melee swing ends before the spell is tried. Used once as the opener, without the stealth check.
UPDATE `smart_scripts` SET `event_flags`=7, `event_param1`=0, `event_param2`=2, `event_param3`=0, `event_param4`=0, `action_param2`=2, `action_param3`=1024 WHERE `entryorguid` IN (17695,18636) AND `source_type`=0 AND `id`=1;

-- Shattered Hand Centurion: cast 42246 'Propagandized!' (leaflets of a Theramore quest) instead of its Battle Shout (creature_template.spell1: 30931 normal, 31403 heroic)
UPDATE `smart_scripts` SET `event_flags`=2, `action_param1`=30931, `comment`='Shattered Hand Centurion - In Combat - Cast ''Battle Shout'' (Normal Dungeon)' WHERE `entryorguid`=17465 AND `source_type`=0 AND `id`=1;
DELETE FROM `smart_scripts` WHERE `entryorguid`=17465 AND `source_type`=0 AND `id`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`target_type`,`comment`) VALUES
(17465,0,2,0,0,0,100,4,2000,2000,8000,14500,0,11,31403,1,'Shattered Hand Centurion - In Combat - Cast ''Battle Shout'' (Heroic Dungeon)');

-- Soul Devourer: 32958 'Crystal Channel' is a typing error for its Enrage 33958 (creature_template.spell2)
UPDATE `smart_scripts` SET `action_param1`=33958, `comment`='Soul Devourer - Between 0-30% Health - Cast ''Enrage'' (No Repeat)' WHERE `entryorguid`=20866 AND `source_type`=0 AND `id`=0;

-- Cabal Ritualist: the phase was only chosen in heroic mode, so in normal mode Frostbolt, Frost Nova and Arcane Missiles were never cast
UPDATE `smart_scripts` SET `event_flags`=519 WHERE `entryorguid`=18794 AND `source_type`=0 AND `id`=1;

-- Coilfang Scale-Healer: Power Word: Shield was cast at the enemy; cast on itself like Shadowmoon Acolyte (16594)
UPDATE `smart_scripts` SET `target_type`=1 WHERE `entryorguid`=21126 AND `source_type`=0 AND `id` IN (2,3);

-- Bloodwarder Protector: Intervene was cast at the enemy; now at a wounded ally within 25 yards (repeat = cooldown of the spell)
UPDATE `smart_scripts` SET `event_type`=74, `event_flags`=6, `event_param1`=0, `event_param2`=95, `event_param3`=25, `event_param4`=30000, `event_param5`=30000, `target_type`=7, `comment`='Bloodwarder Protector - Friendly Below 95% Health - Cast ''Intervene'' (Dungeon)' WHERE `entryorguid`=17993 AND `source_type`=0 AND `id`=0;
-- Not at itself, and only at an ally that is more than 8 yards away (minimum range of the spell)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=17993 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,17993,0,0,35,0,1,8,1,0,0,0,'','Bloodwarder Protector - Intervene only at an ally more than 8 yards away');

-- Bloodwarder Physician: Bandage cannot be used on the caster; now on an ally below 50% health within 15 yards
UPDATE `smart_scripts` SET `event_type`=74, `event_param1`=0, `event_param2`=50, `event_param3`=15, `event_param4`=10000, `event_param5`=10000, `target_type`=7, `comment`=REPLACE(`comment`,'Between 0-50% Health','Friendly Below 50% Health') WHERE `entryorguid`=20990 AND `source_type`=0 AND `id` IN (3,4);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (4,5) AND `SourceEntry`=20990 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,20990,0,0,33,0,1,0,0,1,0,0,'','Bloodwarder Physician - Bandage not at itself'),
(22,5,20990,0,0,33,0,1,0,0,1,0,0,'','Bloodwarder Physician - Bandage not at itself');

-- Brightscale Wyrm: a dead creature has no victim, Energy Infusion is an area spell around the caster
UPDATE `smart_scripts` SET `target_type`=1 WHERE `entryorguid`=24761 AND `source_type`=0 AND `id`=0;

-- Shadowmoon Warlock: Fel Power can only be cast out of combat (client attribute) and finds its Felguard through the conditions of the spell; target type 26 never returns a creature
UPDATE `smart_scripts` SET `event_type`=1, `target_type`=1, `target_param1`=0, `comment`='Shadowmoon Warlock - Out of Combat - Cast ''Fel Power''' WHERE `entryorguid`=17371 AND `source_type`=0 AND `id`=5;

-- Ethereum Life-Binder: Shadow Mend was cast at whatever stood on the same spot instead of the wounded ally that triggered the event
UPDATE `smart_scripts` SET `target_type`=7 WHERE `entryorguid`=21702 AND `source_type`=0 AND `id` IN (4,5);

-- Void Traveler (heroic): Empowering Shadows searched for 19732 (Ango'rosh Warlock) instead of 18732 (Grandmaster Vorpil)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=3 AND `SourceEntry`=39364 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=31;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,39364,0,0,31,0,3,18732,0,0,0,0,'','Empowering Shadows - target Grandmaster Vorpil');

-- Priestess Delrissa: her template is immune to the mechanic "shielded" (bit 0x40000), and that is the mechanic of her own Power Word: Shield (44291), so every cast ended with "immune"
UPDATE `creature_template` SET `mechanic_immune_mask`=617297791 WHERE `entry` IN (24560,25560) AND `mechanic_immune_mask`=617559935;

-- Script names for spells of Burning Crusade dungeons whose client data has no effect of its own (see the C++ changes of this group)
DELETE FROM `spell_script_names` WHERE `spell_id` IN (30502,31427,32863,33401,34822,34852,35268,36123,36891,38252,38849,39346,39367,44141,44290,44586,70388) AND `ScriptName` IN ('spell_nethekurse_dark_spin','spell_underbog_allergies','spell_warl_seed_of_corruption_generic','spell_auchenai_possess','spell_botanica_arcane_flurry','spell_botanica_call_of_the_falcon','spell_ragin_flames_inferno','spell_arcatraz_overpower','spell_kagani_vanish','spell_mgt_prayer_of_mending');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(30502,'spell_nethekurse_dark_spin'),
(31427,'spell_underbog_allergies'),
(33401,'spell_auchenai_possess'),
(34822,'spell_botanica_arcane_flurry'),
(34852,'spell_botanica_call_of_the_falcon'),
(35268,'spell_ragin_flames_inferno'),
(39346,'spell_ragin_flames_inferno'),
(36891,'spell_arcatraz_overpower'),
(38849,'spell_arcatraz_overpower'),
(44290,'spell_kagani_vanish'),
(44586,'spell_mgt_prayer_of_mending'),
(32863,'spell_warl_seed_of_corruption_generic'),
(36123,'spell_warl_seed_of_corruption_generic'),
(38252,'spell_warl_seed_of_corruption_generic'),
(39367,'spell_warl_seed_of_corruption_generic'),
(44141,'spell_warl_seed_of_corruption_generic'),
(70388,'spell_warl_seed_of_corruption_generic');

-- Thirteen casters of these dungeons used their main spell (Shadow Bolt, Fireball, Lightning Bolt, Arcane Missiles ...) only once per fight, right after the pull:
-- the row "Between 30-100% Mana - Decrement Phase By 1" has no phase, so it ended phase 1, in which the spell is repeated, after 0.1 seconds.
-- It belongs to phase 2 (out of mana), like the same row of 59 other creatures.
UPDATE `smart_scripts` SET `event_phase_mask`=2 WHERE `source_type`=0 AND `event_type`=3 AND `action_type`=23 AND `action_param2`=1 AND `event_phase_mask`=0 AND ((`entryorguid`=17960 AND `id`=9) OR (`entryorguid`=17961 AND `id`=12) OR (`entryorguid`=18171 AND `id`=12) OR (`entryorguid`=18319 AND `id`=13) OR (`entryorguid`=18394 AND `id`=10) OR (`entryorguid`=18493 AND `id`=12) OR (`entryorguid`=18499 AND `id`=12) OR (`entryorguid`=18558 AND `id`=12) OR (`entryorguid`=18634 AND `id`=12) OR (`entryorguid`=18639 AND `id`=12) OR (`entryorguid`=18640 AND `id`=13) OR (`entryorguid`=18701 AND `id`=9) OR (`entryorguid`=18995 AND `id`=17));

-- Coilfang Soothsayer: Decayed Intellect and Domination have a repeat time but were marked as not repeatable
UPDATE `smart_scripts` SET `event_flags`=6, `comment`=REPLACE(`comment`,' (No Repeat)','') WHERE `entryorguid`=17960 AND `source_type`=0 AND `id` IN (10,11) AND `event_type`=0;

-- Shadowmoon Summoner: the first Flamestrike (after 12 to 14 seconds) always interrupted Summon Felhound Manastalker (started after 10.5 to 13 seconds, cast time 5 seconds), which is cast only once
UPDATE `smart_scripts` SET `action_param2`=0 WHERE `entryorguid`=17395 AND `source_type`=0 AND `id` IN (15,16) AND `action_param1` IN (18399,16102);

-- Wastewalker Slave and Cabal Familiar: the pull leads to phase 1, but Frostbolt and Firebolt were repeated in phase 2 only, so they were cast once per fight (and again below 15% health by the Slave)
UPDATE `smart_scripts` SET `event_phase_mask`=1 WHERE `source_type`=0 AND ((`entryorguid`=17963 AND `id` IN (4,7,8,9,10,11,12)) OR (`entryorguid`=18641 AND `id` IN (3,6,7,8,9,10,11)));
UPDATE `smart_scripts` SET `event_phase_mask`=2 WHERE `source_type`=0 AND `event_type`=3 AND `action_type`=23 AND ((`entryorguid`=17963 AND `id`=13) OR (`entryorguid`=18641 AND `id`=12));

-- ===== second pass (2026-12-25) =====

-- Vazruden's Mark (30690, taunts Nazan): the area spell had no condition for its target, so it hit nobody
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=30690;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,30690,0,0,31,0,3,17536,0,0,0,0,'','Vazruden''s Mark - target Nazan');

-- Wrath-Scryer Soccothrates, Charge (35754): runs to his charge target and lights the fire line behind him
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=35754;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,35754,0,0,31,0,3,21030,0,0,0,0,'','Charge - target Wrath-Scryer''s Charge Target'),
(13,4,35754,0,0,31,0,3,20978,0,0,0,0,'','Charge - lights Wrath-Scryer''s Felfire');

-- Pathaleon the Calculator, Disgruntled Anger (35289): he rages himself, the only allowed target was a creature of the Black Temple
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=35289 AND `ElseGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,35289,0,1,31,0,3,19220,0,0,0,0,'','Disgruntled Anger - target Pathaleon the Calculator');

-- Unbound Devastator: in normal mode it cast 'Transporter Malfunction' (36897) instead of Deafening Roar (36887). Heroic mode was right (38850).
UPDATE `smart_scripts` SET `action_param1`=36887, `comment`='Unbound Devastator - In Combat - Cast \'Deafening Roar\' (Normal Dungeon)' WHERE `entryorguid`=20881 AND `source_type`=0 AND `id`=0 AND `action_param1`=36897;

-- Seven casters and archers used the normal AND the heroic version of the same spell in both modes (rows without a difficulty flag): twice the number of casts,
-- heroic damage in normal mode, and the two versions interrupted each other
UPDATE `smart_scripts` SET `event_flags`=`event_flags`|2 WHERE `source_type`=0 AND (`event_flags`&30)=0 AND ((`entryorguid`=16704 AND `id` IN (2,4,17)) OR (`entryorguid`=17270 AND `id` IN (2,4)) OR (`entryorguid`=17395 AND `id`=1) OR (`entryorguid`=17670 AND `id` IN (2,4,17,21)) OR (`entryorguid`=17694 AND `id`=1) OR (`entryorguid`=19508 AND `id`=1) OR (`entryorguid`=24685 AND `id` IN (1,3,15)));
UPDATE `smart_scripts` SET `event_flags`=`event_flags`|4 WHERE `source_type`=0 AND (`event_flags`&30)=0 AND ((`entryorguid`=16704 AND `id` IN (6,8,19,21)) OR (`entryorguid`=17270 AND `id` IN (6,8)) OR (`entryorguid`=17395 AND `id`=4) OR (`entryorguid`=17670 AND `id` IN (6,8,19,23)) OR (`entryorguid`=17694 AND `id`=4) OR (`entryorguid`=19508 AND `id`=4) OR (`entryorguid`=24685 AND `id` IN (5,7,17)));

-- Shadowmoon Darkcaster: Fear (every 7 to 11 seconds) broke every Rain of Fire (channelled, 9 seconds). Fear now waits for the end of the channel.
UPDATE `smart_scripts` SET `action_param2`=0 WHERE `entryorguid`=17694 AND `source_type`=0 AND `id`=15 AND `action_param1`=12542;

-- Sunseeker Botanist: in normal mode he healed with a Regrowth of a level 60 druid (27637, 4600 to 5400 plus 4900 over time), six times stronger than his heroic one (39125). 34361 is his own spell.
UPDATE `smart_scripts` SET `action_param1`=34361 WHERE `entryorguid`=18422 AND `source_type`=0 AND `id`=0 AND `action_param1`=27637;

-- Sunseeker Botanist: Rejuvenate Plant and Nature's Rage work on the plants next to him (Greater Frayer 19557, Frayer 18587). The condition named 19554, Dimensius the All-Devouring.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (34254,34350,39126);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,34254,0,0,31,0,3,19557,0,0,0,0,'','Rejuvenate Plant - target Greater Frayer'),
(13,1,34254,0,1,31,0,3,18587,0,0,0,0,'','Rejuvenate Plant - target Frayer'),
(13,1,39126,0,0,31,0,3,19557,0,0,0,0,'','Rejuvenate Plant - target Greater Frayer'),
(13,1,39126,0,1,31,0,3,18587,0,0,0,0,'','Rejuvenate Plant - target Frayer'),
(13,7,34350,0,0,31,0,3,19557,0,0,0,0,'','Nature''s Rage - target Greater Frayer'),
(13,7,34350,0,1,31,0,3,18587,0,0,0,0,'','Nature''s Rage - target Frayer');

-- Skills which belong to these creatures (creature_template.spell1-8) but were never used by any script. All timers are estimates, taken from creatures with the same spell where there is one.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=17994 AND `id`=1) OR (`entryorguid`=17994 AND `id`=2) OR (`entryorguid`=17994 AND `id`=3) OR (`entryorguid`=20902 AND `id`=3) OR (`entryorguid`=20902 AND `id`=4) OR (`entryorguid`=19509 AND `id`=4) OR (`entryorguid`=18422 AND `id`=2) OR (`entryorguid`=18422 AND `id`=3) OR (`entryorguid`=18422 AND `id`=4) OR (`entryorguid`=19953 AND `id`=1) OR (`entryorguid`=19231 AND `id`=1) OR (`entryorguid`=19231 AND `id`=2) OR (`entryorguid`=19712 AND `id`=3) OR (`entryorguid`=19712 AND `id`=4) OR (`entryorguid`=19713 AND `id`=1) OR (`entryorguid`=19713 AND `id`=2) OR (`entryorguid`=20059 AND `id`=3) OR (`entryorguid`=17940 AND `id`=2) OR (`entryorguid`=17940 AND `id`=3) OR (`entryorguid`=17264 AND `id`=1) OR (`entryorguid`=16704 AND `id`=24) OR (`entryorguid`=18638 AND `id`=15) OR (`entryorguid`=17478 AND `id`=3) OR (`entryorguid`=17826 AND `id`=15) OR (`entryorguid`=17826 AND `id`=16));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(17994,0,1,0,0,0,100,6,5000,8000,9000,12000,0,11,35401,0,0,0,0,0,5,35,0,0,0,0,0,0,'Bloodwarder Falconer - In Combat - Cast \'Arcane Shot\' (Dungeon)'),
(17994,0,2,0,0,0,100,6,8000,12000,15000,20000,0,11,34879,0,0,0,0,0,5,30,0,0,0,0,0,0,'Bloodwarder Falconer - In Combat - Cast \'Multi-Shot\' (Dungeon)'),
(17994,0,3,0,2,0,100,6,0,30,15000,20000,0,11,31567,1,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodwarder Falconer - Between 0-30% Health - Cast \'Deterrence\' (Dungeon)'),
(20902,0,3,0,0,0,100,2,6000,9000,15000,20000,0,11,36829,0,0,0,0,0,5,40,0,0,0,0,0,0,'Sargeron Hellcaller - In Combat - Cast \'Hell Rain\' (Normal Dungeon)'),
(20902,0,4,0,0,0,100,4,6000,9000,15000,20000,0,11,38917,0,0,0,0,0,5,40,0,0,0,0,0,0,'Sargeron Hellcaller - In Combat - Cast \'Hell Rain\' (Heroic Dungeon)'),
(19509,0,4,0,0,0,100,6,6000,9000,12000,16000,0,11,34640,0,0,0,0,0,2,0,0,0,0,0,0,0,'Sunseeker Harvester - In Combat - Cast \'Wilting Touch\' (Dungeon)'),
(18422,0,2,0,0,0,100,6,5000,8000,15000,20000,0,11,34350,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sunseeker Botanist - In Combat - Cast \'Nature\'s Rage\' (Dungeon)'),
(18422,0,3,0,0,0,100,2,9000,12000,25000,30000,0,11,34254,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sunseeker Botanist - In Combat - Cast \'Rejuvenate Plant\' (Normal Dungeon)'),
(18422,0,4,0,0,0,100,4,9000,12000,25000,30000,0,11,39126,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sunseeker Botanist - In Combat - Cast \'Rejuvenate Plant\' (Heroic Dungeon)'),
(19953,0,1,0,0,0,100,6,3000,5000,8000,12000,0,11,34745,0,0,0,0,0,28,30,1,1,0,0,0,0,'Frayer Protector - In Combat - Cast \'Shoot Thorns\' (Dungeon)'),
(19231,0,1,0,0,0,100,2,9000,12000,15000,20000,0,11,35056,0,0,0,0,0,5,20,0,0,0,0,0,0,'Mechanar Crusher - In Combat - Cast \'Glob of Machine Fluid\' (Normal Dungeon)'),
(19231,0,2,0,0,0,100,4,9000,12000,15000,20000,0,11,38923,0,0,0,0,0,5,20,0,0,0,0,0,0,'Mechanar Crusher - In Combat - Cast \'Glob of Machine Fluid\' (Heroic Dungeon)'),
(19712,0,3,0,0,0,100,2,9000,12000,15000,20000,0,11,35056,0,0,0,0,0,5,20,0,0,0,0,0,0,'Mechanar Driller - In Combat - Cast \'Glob of Machine Fluid\' (Normal Dungeon)'),
(19712,0,4,0,0,0,100,4,9000,12000,15000,20000,0,11,38923,0,0,0,0,0,5,20,0,0,0,0,0,0,'Mechanar Driller - In Combat - Cast \'Glob of Machine Fluid\' (Heroic Dungeon)'),
(19713,0,1,0,0,0,100,2,9000,12000,15000,20000,0,11,35056,0,0,0,0,0,5,20,0,0,0,0,0,0,'Mechanar Wrecker - In Combat - Cast \'Glob of Machine Fluid\' (Normal Dungeon)'),
(19713,0,2,0,0,0,100,4,9000,12000,15000,20000,0,11,38923,0,0,0,0,0,5,20,0,0,0,0,0,0,'Mechanar Wrecker - In Combat - Cast \'Glob of Machine Fluid\' (Heroic Dungeon)'),
(20059,0,3,0,0,0,100,6,1000,3000,8000,12000,0,11,21668,0,0,0,0,0,2,0,0,0,0,0,0,0,'Sunseeker Netherbinder - In Combat - Cast \'Starfire\' (Dungeon)'),
(17940,0,2,0,0,0,100,2,18000,20000,25000,27000,0,11,31581,0,0,0,0,0,5,30,0,0,0,0,0,0,'Coilfang Technician - In Combat - Cast \'Blizzard\' (Normal Dungeon)'),
(17940,0,3,0,0,0,100,4,18000,20000,25000,27000,0,11,39416,0,0,0,0,0,5,30,0,0,0,0,0,0,'Coilfang Technician - In Combat - Cast \'Blizzard\' (Heroic Dungeon)'),
(17264,0,1,0,0,0,100,6,8000,12000,20000,25000,0,11,30621,0,0,0,0,0,2,0,0,0,0,0,0,0,'Bonechewer Ravener - In Combat - Cast \'Kidney Shot\' (Dungeon)'),
(16704,0,24,0,0,0,100,2,8000,12000,30000,35000,0,11,19503,0,0,0,0,0,5,20,0,0,0,0,0,0,'Shattered Hand Sharpshooter - In Combat - Cast \'Scatter Shot\' (Normal Dungeon)'),
(18638,0,15,0,0,0,100,6,8000,12000,18000,24000,0,11,19812,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cabal Zealot - In Combat - Cast \'Enrage\' (Dungeon)'),
(17478,0,3,0,0,0,100,6,6000,9000,15000,20000,0,11,30659,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bleeding Hollow Scryer - In Combat - Cast \'Fel Infusion\' (Dungeon)'),
(17826,0,15,0,0,0,100,6,6000,9000,8000,12000,0,11,31566,0,0,0,0,0,2,0,0,0,0,0,0,0,'Swamplord Musel\'ek - In Combat - Cast \'Raptor Strike\' (Dungeon)'),
(17826,0,16,0,2,0,100,6,0,30,15000,20000,0,11,31567,1,0,0,0,0,1,0,0,0,0,0,0,0,'Swamplord Musel\'ek - Between 0-30% Health - Cast \'Deterrence\' (Dungeon)');

-- Shattered Hand Houndmaster (Volley) and Swamplord Musel'ek (Multi-Shot): both shots have a minimum range of 5 yards but were aimed at the tank or at anybody, so they failed with 'too close'.
-- They now aim at the player who is the farthest away (which player is an estimate).
UPDATE `smart_scripts` SET `target_type`=28, `target_param1`=30, `target_param2`=1, `target_param3`=1 WHERE `source_type`=0 AND `action_type`=11 AND ((`entryorguid`=17670 AND `id`=17 AND `action_param1`=34100) OR (`entryorguid`=17670 AND `id`=19 AND `action_param1`=35950) OR (`entryorguid`=17826 AND `id`=7 AND `action_param1`=34974));

-- Murkblood Spearman (Viper Sting) and Avian Warhawk (Sonic Charge): the spells cannot be used on a target in melee range (Sonic Charge 8 to 25 yards) but were aimed at anybody, so most casts failed with 'too close'.
-- They now aim at the player who is the farthest away (which player is an estimate).
UPDATE `smart_scripts` SET `target_type`=28, `target_param1`=IF(`entryorguid`=21904,25,35), `target_param2`=1, `target_param3`=1 WHERE `source_type`=0 AND `action_type`=11 AND ((`entryorguid`=17729 AND `id`=17 AND `action_param1`=31407) OR (`entryorguid`=17729 AND `id`=19 AND `action_param1`=39413) OR (`entryorguid`=21904 AND `id`=0 AND `action_param1`=38059) OR (`entryorguid`=21904 AND `id`=1 AND `action_param1`=39197));

-- Coilfang Leper: one third of them are melee fighters (phase 5), but the row that allows them to move had the phase mask of phase 4, which is never reached. They stood still for the whole fight and never used Sunder Armor or Strike.
UPDATE `smart_scripts` SET `event_phase_mask`=16, `comment`='Coilfang Leper - In Combat - Enable Combat Movement (Phase 5) (No Repeat) (Dungeon)' WHERE `source_type`=0 AND `entryorguid`=21338 AND `id`=28 AND `action_type`=21;

-- Skills that the client data (creature_template.spell1-8) and the ability lists of the time name, but that no row ever cast.
-- All timers and targets are estimates.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=17771 AND `id`=46) OR (`entryorguid`=18640 AND `id`=14) OR (`entryorguid`=21338 AND `id`=37));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(17771,0,46,0,0,0,100,6,8000,12000,15000,20000,0,11,12248,0,0,0,0,0,5,30,0,0,0,0,0,0,'Murkblood Oracle - In Combat - Cast \'Amplify Damage\' (Dungeon)'),
(18640,0,14,0,0,0,100,6,6000,10000,18000,24000,0,11,32863,0,0,0,0,0,5,30,0,0,0,0,0,0,'Cabal Warlock - In Combat - Cast \'Seed of Corruption\' (Dungeon)'),
(21338,0,37,0,0,16,100,6,4000,7000,7000,11000,0,11,40505,0,0,0,0,0,2,0,0,0,0,0,0,0,'Coilfang Leper - In Combat - Cast \'Cleave\' (Phase 5) (Dungeon)');

-- Infinite Chronomancer (Arcane Explosion), Ethereum Slayer (Slaying Strike) and Unchained Doombringer (War Stomp): the heroic version of the spell was cast in normal mode too, together with the normal version, and the Chronomancer never cast it in heroic mode.
UPDATE `smart_scripts` SET `event_flags`=4, `comment`='Infinite Chronomancer - In Combat - Cast \'Arcane Explosion\' (Phase 3) (Heroic Dungeon)' WHERE `source_type`=0 AND `entryorguid`=17892 AND `id`=29 AND `action_type`=11 AND `action_param1`=33623;
UPDATE `smart_scripts` SET `event_flags`=4, `comment`='Ethereum Slayer - In Combat - Cast \'Slaying Strike\' (Heroic Dungeon)' WHERE `source_type`=0 AND `entryorguid`=20896 AND `id`=3 AND `action_type`=11 AND `action_param1`=38894;
UPDATE `smart_scripts` SET `event_flags`=4, `comment`='Unchained Doombringer - In Combat - Cast \'War Stomp\' (Heroic Dungeon)' WHERE `source_type`=0 AND `entryorguid`=20900 AND `id`=3 AND `action_type`=11 AND `action_param1`=38911;

-- Coilskar Witch: the normal and the heroic version of her shot (35946 and 22907) had no difficulty flag, so she fired both of them in both modes.
UPDATE `smart_scripts` SET `event_flags`=2, `comment`=IF(`id`=2,'Coilskar Witch - On Aggro - Cast \'Shoot\' (Normal Dungeon)','Coilskar Witch - Within 5-30 Range - Cast \'Shoot\' (Normal Dungeon)') WHERE `source_type`=0 AND `entryorguid`=24696 AND `id` IN (2,4) AND `action_type`=11 AND `action_param1`=35946;
UPDATE `smart_scripts` SET `event_flags`=4, `comment`=IF(`id`=6,'Coilskar Witch - On Aggro - Cast \'Shoot\' (Heroic Dungeon)','Coilskar Witch - Within 5-30 Range - Cast \'Shoot\' (Heroic Dungeon)') WHERE `source_type`=0 AND `entryorguid`=24696 AND `id` IN (6,8) AND `action_type`=11 AND `action_param1`=22907;

-- Avian Darkhawk: the heroic row checked the distance to the victim (8-25 yards) but aimed at a random player who is not the victim, whom nobody is when the creature is pulled. The charge was never used in heroic mode. Aimed at the victim like in normal mode.
UPDATE `smart_scripts` SET `target_type`=2 WHERE `source_type`=0 AND `entryorguid`=19429 AND `id`=1 AND `action_type`=11 AND `action_param1`=39197;

-- Ahunite Coldwave (Ahune): Bitter Blast has a minimum range of 5 yards but was aimed at the tank in melee range, so it always failed with 'too close'. It now aims at the player who is the farthest away (which player is an estimate).
UPDATE `smart_scripts` SET `target_type`=28, `target_param1`=45, `target_param2`=1, `target_param3`=1 WHERE `source_type`=0 AND `entryorguid`=25756 AND `id`=0 AND `action_type`=11 AND `action_param1`=46406;

-- Swamplord Musel'ek: the cast flag 1 (interrupt) of his shot stopped Aimed Shot (cast time 5 seconds) every time, even while the shot itself failed because the target was too close.
-- He also ran to his victim at once, so the shot (minimum range 5 yards) never worked. He now stands and shoots while the victim is 5 to 30 yards away, like the other riflemen and archers.
UPDATE `smart_scripts` SET `event_param1`=0, `event_param2`=0, `action_param2`=64, `comment`='Swamplord Musel\'ek - In Combat CMC - Cast \'Shoot\' (Dungeon)' WHERE `source_type`=0 AND `entryorguid`=17826 AND `id`=2 AND `action_type`=11 AND `action_param1`=22907;
-- His Hunter's Mark is an area spell which the core refuses because the caster has no target. The mark is now put on the chosen player directly.
UPDATE `smart_scripts` SET `action_type`=75, `comment`='Swamplord Musel\'ek - In Combat - Add Aura \'Hunter\'s Mark\' (Dungeon)' WHERE `source_type`=0 AND `entryorguid`=17826 AND `id`=3 AND `action_param1`=31615;
