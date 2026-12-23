-- Firelands: Shannox, Beth'tilac, Alysrazor, Baleroc

-- Shannox and Alysrazor had no spawn. The hounds are summoned by Shannox, their two spawns are replaced by the missing bosses.
DELETE FROM `creature` WHERE `map`=720 AND `id` IN (53691,52530,53694,53695);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`VerifiedBuild`) VALUES
(339184,53691,720,5723,5767,15,0,1,169,0,-1,0,0,47.88,-66.98,53.73,3.14,7200,0,0,1,0,0,0),
(339185,52530,720,5723,5766,15,0,1,169,0,-1,0,0,3,-276,115,1.5708,7200,0,0,1,0,0,0);

-- Patrol of Shannox
DELETE FROM `waypoint_data` WHERE `id`=5369100;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`move_type`) VALUES
(5369100,1,-57.2,6.1,55.9,0),
(5369100,2,-45.2,-5,55.5,0),
(5369100,3,-55.2,-36.9,57.6,0),
(5369100,4,-61.1,-51.6,57.6,0),
(5369100,5,-80.1,-62.1,55.5,0),
(5369100,6,-72.3,-84.8,56.9,0),
(5369100,7,-61.6,-117.8,55.5,0),
(5369100,8,-52.3,-69,57.3,0),
(5369100,9,-38.8,-43.3,55.6,0),
(5369100,10,-42.2,-3.1,55.3,0),
(5369100,11,-39.1,11.9,56.7,0),
(5369100,12,-36,41.6,55.5,0),
(5369100,13,-25.2,53,55.6,0),
(5369100,14,-53.9,57.9,55.7,0),
(5369100,15,-82.2,62.2,57.5,0),
(5369100,16,-99.8,47,59.7,0),
(5369100,17,-107.6,29.8,58.3,0),
(5369100,18,-95.9,11.3,57.6,0),
(5369100,19,-85.5,1.6,56.4,0);

-- Scripts
UPDATE `creature_template` SET `ScriptName`='boss_shannox' WHERE `entry` IN (53691);
UPDATE `creature_template` SET `ScriptName`='npc_shannox_riplimb' WHERE `entry` IN (53694);
UPDATE `creature_template` SET `ScriptName`='npc_shannox_rageface' WHERE `entry` IN (53695);
UPDATE `creature_template` SET `ScriptName`='npc_shannox_trap' WHERE `entry` IN (53713,53724);
UPDATE `creature_template` SET `ScriptName`='npc_shannox_crystal_prison' WHERE `entry` IN (53819);
UPDATE `creature_template` SET `ScriptName`='boss_bethtilac' WHERE `entry` IN (52498);
UPDATE `creature_template` SET `ScriptName`='npc_bethtilac_cinderweb_spinner' WHERE `entry` IN (52524);
UPDATE `creature_template` SET `ScriptName`='npc_bethtilac_spiderweb_filament' WHERE `entry` IN (53082);
UPDATE `creature_template` SET `ScriptName`='npc_bethtilac_cinderweb_drone' WHERE `entry` IN (52581);
UPDATE `creature_template` SET `ScriptName`='npc_bethtilac_cinderweb_spiderling' WHERE `entry` IN (52447);
UPDATE `creature_template` SET `ScriptName`='npc_bethtilac_engorged_broodling' WHERE `entry` IN (53745);
UPDATE `creature_template` SET `ScriptName`='npc_bethtilac_web_rip' WHERE `entry` IN (53450);
UPDATE `creature_template` SET `ScriptName`='boss_alysrazor' WHERE `entry` IN (52530);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_blazing_talon_initiate' WHERE `entry` IN (53369,53896);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_blazing_talon_clawshaper' WHERE `entry` IN (53734);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_blazing_broodmother' WHERE `entry` IN (53680,53900);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_molten_egg' WHERE `entry` IN (53681,53899);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_voracious_hatchling' WHERE `entry` IN (53509,53898);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_plump_lava_worm' WHERE `entry` IN (53520);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_brushfire' WHERE `entry` IN (53372);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_molten_feather' WHERE `entry` IN (53089);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_fiery_tornado' WHERE `entry` IN (53698);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_herald_of_the_burning_end' WHERE `entry` IN (53375);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_molten_meteor' WHERE `entry` IN (53489);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_molten_meteor_cover' WHERE `entry` IN (53784);
UPDATE `creature_template` SET `ScriptName`='npc_alysrazor_molten_boulder' WHERE `entry` IN (53496,53497,53498);

