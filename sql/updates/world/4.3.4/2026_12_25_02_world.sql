-- Creature skills of the classic dungeons

-- Shadowfang Keep: the curse Haunting Spirits (7057, heroic 91293) of the Haunted Servitor did nothing, its script was missing
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_sfk_haunting_spirits';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(7057, 'spell_sfk_haunting_spirits'),
(91293, 'spell_sfk_haunting_spirits');

-- Shadowfang Keep: Mystery Toxin of Lord Walden (heroic) was immune to players, so its spells Toxic Coagulant (93617) and
-- Toxic Catalyst (93689) never found a target. It stays unselectable instead.
UPDATE `creature_template` SET `unit_flags` = 33554432 WHERE `entry` = 50522;

-- Shadowfang Keep: "Teleport to Chapel" (95303) of the Haunted Stable Hand had no destination (estimate: floor of the chapel, taken from a creature spawn)
DELETE FROM `spell_target_position` WHERE `ID` = 95303 AND `EffectIndex` = 0;
INSERT INTO `spell_target_position` (`ID`, `EffectIndex`, `MapID`, `PositionX`, `PositionY`, `PositionZ`, `Orientation`, `VerifiedBuild`) VALUES
(95303, 0, 33, -245.167, 2250.75, 100.977, 0.37, 0);

-- Shadowfang Keep: the spirit of Rethilgore (Baron Silverlaine) had its own entry as aura (50834 = Static Charge, damages everybody around it) instead of the ghost visual of the other three spirits
UPDATE `creature_template_addon` SET `auras` = '93853' WHERE `entry` = 50834;

-- Blackrock Spire: script for Mother's Milk (16468) of Mother Smolderweb, the poison never immobilized anybody (interval and chance are estimates)
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_mother_smolderweb_mothers_milk';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(16468, 'spell_mother_smolderweb_mothers_milk');

-- Razorfen Downs: Glutton never had his Disease Cloud (template spell 16345, permanent aura)
UPDATE `creature_template_addon` SET `auras` = '16345' WHERE `entry` = 8567;

-- Deadmines: the row for Net (31290) of the Riverpaw Poacher had no target, so it was never cast
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `entryorguid` = 46250 AND `source_type` = 0 AND `id` = 1 AND `link` = 0;

-- Gnomeregan: Radiation Cloud (10341) is a persistent area aura and cannot be applied with ADD_AURA
UPDATE `smart_scripts` SET `action_type` = 11, `action_param2` = 2 WHERE `entryorguid` IN (6218, 6219, 6220, 7079) AND `source_type` = 0 AND `id` = 0 AND `link` = 0;

-- Rows with repeat timers which were imported as NOT_REPEATABLE, the spell was cast once at most
UPDATE `smart_scripts` SET `event_flags` = 2 WHERE `source_type` = 0 AND `link` = 0 AND `event_flags` = 3 AND ((`entryorguid` = 3640 AND `id` = 1) OR (`entryorguid` = 11319 AND `id` = 1)
 OR (`entryorguid` IN (3873, 7269, 9042, 10381, 10382, 10405, 11458) AND `id` = 0));

-- First cast of these rows was due at 0 ms, the creature has no victim yet at that time and the event was lost (estimate: start after 1 to 2 seconds)
UPDATE `smart_scripts` SET `event_param1` = 1000, `event_param2` = 2000 WHERE `entryorguid` IN (9042, 10381, 10382, 10405) AND `source_type` = 0 AND `id` = 0 AND `link` = 0;
-- Scholomance: Withered Touch (4974) of the Risen Guardian had the same problem and no usable timers (0 to 40 ms, no repeat), estimate: renewed when the 30 seconds are over
UPDATE `smart_scripts` SET `event_flags` = 2, `event_param1` = 3000, `event_param2` = 6000, `event_param3` = 30000, `event_param4` = 35000 WHERE `entryorguid` = 11598 AND `source_type` = 0 AND `id` = 4 AND `link` = 0;

-- Enlarge (8365) cannot target the caster: Twilight Loreseeker and Spirestone Lord Magus enlarge an ally without the buff (estimate)
UPDATE `smart_scripts` SET `event_type` = 16, `event_param1` = 8365, `event_param2` = 30, `event_param3` = 10000, `event_param4` = 14000, `target_type` = 7,
 `comment` = 'Twilight Loreseeker - On Friendly Unit Missing Buff \'Enlarge\' - Cast \'Enlarge\'' WHERE `entryorguid` = 4812 AND `source_type` = 0 AND `id` = 1 AND `link` = 0;
