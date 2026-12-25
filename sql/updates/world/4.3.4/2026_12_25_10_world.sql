-- Creature skills of the Cataclysm raids

-- Theralion and Valiona: the spells that make the sibling die together with the dragon on the ground had no target condition, they killed the nearest player instead
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (95741,95742) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,95741,0,0,31,0,3,45992,0,0,0,0,'','Instakill Valiona - Target Valiona'),
(13,1,95742,0,0,31,0,3,45993,0,0,0,0,'','Instakill Theralion - Target Theralion');
-- Sinestra: Calen's Essence of the Red also doubled the attack speed of Sinestra and her brood, it is meant for the raid
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=87946 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,87946,0,0,31,0,3,45213,0,1,0,0,'','Essence of the Red - Do not target Sinestra'),
(13,3,87946,0,0,31,0,3,47265,0,1,0,0,'','Essence of the Red - Do not target Twilight Whelp'),
(13,3,87946,0,0,31,0,3,48047,0,1,0,0,'','Essence of the Red - Do not target Twilight Whelp'),
(13,3,87946,0,0,31,0,3,48048,0,1,0,0,'','Essence of the Red - Do not target Twilight Whelp'),
(13,3,87946,0,0,31,0,3,48049,0,1,0,0,'','Essence of the Red - Do not target Twilight Whelp'),
(13,3,87946,0,0,31,0,3,48050,0,1,0,0,'','Essence of the Red - Do not target Twilight Whelp'),
(13,3,87946,0,0,31,0,3,48415,0,1,0,0,'','Essence of the Red - Do not target Twilight Spitecaller'),
(13,3,87946,0,0,31,0,3,48436,0,1,0,0,'','Essence of the Red - Do not target Twilight Drake');
-- Conclave of Wind: Nurture summoned one creeper instead of five, Permafrost never did any damage
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_conclave_of_wind_nurture','spell_conclave_of_wind_permafrost');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(85422,'spell_conclave_of_wind_nurture'),
(86082,'spell_conclave_of_wind_permafrost'),
(93231,'spell_conclave_of_wind_permafrost'),
(93232,'spell_conclave_of_wind_permafrost'),
(93233,'spell_conclave_of_wind_permafrost');
-- Passive auras are read from the addon of the difficulty entry: these creatures only had them on 10 player normal difficulty.
-- Stormling (no damage), Al'Akir, Eye of Occu'thar, Flamewaker Subjugator and Taskmaster, Unstable Magma, Earthen Soldier (Dragon Soul)
UPDATE `creature_template_addon` SET `auras`='87906 87905' WHERE `entry` IN (50216,50230,50244);
UPDATE `creature_template_addon` SET `auras`='92039' WHERE `entry` IN (50203,50217,50231);
UPDATE `creature_template_addon` SET `auras`='96733' WHERE `entry`=56370;
UPDATE `creature_template_addon` SET `auras`='96995 97004' WHERE `entry`=56373;
UPDATE `creature_template_addon` SET `auras`='100525' WHERE `entry`=54526;
UPDATE `creature_template_addon` SET `auras`='100743' WHERE `entry`=54165;
-- The only spawn of the Flamewaker Taskmaster has its own addon row (waypoints) with empty auras, which hides the row of the template in every difficulty
UPDATE `creature_addon` SET `auras`='100743' WHERE `guid`=335532;
UPDATE `creature_template_addon` SET `auras`='100410 100566' WHERE `entry`=54527;
UPDATE `creature_template_addon` SET `auras`='107849' WHERE `entry`=57293;
-- Beth'tilac: The Widow's Kiss triggered nothing, the trigger is missing in the client data (the growth of the damage per tick is an estimate)
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_bethtilac_widows_kiss','spell_bethtilac_widows_kiss_damage');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(99476,'spell_bethtilac_widows_kiss'),
(99506,'spell_bethtilac_widows_kiss_damage');
-- Lord Rhyolith: Fuse of the Liquid Obsidian hit the nearest unit and did not restore the Obsidian Armor
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_rhyolith_fuse';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(99875,'spell_rhyolith_fuse');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=99875 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,5,99875,0,0,31,0,3,52558,0,0,0,0,'','Fuse - Target Lord Rhyolith'),
(13,5,99875,0,1,31,0,3,54192,0,0,0,0,'','Fuse - Target Lord Rhyolith (damaged)'),
(13,5,99875,0,2,31,0,3,54199,0,0,0,0,'','Fuse - Target Lord Rhyolith (damaged)');
-- Blazing Monstrosity: the missiles of the Molten Barrage had no destination and never hit anything
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_alysrazor_molten_barrage';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(100071,'spell_alysrazor_molten_barrage'),
(100074,'spell_alysrazor_molten_barrage');
-- Majordomo Staghelm: Fury did not raise the damage of Flame Scythe and Leaping Flames
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_majordomo_staghelm_flame_scythe','spell_majordomo_staghelm_leaping_flames_damage');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(98474,'spell_majordomo_staghelm_flame_scythe'),
(100212,'spell_majordomo_staghelm_flame_scythe'),
(100213,'spell_majordomo_staghelm_flame_scythe'),
(100214,'spell_majordomo_staghelm_flame_scythe'),
(98535,'spell_majordomo_staghelm_leaping_flames_damage'),
(100206,'spell_majordomo_staghelm_leaping_flames_damage'),
(100207,'spell_majordomo_staghelm_leaping_flames_damage'),
(100208,'spell_majordomo_staghelm_leaping_flames_damage');
-- Molten Lord: Summon Lava Jets (99555) only marked the players, the eruptions beneath them (99538 -> 99552) were never cast
DELETE FROM `spell_script_names` WHERE `spell_id`=99555 AND `ScriptName`='spell_firelands_summon_lava_jets';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (99555,'spell_firelands_summon_lava_jets');
-- Molten Lord: the legendary quest aura (101617) is meant for players, without a condition every cast (5 lords, every 5 seconds) put it on all 435 creatures of the instance
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=101617;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,101617,0,0,31,0,4,0,0,0,0,0,'','Legendary Quest Aura - only players');
-- Dragon Soul: the teleport from the Skyfire to Deathwing's back (106054) searched its random point from the place of the player and put everybody back on the deck
DELETE FROM `spell_script_names` WHERE `spell_id`=106054 AND `ScriptName`='spell_blackhorn_teleport_deathwings_back';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (106054,'spell_blackhorn_teleport_deathwings_back');
-- Madness of Deathwing: the aspects never cast Expose Weakness (106588, 106600, 106613, 106624 and their difficulty versions:
-- the limb takes 100% more damage) while Deathwing casts Cataclysm. The boss script casts it now, the spells need a list of
-- possible targets.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (106588,109582,109583,109584,106600,109619,109620,109621,106613,109637,109638,109639,106624,109728,109729,109730) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,106588,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,106588,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,106588,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109582,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109582,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109582,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109583,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109583,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109583,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109584,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109584,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109584,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,106600,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,106600,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,106600,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109619,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109619,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109619,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109620,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109620,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109620,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109621,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109621,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109621,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,106613,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,106613,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,106613,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109637,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109637,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109637,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109638,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109638,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109638,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109639,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109639,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109639,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,106624,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,106624,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,106624,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109728,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109728,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109728,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109729,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109729,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109729,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle'),
(13,1,109730,0,0,31,0,3,56167,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109730,0,1,31,0,3,56846,0,0,0,0,'','Expose Weakness - Target Arm Tentacle'),
(13,1,109730,0,2,31,0,3,56168,0,0,0,0,'','Expose Weakness - Target Wing Tentacle');
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_madness_of_deathwing_expose_weakness';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(106588,'spell_madness_of_deathwing_expose_weakness'),
(109582,'spell_madness_of_deathwing_expose_weakness'),
(109583,'spell_madness_of_deathwing_expose_weakness'),
(109584,'spell_madness_of_deathwing_expose_weakness'),
(106600,'spell_madness_of_deathwing_expose_weakness'),
(109619,'spell_madness_of_deathwing_expose_weakness'),
(109620,'spell_madness_of_deathwing_expose_weakness'),
(109621,'spell_madness_of_deathwing_expose_weakness'),
(106613,'spell_madness_of_deathwing_expose_weakness'),
(109637,'spell_madness_of_deathwing_expose_weakness'),
(109638,'spell_madness_of_deathwing_expose_weakness'),
(109639,'spell_madness_of_deathwing_expose_weakness'),
(106624,'spell_madness_of_deathwing_expose_weakness'),
(109728,'spell_madness_of_deathwing_expose_weakness'),
(109729,'spell_madness_of_deathwing_expose_weakness'),
(109730,'spell_madness_of_deathwing_expose_weakness');
-- Dragon Soul, Ancient Water Lord: Flood (107791) always failed (it is aimed at the target of its own channel), the script gives it a target
DELETE FROM `spell_script_names` WHERE `spell_id`=107791 AND `ScriptName`='spell_dragon_soul_flood';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (107791,'spell_dragon_soul_flood');
-- Dragon Soul, Earthen Soldier: Twilight Rage (107872) costs 100 energy, every Twilight Corruption (107852) gives 34 of it and nothing else does.
-- The spell was tried once at 30% health and nearly always failed for lack of energy. Now it is tried whenever Twilight Corruption has given energy (estimate: the original condition is unknown, it follows from the energy cost).
UPDATE `smart_scripts` SET `event_type`=8, `event_flags`=542, `event_param1`=107852, `event_param2`=0, `event_param3`=0, `event_param4`=0, `action_param2`=0, `comment`='Earthen Soldier - On Spellhit \'Twilight Corruption\' - Cast \'Twilight Rage\' (Dungeon & Raid)' WHERE `entryorguid`=57159 AND `source_type`=0 AND `id`=2 AND `link`=0;
-- Ascendant Council (heroic): the Frozen Orb (92267) was summoned on the balcony next to Feludius instead of next to its target and never reached anybody
DELETE FROM `spell_script_names` WHERE `spell_id`=92267 AND `ScriptName`='spell_feludius_frozen_orb';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (92267,'spell_feludius_frozen_orb');
-- Shannox and Riplimb: Jagged Tear, triggered by Arcing Slash and Limb Rip, failed (out of range) unless the victim stood inside of both combat reaches
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_shannox_jagged_tear';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(99931,'spell_shannox_jagged_tear'),
(101201,'spell_shannox_jagged_tear'),
(101202,'spell_shannox_jagged_tear'),
(101203,'spell_shannox_jagged_tear'),
(99832,'spell_shannox_jagged_tear');