-- The filaments of the spinners can be climbed
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=53082;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (53082,53089);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(53082,98623,1,0),
(53089,97128,3,0);

-- Periodic auras of the Blazing Power rings and the Incendiary Clouds
UPDATE `creature_template_addon` SET `auras`='99462' WHERE `entry`=53554;
UPDATE `creature_template_addon` SET `auras`='99426' WHERE `entry`=53541;

-- Same immunities as the other bosses of the raid
UPDATE `creature_template` SET `mechanic_immune_mask`=650854271 WHERE `entry` IN (53691,53979,54079,54080,52498,53576,53577,53578,52530,54044,54045,54046,53494,53587,53588,53589);

-- Damage of the adds, same values as the other creatures of the raid
UPDATE `creature_template` SET `DamageModifier`=4 WHERE `entry` IN (52447,53745);
UPDATE `creature_template` SET `DamageModifier`=12 WHERE `entry` IN (52524,52581,53582,53369,54047,53896,54063,53734,54055,53509,54052,53898,54060);
UPDATE `creature_template` SET `DamageModifier`=15 WHERE `entry` IN (53583,53584,54048,54049,54064,54065,54053,54054,54061,54062);

-- Texts
DELETE FROM `creature_text` WHERE `CreatureID` IN (53691,52498,52530);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(53691,0,0,'Yes, I smell them too, Riplimb. Outsiders encroach on the Firelord\'s private grounds. Find their trail. Find them for me, that I may dispense punishment!',14,0,100,0,0,24584,52456,3,'Shannox - intro'),
(53691,1,0,'A-hah! The interlopers! Kill them. EAT THEM!',14,0,100,0,0,24565,52440,3,'Shannox - aggro'),
(53691,2,0,'Fetch your supper!',14,0,100,0,0,24569,52452,3,'Shannox - Hurl Spear'),
(53691,3,0,'Go for the throat!',14,0,100,0,0,24573,52458,3,'Shannox - Face Rage'),
(53691,4,0,'Now you burn!',14,0,100,0,0,24576,52453,3,'Shannox - Magma Rupture'),
(53691,4,1,'Twist in flames, interlopers!',14,0,100,0,0,24577,52457,3,'Shannox - Magma Rupture'),
(53691,5,0,'Riplimb! No... no! Oh, you terrible little beasts! How could you?!',14,0,100,0,0,24574,52454,3,'Shannox - Riplimb dies'),
(53691,6,0,'Oh, you murderers! Why? Why would you kill such a noble animal?',14,0,100,0,0,24575,52455,3,'Shannox - Rageface dies'),
(53691,7,0,'Now you stay dead!',14,0,100,0,0,24579,52448,3,'Shannox - slay'),
(53691,7,1,'The Firelord will be most pleased.',14,0,100,0,0,24580,52449,3,'Shannox - slay'),
(53691,7,2,'Dog food!',14,0,100,0,0,24578,52451,3,'Shannox - slay'),
(53691,8,0,'Ohh... the pain.  Lord of Fire, it hurts....',14,0,100,0,0,24568,52441,3,'Shannox - death'),
(53691,9,0,'You are marked for death. Flee, little one!',14,0,100,0,0,24595,52845,3,'Shannox - hunt'),
(53691,9,1,'You are being...hunted.',14,0,100,0,0,24594,52846,3,'Shannox - hunt'),
(53691,9,2,'Time to run. Shannox comes.',14,0,100,0,0,24593,52847,3,'Shannox - hunt'),
(53691,9,3,'The realm of fire will consume you!',14,0,100,0,0,24592,52848,3,'Shannox - hunt'),
(52498,0,0,'%s\'s smoldering body begins to flicker and combust!',41,0,100,0,0,8715,52554,3,'Beth\'tilac - announce Smoldering Devastation'),
(52498,1,0,'Spiderlings have been roused from their nest!',41,0,100,0,0,11778,52566,3,'Beth\'tilac - announce spiderlings'),
(52498,2,0,'Cinderweb Spinners dangle from above!',41,0,100,0,0,8714,52567,3,'Beth\'tilac - announce spinners'),
(52530,0,0,'I serve a new master now, mortals!',14,0,100,0,0,24426,52319,3,'Alysrazor - aggro'),
(52530,1,0,'I will burn you from the sky!',14,0,100,0,0,24435,52323,3,'Alysrazor - flight phase'),
(52530,2,0,'BURN!',14,0,100,0,0,24430,52320,3,'Alysrazor - slay'),
(52530,2,1,'For his glory!',14,0,100,0,0,24431,52321,3,'Alysrazor - slay'),
(52530,3,0,'These skies are MINE!',14,0,100,0,0,24434,52322,3,'Alysrazor - Fiery Vortex phase'),
(52530,4,0,'Fire...fire...',14,0,100,0,0,24436,52324,3,'Alysrazor - Burnout'),
(52530,5,0,'Reborn in flame!',14,0,100,0,0,24437,52325,3,'Alysrazor - Ignited'),
(52530,6,0,'The light...mustn\'t burn out...',14,0,100,0,0,24429,52326,3,'Alysrazor - death'),
(52530,7,0,'The Molten Eggs begin to hatch!',41,0,100,0,0,0,52313,3,'Alysrazor - announce eggs'),
(52530,8,0,'Alysrazor begins to fly in a rapid circle!  The harsh winds will remove Wings of Flame!',41,0,100,0,0,0,52314,3,'Alysrazor - announce circle'),
(52530,9,0,'|TInterface\\Icons\\ability_mage_firestarter.blp:20|t The harsh winds form a |cFFFF0000|Hspell:99794|h[Fiery Vortex]|h|r!',41,0,100,0,0,0,52315,3,'Alysrazor - announce Fiery Vortex'),
(52530,10,0,'|TInterface\\Icons\\spell_holiday_tow_spicecloud.blp:20|t Alysrazor\'s fire |cFFFF0000|Hspell:99432|h[Burns Out]|h|r!',41,0,100,0,0,0,52316,3,'Alysrazor - announce Burnout'),
(52530,11,0,'|TInterface\\Icons\\inv_elemental_primal_fire.blp:20|t Alysrazor\'s firey core |cFFFF0000|Hspell:99922|h[Re-Ignites]|h|r!',41,0,100,0,0,0,52317,3,'Alysrazor - announce Ignited'),
(52530,12,0,'|TInterface\\Icons\\spell_shaman_improvedfirenova.blp:20|t Alysrazor is at |cFFFF0000|Hspell:99925|h[Full Power]|h|r!',41,0,100,0,0,0,52318,3,'Alysrazor - announce Full Power'),
(52530,13,0,'|TInterface\\Icons\\spell_shaman_stormearthfire.blp:20|t Alysrazor begins to charge up a |cFFFF0000|Hspell:100744|h[Firestorm]|h|r!',41,0,100,0,0,24432,52788,3,'Alysrazor - announce Firestorm'),
(52530,14,0,'Alysrazor is unable to fully re-ignite!  Kill her quickly!',41,0,100,0,0,0,52346,3,'Alysrazor - announce berserk');

