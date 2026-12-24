-- Bastion of Twilight - Sinestra (heroic only)
SET @SINESTRA    := 45213;
SET @CALEN       := 46277;
SET @EGG         := 46842;
SET @ESSENCE     := 48018;
SET @SPITECALLER := 48415;
SET @DRAKE       := 48436;
SET @ORB         := 49862;
SET @FLAMES      := 51629;

-- Sinestra can be attacked and has the same immunities as the other bosses of the raid
UPDATE `creature_template` SET `unit_flags`=64, `mechanic_immune_mask`=650854271, `difficulty_entry_3`=49744, `ScriptName`='boss_sinestra' WHERE `entry`=@SINESTRA;
UPDATE `creature_template` SET `ScriptName`='npc_sinestra_calen' WHERE `entry`=@CALEN;
UPDATE `creature_template` SET `difficulty_entry_3`=49989, `ScriptName`='npc_sinestra_pulsing_twilight_egg' WHERE `entry`=@EGG;
UPDATE `creature_template` SET `difficulty_entry_3`=49969, `DamageModifier`=4, `ScriptName`='npc_sinestra_twilight_spitecaller' WHERE `entry`=@SPITECALLER;
UPDATE `creature_template` SET `difficulty_entry_3`=49967, `DamageModifier`=8, `ScriptName`='npc_sinestra_twilight_drake' WHERE `entry`=@DRAKE;
UPDATE `creature_template` SET `DamageModifier`=2.5, `ScriptName`='npc_sinestra_twilight_whelp' WHERE `entry` IN (47265, 48047, 48048, 48049, 48050);
UPDATE `creature_template` SET `difficulty_entry_3`=49990 WHERE `entry`=47265;
UPDATE `creature_template` SET `difficulty_entry_3`=49991 WHERE `entry`=48047;
UPDATE `creature_template` SET `difficulty_entry_3`=49992 WHERE `entry`=48048;
UPDATE `creature_template` SET `difficulty_entry_3`=49993 WHERE `entry`=48049;
UPDATE `creature_template` SET `difficulty_entry_3`=49994 WHERE `entry`=48050;
UPDATE `creature_template` SET `minlevel`=88, `maxlevel`=88, `unit_flags`=33554432, `ScriptName`='npc_sinestra_twilight_essence' WHERE `entry`=@ESSENCE;
-- The orbs are slightly slower than a running player
UPDATE `creature_template` SET `minlevel`=88, `maxlevel`=88, `unit_flags`=33554432, `speed_run`=0.857143, `ScriptName`='npc_sinestra_shadow_orb' WHERE `entry`=@ORB;
UPDATE `creature_template` SET `ScriptName`='npc_sinestra_twilight_flames' WHERE `entry`=@FLAMES;

-- 25 player heroic versions, they only differ in their health
UPDATE `creature_template` `d` JOIN `creature_template` `b` ON `b`.`difficulty_entry_3`=`d`.`entry`
SET `d`.`minlevel`=`b`.`minlevel`, `d`.`maxlevel`=`b`.`maxlevel`, `d`.`HealthScalingExpansion`=`b`.`HealthScalingExpansion`, `d`.`faction`=`b`.`faction`, `d`.`npcflag`=`b`.`npcflag`,
    `d`.`speed_walk`=`b`.`speed_walk`, `d`.`speed_run`=`b`.`speed_run`, `d`.`dmgschool`=`b`.`dmgschool`, `d`.`BaseAttackTime`=`b`.`BaseAttackTime`, `d`.`RangeAttackTime`=`b`.`RangeAttackTime`,
    `d`.`BaseVariance`=`b`.`BaseVariance`, `d`.`RangeVariance`=`b`.`RangeVariance`, `d`.`unit_class`=`b`.`unit_class`, `d`.`unit_flags`=`b`.`unit_flags`, `d`.`unit_flags2`=`b`.`unit_flags2`,
    `d`.`type_flags`=`b`.`type_flags`, `d`.`DamageModifier`=`b`.`DamageModifier`, `d`.`movementId`=`b`.`movementId`, `d`.`mechanic_immune_mask`=`b`.`mechanic_immune_mask`, `d`.`flags_extra`=`b`.`flags_extra`,
    `d`.`StaticFlags`=`b`.`StaticFlags`, `d`.`StaticFlags2`=`b`.`StaticFlags2`, `d`.`StaticFlags3`=`b`.`StaticFlags3`, `d`.`StaticFlags4`=`b`.`StaticFlags4`, `d`.`StaticFlags5`=`b`.`StaticFlags5`