UPDATE `smart_scripts` SET `event_type` = 16, `event_param1` = 8365, `event_param2` = 30, `event_param3` = 25000, `event_param4` = 30000, `target_type` = 7,
 `comment` = 'Spirestone Lord Magus - On Friendly Unit Missing Buff \'Enlarge\' - Cast \'Enlarge\'' WHERE `entryorguid` = 9217 AND `source_type` = 0 AND `id` = 2 AND `link` = 0;

-- Gnomeregan: Supercharge (10732) of the Leprous Machinesmith could only hit two player pets (estimate: the machines of the instance, like Tune Up 10348)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 7 AND `SourceEntry` = 10732 AND `ElseGroup` BETWEEN 2 AND 7;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 7, 10732, 0, 2, 31, 0, 3, 6225, 0, 0, 0, 0, '', 'Supercharge - target Mechano-Tank'),
(13, 7, 10732, 0, 3, 31, 0, 3, 6226, 0, 0, 0, 0, '', 'Supercharge - target Mechano-Flamewalker'),
(13, 7, 10732, 0, 4, 31, 0, 3, 6227, 0, 0, 0, 0, '', 'Supercharge - target Mechano-Frostwalker'),
(13, 7, 10732, 0, 5, 31, 0, 3, 6230, 0, 0, 0, 0, '', 'Supercharge - target Peacekeeper Security Suit'),
(13, 7, 10732, 0, 6, 31, 0, 3, 6233, 0, 0, 0, 0, '', 'Supercharge - target Mechanized Sentry'),
(13, 7, 10732, 0, 7, 31, 0, 3, 6234, 0, 0, 0, 0, '', 'Supercharge - target Mechanized Guardian');

-- FRIENDLY_HEALTH_PCT rows cast on every creature in melee range instead of the wounded ally, the casts interrupted each other
UPDATE `smart_scripts` SET `target_type` = 7 WHERE `source_type` = 0 AND `event_type` = 74 AND `target_type` = 9 AND `target_param1` = 0 AND `target_param2` = 0 AND `target_param3` = 0
 AND ((`entryorguid` IN (3840, -251442, -251439, -251437, -251436, -251430, -251426, -251425) AND `id` = 5)
 OR (`entryorguid` IN (3854, 4292, 7247, 10471, 11032, 11319) AND `id` = 1) OR (`entryorguid` IN (7354, 9045) AND `id` = 3));

-- Stratholme: Commander Malor cast Weakened Soul (6788) on allies, his heal is Lay on Hands (template spell 17233)
UPDATE `smart_scripts` SET `action_param1` = 17233, `comment` = 'Commander Malor - Friendly At 40% Health - Cast \'Lay on Hands\' (Normal Dungeon)' WHERE `entryorguid` = 11032 AND `source_type` = 0 AND `id` = 1 AND `link` = 0;

-- Blackrock Depths: Theldren attacks as soon as he is summoned, so the out of combat event never happened
UPDATE `smart_scripts` SET `event_type` = 0 WHERE `entryorguid` = 16059 AND `source_type` = 0 AND `id` = 0 AND `link` = 0;

-- Dire Maul: Guard Mol'dar gave his Moxie buff (22818) to his killer when he died, the players get it from his gossip as the tribute
DELETE FROM `smart_scripts` WHERE `entryorguid` = 14326 AND `source_type` = 0 AND `id` = 6 AND `link` = 0;

-- Dire Maul: Wildspawn Felsworn cast Fear on himself out of combat, his buff is Chaotic Focus (template spell 22418) (estimate for the timers)
UPDATE `smart_scripts` SET `event_type` = 0, `event_param1` = 1000, `event_param2` = 3000, `event_param3` = 120000, `event_param4` = 120000, `action_param1` = 22418, `action_param2` = 0,
 `comment` = 'Wildspawn Felsworn - In Combat - Cast \'Chaotic Focus\' (Normal Dungeon)' WHERE `entryorguid` = 11455 AND `source_type` = 0 AND `id` = 0 AND `link` = 0;