-- Baleroc: these two lines had no translation
UPDATE `creature_text` SET `BroadcastTextId`=52179 WHERE `CreatureID`=53494 AND `GroupID`=4 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=52650 WHERE `CreatureID`=53494 AND `GroupID`=7 AND `ID`=0;

-- Spell scripts
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_shannox_face_rage','spell_bethtilac_same_level','spell_bethtilac_random_target','spell_bethtilac_consume','spell_bethtilac_volatile_burst','spell_bethtilac_drone_fixate','spell_bethtilac_seeping_venom','spell_alysrazor_molten_feather','spell_alysrazor_wings_of_flame','spell_alysrazor_cancel_molten_feathers','spell_alysrazor_blazing_power','spell_alysrazor_gushing_wound','spell_alysrazor_harsh_winds','spell_alysrazor_firestorm','spell_baleroc_vital_spark','spell_baleroc_vital_flame');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(99947,'spell_shannox_face_rage'),
(98934,'spell_bethtilac_same_level'),
(100648,'spell_bethtilac_same_level'),
(100834,'spell_bethtilac_same_level'),
(100835,'spell_bethtilac_same_level'),
(99859,'spell_bethtilac_same_level'),
(100649,'spell_bethtilac_same_level'),
(100935,'spell_bethtilac_same_level'),
(100936,'spell_bethtilac_same_level'),
(99052,'spell_bethtilac_same_level'),
(98471,'spell_bethtilac_random_target'),
(100826,'spell_bethtilac_random_target'),
(100827,'spell_bethtilac_random_target'),
(100828,'spell_bethtilac_random_target'),
(99934,'spell_bethtilac_random_target'),
(100829,'spell_bethtilac_random_target'),
(100830,'spell_bethtilac_random_target'),
(100831,'spell_bethtilac_random_target'),
(97202,'spell_bethtilac_random_target'),
(99332,'spell_bethtilac_consume'),
(100642,'spell_bethtilac_consume'),
(99990,'spell_bethtilac_volatile_burst'),
(100838,'spell_bethtilac_volatile_burst'),
(99526,'spell_bethtilac_drone_fixate'),
(99130,'spell_bethtilac_seeping_venom'),
(97128,'spell_alysrazor_molten_feather'),
(98619,'spell_alysrazor_wings_of_flame'),
(99933,'spell_alysrazor_cancel_molten_feathers'),
(99461,'spell_alysrazor_blazing_power'),
(99308,'spell_alysrazor_gushing_wound'),
(100718,'spell_alysrazor_gushing_wound'),
(100719,'spell_alysrazor_gushing_wound'),
(100720,'spell_alysrazor_gushing_wound'),
(100024,'spell_alysrazor_gushing_wound'),
(100721,'spell_alysrazor_gushing_wound'),
(100722,'spell_alysrazor_gushing_wound'),
(100723,'spell_alysrazor_gushing_wound'),
(100640,'spell_alysrazor_harsh_winds'),
(100745,'spell_alysrazor_firestorm'),
(101664,'spell_alysrazor_firestorm'),
(101665,'spell_alysrazor_firestorm'),
(101666,'spell_alysrazor_firestorm'),
(99262,'spell_baleroc_vital_spark'),
(99263,'spell_baleroc_vital_flame');