WHERE `b`.`entry` IN (@SINESTRA, @EGG, @SPITECALLER, @DRAKE, 47265, 48047, 48048, 48049, 48050);

-- Those auras are handled by the scripts
UPDATE `creature_addon` SET `auras`='' WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `map`=671 AND `id` IN (@CALEN, @FLAMES));
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry` IN (@CALEN, @FLAMES);

-- Cache of the Broodmother: only available in heroic mode and hidden until Sinestra has been defeated
UPDATE `gameobject` SET `spawnMask`=12, `spawntimesecs`=-604800 WHERE `guid`=211120 AND `id`=208045;
DELETE FROM `spawn_group` WHERE `groupId`=1 AND `spawnType`=1 AND `spawnId`=211120;
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(1, 1, 211120);

-- Loot mode 1: 10 player, loot mode 2: 25 player
DELETE FROM `gameobject_loot_template` WHERE `Entry`=36000 AND `Item` IN (1, 2);
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(36000, 1, 34411, 100, 0, 0, 1, 1, 3, 3, 'Random Loot (Cache of the Broodmother Heroic 10 Man)'),
(36000, 2, 34411, 100, 0, 0, 2, 1, 6, 6, 'Random Loot (Cache of the Broodmother Heroic 25 Man)');
-- The referenced items have to be available in both loot modes
UPDATE `reference_loot_template` SET `LootMode`=3 WHERE `Entry`=34411;

DELETE FROM `creature_text` WHERE `CreatureID` IN (@SINESTRA, @CALEN);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(45213, 0, 0, 'We were fools to entrust an imbecile like Cho''gall with such a sacred duty! I will deal with you intruders myself!', 14, 0, 100, 0, 0, 20199, 46340, 0, 'Sinestra - SAY_AGGRO'),
(45213, 1, 0, 'My brood will feed on your bones!', 14, 0, 100, 0, 0, 20201, 46343, 0, 'Sinestra - SAY_SLAY'),
(45213, 1, 1, 'Powerless....', 14, 0, 100, 0, 0, 20202, 46344, 0, 'Sinestra - SAY_SLAY'),
(45213, 2, 0, 'Feed, children!  Take your fill from their meaty husks!', 14, 0, 100, 0, 0, 20207, 48282, 0, 'Sinestra - SAY_SUMMON_WHELPS'),
(45213, 3, 0, 'Suffer!', 14, 0, 100, 0, 0, 20209, 49732, 0, 'Sinestra - SAY_FLAME_BREATH'),
(45213, 3, 1, 'Feel my hatred!', 14, 0, 100, 0, 0, 20210, 49734, 0, 'Sinestra - SAY_FLAME_BREATH'),
(45213, 4, 0, 'I tire of this.  Do you see this clutch amidst which you stand?  I have nurtured the spark within them, but that life-force is and always will be mine.  Behold, power beyond your comprehension!', 14, 0, 100, 0, 0, 20204, 46345, 0, 'Sinestra - SAY_PHASE_TWO'),
(45213, 5, 0, 'You mistake this for weakness?  Fool!', 14, 0, 100, 0, 0, 20203, 47291, 0, 'Sinestra - SAY_MANA_BARRIER'),
(45213, 6, 0, 'The energy infused within my clutch is mine to reclaim!', 14, 0, 100, 0, 0, 20208, 49730, 0, 'Sinestra - SAY_HARNESS_EGGS'),
(45213, 7, 0, 'The barrier protecting the Pulsing Twilight Eggs dissipates as Sinestra harnesses their power!', 41, 0, 100, 0, 0, 0, 50725, 0, 'Sinestra - SAY_ANNOUNCE_HARNESS_EGGS'),
(45213, 8, 0, 'Come forth, children of twilight....', 14, 0, 100, 0, 0, 20211, 49738, 0, 'Sinestra - SAY_SUMMON_BROOD'),
(45213, 8, 1, 'Your mother calls!', 14, 0, 100, 0, 0, 20212, 49739, 0, 'Sinestra - SAY_SUMMON_BROOD'),
(45213, 9, 0, 'Enough!  Drawing upon this source will set us back months.  You should feel honored to be worthy of its expenditure.  Now... die!', 14, 0, 100, 0, 0, 20206, 47292, 0, 'Sinestra - SAY_PHASE_THREE'),
(45213, 10, 0, 'Deathwing!  I have fallen....  The brood... is lost.', 14, 0, 100, 0, 0, 20200, 49729, 0, 'Sinestra - SAY_DEATH'),
(46277, 0, 0, 'Heroes, you are not alone in this dark place!', 14, 0, 100, 0, 0, 21588, 47058, 0, 'Calen - SAY_CALEN_APPEAR'),
(46277, 1, 0, 'Sintharia, your master owes me a great debt -- one that I intend to extract from his consort''s hide!', 14, 0, 100, 0, 0, 21590, 47059, 0, 'Calen - SAY_CALEN_DUEL'),
(46277, 2, 0, 'Flame of Life!  Burn within me and renew my vigor!', 14, 0, 100, 0, 0, 21592, 49728, 0, 'Calen - SAY_CALEN_FIERY_RESOLVE'),
(46277, 3, 0, 'Heroes!  My power wanes....', 14, 0, 100, 0, 0, 21589, 47290, 0, 'Calen - SAY_CALEN_LOW_POWER'),
(46277, 4, 0, 'You are weakening, Sintharia!  Accept the inevitable!', 14, 0, 100, 0, 0, 21593, 49740, 0, 'Calen - SAY_CALEN_WINNING'),
(46277, 5, 0, 'The fires dim, champions....  Take this, the last of my power.  Succeed where I have failed.  Avenge me.  Avenge the world....', 14, 0, 100, 0, 0, 21591, 47293, 0, 'Calen - SAY_CALEN_SACRIFICE'),
(46277, 6, 0, 'All is lost....  Forgive me, my Queen....', 14, 0, 100, 0, 0, 21598, 49727, 0, 'Calen - SAY_CALEN_DEFEATED');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_sinestra_wrack', 'spell_sinestra_wrack_jump', 'spell_sinestra_twilight_slicer', 'spell_sinestra_twilight_essence', 'spell_sinestra_mana_barrier', 'spell_sinestra_fiery_resolve', 'spell_sinestra_indomitable');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(89421, 'spell_sinestra_wrack'),
(92955, 'spell_sinestra_wrack'),
(89435, 'spell_sinestra_wrack'),
(92956, 'spell_sinestra_wrack'),
(89435, 'spell_sinestra_wrack_jump'),
(92956, 'spell_sinestra_wrack_jump'),
(92852, 'spell_sinestra_twilight_slicer'),
(92954, 'spell_sinestra_twilight_slicer'),
(88146, 'spell_sinestra_twilight_essence'),
(92950, 'spell_sinestra_twilight_essence'),
(87299, 'spell_sinestra_mana_barrier'),
(87323, 'spell_sinestra_fiery_resolve'),
(92941, 'spell_sinestra_fiery_resolve'),
(90044, 'spell_sinestra_indomitable');