-- the phase of this row was never set
UPDATE `smart_scripts` SET `event_phase_mask` = 0 WHERE `entryorguid` = 11455 AND `source_type` = 0 AND `id` = 3 AND `link` = 0;

-- Casters which leave the "out of mana" phase: without a phase mask the phase was decreased every 100 ms and the main nuke was cast once per fight only
UPDATE `smart_scripts` SET `event_phase_mask` = 2 WHERE `source_type` = 0 AND `link` = 0 AND `event_type` = 3 AND `action_type` = 23 AND `action_param1` = 0 AND `action_param2` = 1
 AND ((`entryorguid` = 5711 AND `id` = 10) OR (`entryorguid` = 5715 AND `id` = 12) OR (`entryorguid` IN (14327, 14349) AND `id` = 9));

-- Dire Maul: Enlarge (22710) cannot target its caster, Lethtendris casts it on her imp Pimgib (estimate for the timers)
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `link` = 0 AND ((`entryorguid` = 14349 AND `id` = 12) OR (`entryorguid` = 14327 AND `id` = 14));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(14327, 0, 14, 0, 0, 0, 100, 2, 5000, 10000, 30000, 35000, 0, 11, 22710, 0, 0, 0, 0, 0, 19, 14349, 30, 0, 0, 0, 0, 0, 'Lethtendris - In Combat - Cast \'Enlarge\' on Pimgib (Normal Dungeon)');

-- Dire Maul: Arcane Aberration has no victim any more when it dies, 22936 is an area spell around the caster
UPDATE `smart_scripts` SET `target_type` = 1 WHERE `entryorguid` = 11480 AND `source_type` = 0 AND `id` = 1 AND `link` = 0;

-- Scholomance: Corpse Explosion (17616) picked living creatures
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 17616;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 17616, 0, 0, 36, 0, 0, 0, 0, 1, 0, 0, '', 'Corpse Explosion - target is dead');

-- creature_addon rows (paths) hide the auras of creature_template_addon: Glutton lost his Disease Cloud and the patrolling Plague Ghouls their stealth detection
UPDATE `creature_addon` SET `auras` = '16345' WHERE `guid` = 87242;
UPDATE `creature_addon` SET `auras` = '18950' WHERE `guid` IN (53594, 53601, 53650, 53674, 53675);
UPDATE `creature_addon` SET `auras` = '37816' WHERE `guid` = 371144;