-- Vital Spark reacts to direct heals
DELETE FROM `spell_proc` WHERE `SpellId`=99262;
INSERT INTO `spell_proc` (`SpellId`,`ProcFlags`,`SpellTypeMask`,`SpellPhaseMask`,`Chance`) VALUES
(99262,0x4000,0x2,0x2,100);

-- Targets of the encounter spells
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (98463,98885,99274,99275,99332,99335,99336,99411,99427,99461,99565,99605,99606,99757,99794,99816,99844,99919,99932,99933,100640,100642,100715,100716,100717,100725,100726,100727,100729,100730,100731,100733,100734,100735,100739,100740,100741,100744,100745,101410,101658,101659,101660,101661,101662,101663,101664,101665,101666,101729,101730,101731);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,99332,0,0,31,0,3,52447,0,0,0,0,'','Consume - Target is Cinderweb Spiderling'),
(13,3,100642,0,0,31,0,3,52447,0,0,0,0,'','Consume - Target is Cinderweb Spiderling'),
(13,1,99411,0,0,31,0,3,52498,0,0,0,0,'','Leech Venom - Target is Beth\'tilac'),
(13,1,99335,0,0,31,0,3,53521,0,0,0,0,'','Lava Spew - Target is Lava Worm Target'),
(13,1,99919,0,0,31,0,3,52530,0,0,0,0,'','Ignition - Target is Alysrazor'),
(13,2,100744,0,0,31,0,3,53723,0,0,0,0,'','Firestorm - Target is Alysrazor Timing Bunny'),
(13,5,99605,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,5,101658,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,5,101659,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,5,101660,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,1,99606,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,1,101661,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,1,101662,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,1,101663,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,1,100745,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,1,101664,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,1,101665,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,1,101666,0,0,31,0,4,0,0,0,0,0,'','Firestorm - Target is player'),
(13,1,98463,0,0,31,0,4,0,0,0,0,0,'','Volcanic Fire - Target is player'),
(13,3,99844,0,0,31,0,4,0,0,0,0,0,'','Blazing Claw - Target is player'),
(13,3,101729,0,0,31,0,4,0,0,0,0,0,'','Blazing Claw - Target is player'),
(13,3,101730,0,0,31,0,4,0,0,0,0,0,'','Blazing Claw - Target is player'),
(13,3,101731,0,0,31,0,4,0,0,0,0,0,'','Blazing Claw - Target is player'),
(13,1,101410,0,0,31,0,4,0,0,0,0,0,'','Molten Feather Bar - Target is player'),
(13,1,99932,0,0,31,0,4,0,0,0,0,0,'','Cancel Wings of Flame - Target is player'),
(13,3,99933,0,0,31,0,4,0,0,0,0,0,'','Cancel Molten Feathers - Target is player'),
(13,3,99461,0,0,31,0,4,0,0,0,0,0,'','Blazing Power - Target is player'),
(13,3,99461,0,0,1,0,99565,0,0,1,0,0,'','Blazing Power - Target does not have aura'),
(13,7,99565,0,0,31,0,4,0,0,0,0,0,'','Blazing Power Prevention - Target is player'),
(13,3,99427,0,0,31,0,4,0,0,0,0,0,'','Incendiary Cloud - Target is player'),
(13,3,100729,0,0,31,0,4,0,0,0,0,0,'','Incendiary Cloud - Target is player'),
(13,3,100730,0,0,31,0,4,0,0,0,0,0,'','Incendiary Cloud - Target is player'),
(13,3,100731,0,0,31,0,4,0,0,0,0,0,'','Incendiary Cloud - Target is player'),
(13,3,99427,0,0,1,0,99427,1,0,1,0,0,'','Incendiary Cloud - Target does not have aura'),
(13,3,100729,0,0,1,0,100729,1,0,1,0,0,'','Incendiary Cloud - Target does not have aura'),
(13,3,100730,0,0,1,0,100730,1,0,1,0,0,'','Incendiary Cloud - Target does not have aura'),
(13,3,100731,0,0,1,0,100731,1,0,1,0,0,'','Incendiary Cloud - Target does not have aura'),
(13,3,98885,0,0,31,0,4,0,0,0,0,0,'','Brushfire - Target is player'),
(13,3,100715,0,0,31,0,4,0,0,0,0,0,'','Brushfire - Target is player'),
(13,3,100716,0,0,31,0,4,0,0,0,0,0,'','Brushfire - Target is player'),
(13,3,100717,0,0,31,0,4,0,0,0,0,0,'','Brushfire - Target is player'),
(13,3,98885,0,0,1,0,98885,1,0,1,0,0,'','Brushfire - Target does not have aura'),
(13,3,100715,0,0,1,0,100715,1,0,1,0,0,'','Brushfire - Target does not have aura'),
(13,3,100716,0,0,1,0,100716,1,0,1,0,0,'','Brushfire - Target does not have aura'),
(13,3,100717,0,0,1,0,100717,1,0,1,0,0,'','Brushfire - Target does not have aura'),
(13,3,99336,0,0,1,0,99336,1,0,1,0,0,'','Lava Spew - Target does not have aura'),
(13,3,100725,0,0,1,0,100725,1,0,1,0,0,'','Lava Spew - Target does not have aura'),
(13,3,100726,0,0,1,0,100726,1,0,1,0,0,'','Lava Spew - Target does not have aura'),
(13,3,100727,0,0,1,0,100727,1,0,1,0,0,'','Lava Spew - Target does not have aura'),
(13,3,99274,0,0,31,0,4,0,0,0,0,0,'','Molten Meteor - Target is player'),
(13,3,99274,0,0,1,0,99274,1,0,1,0,0,'','Molten Meteor - Target does not have aura'),
(13,7,99275,0,0,31,0,4,0,0,0,0,0,'','Molten Boulder - Target is player'),
(13,7,99275,0,0,1,0,99275,2,0,1,0,0,'','Molten Boulder - Target does not have aura'),
(13,1,99794,0,0,31,0,4,0,0,0,0,0,'','Fiery Vortex - Target is player'),
(13,1,100640,0,0,31,0,4,0,0,0,0,0,'','Harsh Winds - Target is player'),
(13,3,99816,0,0,31,0,4,0,0,0,0,0,'','Fiery Tornado - Target is player'),
(13,3,100733,0,0,31,0,4,0,0,0,0,0,'','Fiery Tornado - Target is player'),
(13,3,100734,0,0,31,0,4,0,0,0,0,0,'','Fiery Tornado - Target is player'),
(13,3,100735,0,0,31,0,4,0,0,0,0,0,'','Fiery Tornado - Target is player'),
(13,3,99816,0,0,1,0,99816,1,0,1,0,0,'','Fiery Tornado - Target does not have aura'),
(13,3,100733,0,0,1,0,100733,1,0,1,0,0,'','Fiery Tornado - Target does not have aura'),
(13,3,100734,0,0,1,0,100734,1,0,1,0,0,'','Fiery Tornado - Target does not have aura'),
(13,3,100735,0,0,1,0,100735,1,0,1,0,0,'','Fiery Tornado - Target does not have aura'),
(13,1,99757,0,0,31,0,4,0,0,0,0,0,'','Blazing Buffet - Target is player'),
(13,1,100739,0,0,31,0,4,0,0,0,0,0,'','Blazing Buffet - Target is player'),
(13,1,100740,0,0,31,0,4,0,0,0,0,0,'','Blazing Buffet - Target is player'),
(13,1,100741,0,0,31,0,4,0,0,0,0,0,'','Blazing Buffet - Target is player');