-- Deadmines: most of the trash had no abilities. The spells are the ones listed in the heroic templates (creature_template.spell1-8 of difficulty_entry_1)
-- of the same creatures, their difficulty versions are chosen by the core. Timers of the Defias Enforcer, Shadowguard and Blood Wizard are those of the
-- creatures with the same name which Vanessa VanCleef summons (49850, 49852, 49854), all other timers are estimates.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (48229, 48230, 48262, 48278, 48279, 48338, 48351, 48417, 48418, 48419, 48420, 48440, 48441, 48442, 48445, 48447, 48450, 48451, 48502, 48505, 48521, 48522);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (48229, 48230, 48262, 48278, 48279, 48338, 48351, 48417, 48418, 48419, 48420, 48440, 48441, 48442, 48445, 48447, 48450, 48451, 48502, 48505, 48521, 48522);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = -375931 AND `id` = 5) OR (`entryorguid` = -376082 AND `id` = 3) OR (`entryorguid` = -376042 AND `id` = 3) OR (`entryorguid` = -376036 AND `id` = 3) OR (`entryorguid` = -376007 AND `id` = 3) OR (`entryorguid` = -376005 AND `id` = 3) OR (`entryorguid` = -375951 AND `id` = 3) OR (`entryorguid` = -375948 AND `id` = 3));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48229, 0, 0, 0, 0, 0, 100, 0, 4000, 7000, 10000, 14000, 0, 11, 89663, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Kobold Digger - In Combat - Cast \'Candle Blast\''),
(48230, 0, 0, 0, 0, 0, 100, 0, 5000, 8000, 12000, 16000, 0, 11, 91045, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ogre Henchman - In Combat - Cast \'Uppercut\''),
(48262, 0, 0, 0, 0, 0, 100, 0, 4000, 6000, 8000, 12000, 0, 11, 91050, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ogre Bodyguard - In Combat - Cast \'Bash\''),
(48262, 0, 1, 0, 0, 0, 100, 0, 12000, 15000, 20000, 25000, 0, 11, 91053, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ogre Bodyguard - In Combat - Cast \'Frenzy\''),
(48278, 0, 0, 0, 0, 0, 100, 0, 1000, 3000, 6000, 9000, 0, 11, 91038, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Mining Monkey - In Combat - Cast \'Throw\''),
(48279, 0, 0, 0, 0, 0, 100, 0, 1000, 3000, 30000, 35000, 0, 11, 91034, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Goblin Overseer - In Combat - Cast \'Threatening Shout\''),
(48279, 0, 1, 0, 0, 0, 100, 0, 6000, 9000, 15000, 20000, 0, 11, 91036, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Goblin Overseer - In Combat - Cast \'Motivate\''),
(48338, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 10000, 15000, 0, 11, 91032, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Mine Bunny - In Combat - Cast \'Drunken Haze\''),
(48351, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 10000, 15000, 0, 11, 91032, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Mine Bunny - In Combat - Cast \'Drunken Haze\''),
(48417, 0, 0, 0, 0, 0, 100, 0, 0, 0, 3000, 3000, 0, 11, 90938, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Defias Blood Wizard - In Combat - Cast \'Bloodbolt\''),
(48417, 0, 1, 0, 0, 0, 100, 0, 7000, 7000, 60000, 60000, 0, 11, 90932, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Blood Wizard - In Combat - Cast \'Ragezone\''),
(48417, 0, 2, 0, 16, 0, 100, 0, 90946, 30, 15000, 20000, 0, 11, 90946, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Defias Blood Wizard - On Friendly Unit Missing Buff \'Bloodwash\' - Cast \'Bloodwash\''),
(48418, 0, 0, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 11, 92001, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Defias Envoker - On Aggro - Cast \'Envoker\'s Shield\''),
(48418, 0, 1, 0, 16, 0, 100, 0, 90047, 40, 20000, 25000, 0, 11, 90047, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Defias Envoker - On Friendly Unit Missing Buff \'Renegade Strength\' - Cast \'Renegade Strength\''),
(48418, 0, 2, 0, 0, 0, 100, 0, 2000, 4000, 12000, 15000, 0, 11, 91004, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Defias Envoker - In Combat - Cast \'Holy Fire\''),
(48419, 0, 0, 0, 0, 0, 100, 0, 5000, 9000, 15000, 20000, 0, 11, 90994, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Miner - In Combat - Cast \'Burrow\''),
(48420, 0, 0, 0, 0, 0, 100, 0, 5000, 9000, 15000, 20000, 0, 11, 90994, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Digger - In Combat - Cast \'Burrow\''),
(48440, 0, 0, 0, 0, 0, 100, 0, 1000, 3000, 6000, 9000, 0, 11, 91038, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Mining Monkey - In Combat - Cast \'Throw\''),
(48441, 0, 0, 0, 0, 0, 100, 0, 1000, 3000, 6000, 9000, 0, 11, 91038, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Mining Monkey - In Combat - Cast \'Throw\''),
(48442, 0, 0, 0, 0, 0, 100, 0, 1000, 3000, 6000, 9000, 0, 11, 91038, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Mining Monkey - In Combat - Cast \'Throw\''),
(48445, 0, 0, 0, 0, 0, 100, 0, 3000, 6000, 15000, 20000, 0, 11, 90098, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Oaf Lackey - In Combat - Cast \'Axe to the Head\''),
(48445, 0, 1, 0, 2, 0, 100, 1, 0, 30, 0, 0, 0, 11, 8599, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Oaf Lackey - Between 0-30% Health - Cast \'Enrage\''),
(48447, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 6000, 9000, 0, 11, 90913, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Monstrous Parrot - In Combat - Cast \'Eye Gouge\''),
(48447, 0, 1, 0, 0, 0, 100, 0, 6000, 9000, 12000, 15000, 0, 11, 90920, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Monstrous Parrot - In Combat - Cast \'Eye Peck\''),
(48450, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 6000, 9000, 0, 11, 90913, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Sunwing Squawker - In Combat - Cast \'Eye Gouge\''),
(48450, 0, 1, 0, 0, 0, 100, 0, 6000, 9000, 12000, 15000, 0, 11, 90920, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Sunwing Squawker - In Combat - Cast \'Eye Peck\''),
(48451, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 6000, 9000, 0, 11, 90913, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ol\' Beaky - In Combat - Cast \'Eye Gouge\''),
(48451, 0, 1, 0, 0, 0, 100, 0, 6000, 9000, 12000, 15000, 0, 11, 90920, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ol\' Beaky - In Combat - Cast \'Eye Peck\''),
(48502, 0, 0, 0, 0, 0, 100, 1, 1000, 1000, 0, 0, 0, 11, 90928, 0, 0, 0, 0, 0, 21, 50, 0, 0, 0, 0, 0, 0, 'Defias Enforcer - In Combat - Cast \'Charge\''),
(48502, 0, 1, 0, 0, 0, 100, 0, 6500, 7000, 30000, 30000, 0, 11, 90925, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Defias Enforcer - In Combat - Cast \'Bloodbath\''),
(48502, 0, 2, 0, 2, 0, 100, 0, 0, 20, 29000, 30000, 0, 11, 90929, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Defias Enforcer - Between 0-20% Health - Cast \'Recklessness\''),
(48505, 0, 0, 0, 0, 0, 100, 1, 1000, 1000, 0, 0, 0, 11, 90954, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Defias Shadowguard - In Combat - Cast \'Camouflage\''),
(48505, 0, 1, 0, 0, 0, 100, 0, 5500, 6000, 10000, 11000, 0, 11, 90951, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Defias Shadowguard - In Combat - Cast \'Sinister Strike\''),
(48505, 0, 2, 0, 0, 0, 100, 0, 10000, 10000, 20000, 20000, 0, 11, 90956, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Defias Shadowguard - In Combat - Cast \'Shadowstep\''),
(48505, 0, 3, 0, 0, 0, 100, 0, 13000, 13000, 16000, 16000, 0, 11, 90960, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Defias Shadowguard - In Combat - Cast \'Whirling Blades\''),
(48505, 0, 4, 0, 2, 0, 100, 0, 0, 20, 29000, 30000, 0, 11, 90958, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Defias Shadowguard - Between 0-20% Health - Cast \'Evasion\''),
(48521, 0, 0, 0, 0, 0, 100, 0, 0, 0, 5000, 7000, 0, 11, 90398, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Defias Squallshaper - In Combat - Cast \'Seaswell\''),
(48521, 0, 1, 0, 74, 0, 100, 2, 0, 60, 40, 12000, 17000, 11, 90399, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Defias Squallshaper - On Friendly Between 0-60% Health - Cast \'Surging Tide\' (Normal Dungeon)'),
(48521, 0, 2, 0, 74, 0, 100, 4, 0, 60, 40, 12000, 17000, 11, 90914, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Defias Squallshaper - On Friendly Between 0-60% Health - Cast \'Surging Tide\' (Heroic Dungeon)'),
(48522, 0, 0, 0, 0, 0, 100, 0, 2000, 4000, 12000, 16000, 0, 11, 90905, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Pirate - In Combat - Cast \'Leaping Cleave\''),
(-375931, 0, 5, 0, 0, 0, 100, 0, 5000, 8000, 12000, 16000, 0, 11, 91045, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ogre Henchman - In Combat - Cast \'Uppercut\''),
(-376082, 0, 3, 0, 0, 0, 100, 0, 2000, 4000, 12000, 16000, 0, 11, 90905, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Pirate - In Combat - Cast \'Leaping Cleave\''),
(-376042, 0, 3, 0, 0, 0, 100, 0, 2000, 4000, 12000, 16000, 0, 11, 90905, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Pirate - In Combat - Cast \'Leaping Cleave\''),
(-376036, 0, 3, 0, 0, 0, 100, 0, 2000, 4000, 12000, 16000, 0, 11, 90905, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Pirate - In Combat - Cast \'Leaping Cleave\''),
(-376007, 0, 3, 0, 0, 0, 100, 0, 2000, 4000, 12000, 16000, 0, 11, 90905, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Pirate - In Combat - Cast \'Leaping Cleave\''),
(-376005, 0, 3, 0, 0, 0, 100, 0, 2000, 4000, 12000, 16000, 0, 11, 90905, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Pirate - In Combat - Cast \'Leaping Cleave\''),
(-375951, 0, 3, 0, 0, 0, 100, 0, 2000, 4000, 12000, 16000, 0, 11, 90905, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Pirate - In Combat - Cast \'Leaping Cleave\''),
(-375948, 0, 3, 0, 0, 0, 100, 0, 2000, 4000, 12000, 16000, 0, 11, 90905, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Defias Pirate - In Combat - Cast \'Leaping Cleave\'');

-- END Deadmines trash

-- Dire Maul, Phase Lasher: the random phase action got phase masks (2, 4, 8, 16) instead of the phase range 2 to 5, so Thorn Volley (phase 5) could never be cast
UPDATE `smart_scripts` SET `action_param1`=2, `action_param2`=5, `action_param3`=0, `action_param4`=0 WHERE `entryorguid`=13196 AND `source_type`=0 AND `id`=3 AND `action_type`=31;

-- Razorfen Kraul, Agam'ar: Rushing Charge on aggro; the victim is not set yet when the creature is pulled by damage or by an ally, use the unit that started the fight
UPDATE `smart_scripts` SET `target_type`=7 WHERE `entryorguid`=4511 AND `source_type`=0 AND `id`=0 AND `event_type`=4 AND `action_type`=11 AND `action_param1`=6268;

-- Blackrock Depths, Princess Moira Bronzebeard: was friendly from the start and never supported the Emperor; the script of the Emperor makes her friendly when he dies
-- faction is an estimate (Dark Iron dwarves like the Emperor and the High Priestess of Thaurissan)
UPDATE `creature_template` SET `faction`=54 WHERE `entry`=8929;

-- Stratholme, Lord Aurius Rivendare: Unholy Aura is expected in the addon table (see the script) but was missing
UPDATE `creature_template_addon` SET `auras`='17467' WHERE `entry`=45412;

-- Death Pact of Raise Dead (17473) takes health from the Mindless Skeletons only, without a condition it selected every unit around
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=17471;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,17471,0,0,31,0,3,11197,0,0,0,0,'','Death Pact - target Mindless Skeleton');
-- the spawn has its own addon row, which replaces the one of the template
UPDATE `creature_addon` SET `auras`='17467' WHERE `guid`=54241;

-- Scholomance, Risen Guardian: the death events looked for a gate with the guid 177372 and so on instead of the entry, and the gates of phase 3 (Malicia) and 4 (Illucia) were swapped
UPDATE `smart_scripts` SET `target_type`=15 WHERE `entryorguid`=11598 AND `source_type`=0 AND `id` BETWEEN 11 AND 16;
UPDATE `smart_scripts` SET `target_param1`=177375 WHERE `entryorguid`=11598 AND `source_type`=0 AND `id`=13;
UPDATE `smart_scripts` SET `target_param1`=177371 WHERE `entryorguid`=11598 AND `source_type`=0 AND `id`=14;

-- Scholomance, room gates: the reset action does nothing on a gate that was closed with SetGoState, set the state instead (0 = open)
UPDATE `smart_scripts` SET `event_phase_mask`=4, `action_type`=118, `action_param1`=0 WHERE `entryorguid` IN (177371,177372,177373,177375,177376,177377) AND `source_type`=1 AND `id`=1;
-- they counted the deaths of the three guardians one too short (phase mask 2 = second death), and the script tells them to forget an earlier attempt (data 0 2)
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (177371,177372,177373,177375,177376,177377) AND `source_type`=1 AND `id`=3;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(177371, 1, 3, 0, 38, 0, 100, 2, 0, 2, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Scholomance Gate - On Data Set 0 2 - Set Event Phase 0'),
(177372, 1, 3, 0, 38, 0, 100, 2, 0, 2, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Scholomance Gate - On Data Set 0 2 - Set Event Phase 0'),
(177373, 1, 3, 0, 38, 0, 100, 2, 0, 2, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Scholomance Gate - On Data Set 0 2 - Set Event Phase 0'),
(177375, 1, 3, 0, 38, 0, 100, 2, 0, 2, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Scholomance Gate - On Data Set 0 2 - Set Event Phase 0'),
(177376, 1, 3, 0, 38, 0, 100, 2, 0, 2, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Scholomance Gate - On Data Set 0 2 - Set Event Phase 0'),
(177377, 1, 3, 0, 38, 0, 100, 2, 0, 2, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Scholomance Gate - On Data Set 0 2 - Set Event Phase 0');
