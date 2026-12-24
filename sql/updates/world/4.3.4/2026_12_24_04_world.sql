-- End Time: Echo of Baine, Echo of Sylvanas, Echo of Tyrande, time transit devices and encounter credits
SET @SYLVANAS_GUID := 396900;

-- Creature scripts
UPDATE `creature_template` SET `ScriptName` = 'boss_echo_of_baine' WHERE `entry` = 54431;
UPDATE `creature_template` SET `ScriptName` = 'boss_echo_of_sylvanas' WHERE `entry` = 54123;
UPDATE `creature_template` SET `ScriptName` = 'boss_echo_of_tyrande' WHERE `entry` = 54544;
UPDATE `creature_template` SET `ScriptName` = 'npc_echo_of_sylvanas_risen_ghoul' WHERE `entry` = 54191;
UPDATE `creature_template` SET `ScriptName` = 'npc_echo_of_tyrande_moonlance' WHERE `entry` IN (54574, 54580, 54581, 54582);
UPDATE `creature_template` SET `ScriptName` = 'npc_echo_of_tyrande_eye_of_elune' WHERE `entry` IN (54594, 54597, 54939, 54940, 54941, 54942);
UPDATE `creature_template` SET `ScriptName` = 'npc_end_time_nozdormu_guide' WHERE `entry` IN (54476, 54867);
-- The image of Nozdormu is no invisible trigger
UPDATE `creature_template` SET `flags_extra` = 2 WHERE `entry` = 54867;
-- Baine's Totem can be clicked and always shows its totem model
UPDATE `creature_template` SET `npcflag` = `npcflag` | 16777216, `modelid1` = 38796, `modelid2` = 0, `ScriptName` = 'npc_echo_of_baine_totem' WHERE `entry` = 54434;

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 54434;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(54434, 107837, 3, 0);

-- Sylvanas only shows this aura while Calling of the Highborne is active
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 54123;

-- Echo of Sylvanas has not been spawned at all
DELETE FROM `creature` WHERE `id` = 54123 AND `map` = 938;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(@SYLVANAS_GUID, 54123, 938, 5789, 5790, 2, 0, 1, 169, 0, -1, 0, 0, 3840.03, 914.043, 56.0167, 2.2689, 7200, 0, 0, 1, 0, 0);

-- Time Transit Devices
UPDATE `gameobject_template` SET `ScriptName` = 'go_end_time_time_transit_device' WHERE `entry` IN (209437, 209438, 209439, 209440, 209441, 209442, 209443);

-- Each echo has to grant its own encounter credit
UPDATE `instance_encounters` SET `creditEntry` = 94981 WHERE `entry` = 1268;

-- Spell scripts
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_echo_of_baine_molten_axe', 'spell_echo_of_baine_molten_fists', 'spell_echo_of_baine_throw_totem_back', 'spell_echo_of_sylvanas_death_grip', 'spell_echo_of_sylvanas_wracking_pain_link', 'spell_echo_of_tyrande_tears_of_elune', 'spell_echo_of_tyrande_moon_guard');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(101834, 'spell_echo_of_baine_molten_axe'),
(101865, 'spell_echo_of_baine_molten_fists'),
(101603, 'spell_echo_of_baine_throw_totem_back'),
(101397, 'spell_echo_of_sylvanas_death_grip'),
(100865, 'spell_echo_of_sylvanas_wracking_pain_link'),
(102242, 'spell_echo_of_tyrande_tears_of_elune'),
(102149, 'spell_echo_of_tyrande_moon_guard'),
(102183, 'spell_echo_of_tyrande_moon_guard'),
(102244, 'spell_echo_of_tyrande_moon_guard');

-- Implicit targets
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (101401, 101842, 102149, 102173, 102183, 102242, 102542);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 101401, 0, 0, 31, 0, 3, 54403, 0, 0, 0, 0, '', 'Blighted Arrows - Target Blighted Arrows'),
(13, 3, 101842, 0, 0, 31, 0, 3, 54512, 0, 0, 0, 0, '', 'Moonlight - Target Time-Twisted Sentinel'),
(13, 3, 101842, 0, 1, 31, 0, 3, 54688, 0, 0, 0, 0, '', 'Moonlight - Target Time-Twisted Nightsaber'),
(13, 3, 101842, 0, 2, 31, 0, 3, 54699, 0, 0, 0, 0, '', 'Moonlight - Target Time-Twisted Nightsaber'),
(13, 3, 101842, 0, 3, 31, 0, 3, 54700, 0, 0, 0, 0, '', 'Moonlight - Target Time-Twisted Nightsaber'),
(13, 3, 101842, 0, 4, 31, 0, 3, 54701, 0, 0, 0, 0, '', 'Moonlight - Target Time-Twisted Huntress'),
(13, 3, 102149, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Moonlance - Target Players'),
(13, 1, 102173, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Stardust - Target Players'),
(13, 3, 102183, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Piercing Gaze of Elune - Target Players'),
(13, 1, 102242, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Tears of Elune - Target Players'),
(13, 3, 102542, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Tyrande Achievement Spell - Target Players');

-- Creature texts
DELETE FROM `creature_text` WHERE `CreatureID` IN (54431, 54123, 54544, 54476, 54867);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54431, 0, 0, 'You! Are you the ones responsible for what has happened here...?', 14, 0, 100, 0, 0, 25911, 0, 55812, 0, 'Echo of Baine - Intro'),
(54431, 1, 0, 'What dark horrors have you wrought in this place? By my ancestors\' honor, I shall take you to task!', 14, 0, 100, 0, 0, 25909, 0, 55813, 0, 'Echo of Baine - Aggro'),
(54431, 2, 0, 'There will be no escape!', 14, 0, 100, 0, 0, 25915, 0, 55818, 0, 'Echo of Baine - Pulverize 1'),
(54431, 2, 1, 'My wrath knows no bounds!', 14, 0, 100, 0, 0, 25916, 0, 55819, 0, 'Echo of Baine - Pulverize 2'),
(54431, 3, 0, 'This is the price you pay!', 14, 0, 100, 0, 0, 25912, 0, 55815, 0, 'Echo of Baine - Slay 1'),
(54431, 3, 1, 'A just punishment!', 14, 0, 100, 0, 0, 25913, 0, 55816, 0, 'Echo of Baine - Slay 2'),
(54431, 3, 2, 'Suffer for your arrogance!', 14, 0, 100, 0, 0, 25914, 0, 55817, 0, 'Echo of Baine - Slay 3'),
(54431, 4, 0, 'Where... is this place? What... have I done? Forgive me, my father...', 14, 0, 100, 0, 0, 25910, 0, 55814, 0, 'Echo of Baine - Death'),
(54123, 0, 0, 'Another band of Deathwing\'s converts? I\'ll be sure your death is especially painful.', 14, 0, 100, 0, 0, 25966, 0, 54769, 0, 'Echo of Sylvanas - Aggro'),
(54123, 1, 0, 'Watch, heathens, as death surrounds you!', 14, 0, 100, 0, 0, 25970, 0, 54773, 0, 'Echo of Sylvanas - Calling of the Highborne'),
(54123, 2, 0, 'Cry havoc!', 14, 0, 100, 0, 0, 25969, 0, 54770, 0, 'Echo of Sylvanas - Slay'),
(54123, 3, 0, 'And so ends your story.', 14, 0, 100, 0, 0, 25968, 0, 54772, 0, 'Echo of Sylvanas - Reset'),
(54123, 4, 0, 'This... isn\'t how it\'s supposed to... end.', 14, 0, 100, 0, 0, 25967, 0, 54774, 0, 'Echo of Sylvanas - Death'),
(54544, 0, 0, 'There is nothing left for you here, nothing but death and sorrow.', 14, 0, 100, 0, 0, 25977, 0, 53147, 0, 'Echo of Tyrande - First pool of moonlight'),
(54544, 1, 0, 'The darkness surrounds you, the light of Elune is your only salvation.', 14, 0, 100, 0, 0, 25978, 0, 53148, 0, 'Echo of Tyrande - Second pool of moonlight'),
(54544, 2, 0, 'The moonlight can bring rest to your weary souls in this forgotten place.', 14, 0, 100, 0, 0, 25979, 0, 53149, 0, 'Echo of Tyrande - Third pool of moonlight'),
(54544, 3, 0, 'Give yourselves to the night, Elune will guide you from this mortal prison.', 14, 0, 100, 0, 0, 25980, 0, 53150, 0, 'Echo of Tyrande - Fourth pool of moonlight'),
(54544, 4, 0, 'You have chosen a path of darkness.  Mother moon, guide my hand; allow me to bring rest to these misbegotten souls.', 14, 0, 100, 0, 0, 25981, 0, 53151, 0, 'Echo of Tyrande - Fifth pool of moonlight'),
(54544, 5, 0, 'Let the peaceful light of Elune soothe your souls in this dark time.', 14, 0, 100, 0, 0, 25972, 0, 53155, 0, 'Echo of Tyrande - Aggro'),
(54544, 6, 0, 'Moon goddess, your light dims!  I am lost without your guidance!', 14, 0, 100, 0, 0, 25973, 0, 53152, 0, 'Echo of Tyrande - Lunar Guidance 1'),
(54544, 7, 0, 'The darkness closes in...my vision is clouded...', 14, 0, 100, 0, 0, 25974, 0, 53153, 0, 'Echo of Tyrande - Lunar Guidance 2'),
(54544, 8, 0, 'Mother moon, I can no longer see your light! Your daughter is alone in the darkness!', 14, 0, 100, 0, 0, 25975, 0, 53154, 0, 'Echo of Tyrande - Tears of Elune'),
(54544, 9, 0, 'Eyes of night, pierce this darkness!', 14, 0, 100, 0, 0, 25983, 0, 53157, 0, 'Echo of Tyrande - Eyes of the Goddess'),
(54544, 10, 0, 'Spear of Elune, drive back the night!', 14, 0, 100, 0, 0, 25984, 0, 53158, 0, 'Echo of Tyrande - Moonlance'),
(54544, 11, 0, 'Elune guide you through the night.', 14, 0, 100, 0, 0, 25982, 0, 53156, 0, 'Echo of Tyrande - Slay'),
(54544, 12, 0, 'I can...see the light of the moon...so clearly now.  It is...beautiful...', 14, 0, 100, 0, 0, 25976, 0, 53159, 0, 'Echo of Tyrande - Death'),
(54476, 0, 0, 'You must give peace to these lands if you are to face Murozond.', 12, 0, 100, 0, 0, 25959, 0, 53214, 0, 'Nozdormu - Entryway of Time'),
(54476, 1, 0, 'This is where she stood, heroes, and this is where she fell. The time-lost echo of Sylvanas Windrunner will reverberate through the rotting limbs of the Dragonshrine for all eternity.', 12, 0, 100, 0, 0, 25958, 0, 53192, 0, 'Nozdormu - Ruby Dragonshrine'),
(54867, 0, 0, 'This is all that is left of the Blue Dragonshrine. A great battle shattered the timeways leading out of this forsaken place. You must reconstruct the fragments strewn across the ground and defeat the trapped spirit to proceed.', 12, 0, 100, 0, 0, 25957, 0, 53138, 0, 'Image of Nozdormu - Azure Dragonshrine'),
(54867, 1, 0, 'There is an unnatural darkness to this place, a perpetual midnight. Take caution, heroes, and do not stray from the light.', 12, 0, 100, 0, 0, 25955, 0, 53122, 0, 'Image of Nozdormu - Emerald Dragonshrine');
DELETE FROM `creature_text` WHERE `CreatureID` = 54432 AND `GroupID` IN (9);
DELETE FROM `creature_text` WHERE `CreatureID` = 54751 AND `GroupID` IN (5);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54432, 9, 0, 'Your time has come.', 14, 0, 100, 0, 0, 25936, 0, 55747, 0, 'Murozond - Slay 1'),
(54432, 9, 1, 'The sand has run out.', 14, 0, 100, 0, 0, 25937, 0, 55748, 0, 'Murozond - Slay 2'),
(54432, 9, 2, 'Time ends.', 14, 0, 100, 0, 0, 25938, 0, 55749, 0, 'Murozond - Slay 3'),
(54751, 5, 0, 'The undying flames are all that remain of this sacred place. I sense much anger here...a seething rage, barely held in check. Be on your guard.', 12, 0, 100, 0, 0, 25956, 0, 53958, 0, 'Nozdormu - Obsidian Dragonshrine');

-- Well of Eternity: Peroth'arn, Queen Azshara, Mannoroth and Varo'then, allies, transit devices and encounter credits
SET @WOE_SPAWN_GROUP := 463;

-- Creature scripts
UPDATE `creature_template` SET `ScriptName` = 'boss_perotharn' WHERE `entry` = 55085;
UPDATE `creature_template` SET `ScriptName` = 'npc_perotharn_eye_of_perotharn' WHERE `entry` IN (55868, 55879);
UPDATE `creature_template` SET `ScriptName` = 'boss_queen_azshara' WHERE `entry` = 54853;
UPDATE `creature_template` SET `ScriptName` = 'npc_queen_azshara_enchanted_magus' WHERE `entry` IN (54882, 54883, 54884);
UPDATE `creature_template` SET `ScriptName` = 'npc_queen_azshara_hand_of_the_queen' WHERE `entry` = 54728;
UPDATE `creature_template` SET `ScriptName` = 'npc_queen_azshara_arcane_circle' WHERE `entry` = 54639;
UPDATE `creature_template` SET `ScriptName` = 'boss_mannoroth' WHERE `entry` = 54969;
UPDATE `creature_template` SET `ScriptName` = 'boss_captain_varothen' WHERE `entry` = 55419;
UPDATE `creature_template` SET `ScriptName` = 'npc_mannoroth_dreadlord_debilitator' WHERE `entry` = 55762;
UPDATE `creature_template` SET `npcflag` = 16777216, `ScriptName` = 'npc_mannoroth_varothens_magical_blade' WHERE `entry` = 55837;
UPDATE `creature_template` SET `npcflag` = `npcflag` | 1, `ScriptName` = 'npc_well_of_eternity_illidan_courtyard' WHERE `entry` = 55500;
UPDATE `creature_template` SET `ScriptName` = 'npc_well_of_eternity_illidan' WHERE `entry` = 55532;
UPDATE `creature_template` SET `ScriptName` = 'npc_well_of_eternity_tyrande' WHERE `entry` = 55524;
UPDATE `creature_template` SET `ScriptName` = 'npc_well_of_eternity_malfurion' WHERE `entry` = 55570;
UPDATE `creature_template` SET `ScriptName` = 'npc_well_of_eternity_chromie' WHERE `entry` = 57913;

-- Varo'then's blade is thrown at Mannoroth
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 55837;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(55837, 104818, 1, 0);

-- Fel Flames burn as long as they exist
UPDATE `creature_template_addon` SET `auras` = '108214' WHERE `entry` = 57329;
UPDATE `creature_template_addon` SET `auras` = '103892' WHERE `entry` = 55502;

-- The sniffed positions of moving creatures, both of them are moved by script now
DELETE FROM `creature` WHERE `guid` = 358839 AND `id` = 55085;
DELETE FROM `creature` WHERE `guid` IN (358831, 358834, 358838) AND `id` = 55500;
DELETE FROM `creature_addon` WHERE `guid` IN (358839, 358831, 358834, 358838);

-- Gameobject scripts
UPDATE `gameobject_template` SET `ScriptName` = 'go_well_of_eternity_time_transit_device' WHERE `entry` IN (209997, 209998, 209999, 210000);
UPDATE `gameobject_template` SET `ScriptName` = 'go_well_of_eternity_portal_energy_focus' WHERE `entry` IN (209366, 209447, 209448);

-- The caches and Chromie appear after the encounters
DELETE FROM `spawn_group_template` WHERE `groupId` IN (@WOE_SPAWN_GROUP+0, @WOE_SPAWN_GROUP+1);
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(@WOE_SPAWN_GROUP+0, 'Well of Eternity - Royal Cache', 4),
(@WOE_SPAWN_GROUP+1, 'Well of Eternity - Minor Cache of the Aspects and Chromie', 4);

DELETE FROM `spawn_group` WHERE `groupId` IN (@WOE_SPAWN_GROUP+0, @WOE_SPAWN_GROUP+1);
DELETE FROM `spawn_group` WHERE (`spawnType` = 1 AND `spawnId` IN (224492, 224494)) OR (`spawnType` = 0 AND `spawnId` = 358986);
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(@WOE_SPAWN_GROUP+0, 1, 224492),
(@WOE_SPAWN_GROUP+1, 1, 224494),
(@WOE_SPAWN_GROUP+1, 0, 358986);

DELETE FROM `instance_spawn_groups` WHERE `instanceMapId` = 939;
INSERT INTO `instance_spawn_groups` (`instanceMapId`, `bossStateId`, `bossStates`, `spawnGroupId`, `flags`) VALUES
(939, 1, 8, @WOE_SPAWN_GROUP+0, 1),
(939, 2, 8, @WOE_SPAWN_GROUP+1, 1);

-- The equipment of Mannoroth is found in the Minor Cache of the Aspects, his corpse must not drop it a second time
DELETE FROM `creature_loot_template` WHERE `Entry` = 54969 AND (`Item` = 52078 OR `Reference` = 549690);
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 40354 AND (`GroupId` = 1 OR `Reference` = 549690);
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(40354, 549690, 549690, 100, 0, 0, 1, 0, 1, 1, 'Minor Cache of the Aspects - Equipment of Mannoroth');

-- Spell scripts
DELETE FROM `spell_script_names` WHERE `spell_id` IN (103004, 102994, 104906, 108124, 102478, 102465, 104817);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(103004, 'spell_well_of_eternity_shadowcloak'),
(102994, 'spell_well_of_eternity_shadowwalk'),
(104906, 'spell_perotharn_drain_essence_damage'),
(108124, 'spell_perotharn_fel_decay_heal_aura'),
(102478, 'spell_queen_azshara_ice_fling'),
(102465, 'spell_queen_azshara_coldflame'),
(104817, 'spell_mannoroth_varothens_magical_blade');

-- Gossip options of Illidan and Chromie
UPDATE `gossip_menu_option` SET `OptionType` = 1, `OptionNpcflag` = 1 WHERE `MenuID` IN (13163, 13362) AND `OptionID` = 0;

-- Implicit targets
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (94981, 103918, 103954, 104625, 104648, 104678, 104817, 104818, 104822, 104961, 105009, 105073, 105075, 105093, 105353, 105523, 105524, 105576, 108217, 109824);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 109824, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Fel Flames - Target Players'),
(13, 1, 108217, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Fel Flames - Target Players'),
(13, 2, 105353, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Hunting Channel - Target Players'),
(13, 1, 94981, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Azshara Event Credit - Target Players'),
(13, 1, 105576, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Mannoroth Achievement Credit - Target Players'),
(13, 1, 105093, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Felflame Whirl - Target Players'),
(13, 7, 105009, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Gift of Sargeras - Target Players'),
(13, 1, 103918, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Blessing of Elune - Target Players'),
(13, 1, 103918, 0, 1, 31, 0, 3, 55532, 0, 0, 0, 0, '', 'Blessing of Elune - Target Illidan Stormrage'),
(13, 3, 103954, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Waters of Eternity - Target Players'),
(13, 3, 103954, 0, 1, 31, 0, 3, 55524, 0, 0, 0, 0, '', 'Waters of Eternity - Target Tyrande Whisperwind'),
(13, 1, 104625, 0, 0, 31, 0, 3, 56087, 0, 0, 0, 0, '', 'Nether Portal - Target Portal to the Twisting Nether'),
(13, 1, 104648, 0, 0, 31, 0, 3, 56087, 0, 0, 0, 0, '', 'Nether Portal - Target Portal to the Twisting Nether'),
(13, 1, 104678, 0, 0, 31, 0, 3, 55524, 0, 0, 0, 0, '', 'Debilitating Flay - Target Tyrande Whisperwind'),
(13, 1, 104817, 0, 0, 31, 0, 3, 54969, 0, 0, 0, 0, '', 'Varo\'then\'s Magical Blade - Target Mannoroth'),
(13, 1, 104818, 0, 0, 31, 0, 3, 54969, 0, 0, 0, 0, '', 'Varo\'then\'s Magical Blade - Target Mannoroth'),
(13, 1, 105523, 0, 0, 31, 0, 3, 54969, 0, 0, 0, 0, '', 'Magnistrike - Target Mannoroth'),
(13, 2, 105524, 0, 0, 31, 0, 3, 54969, 0, 0, 0, 0, '', 'Magnistrike - Target Mannoroth'),
(13, 3, 104822, 0, 0, 31, 0, 3, 54969, 0, 0, 0, 0, '', 'Magnistrike - Target Mannoroth'),
(13, 1, 104961, 0, 0, 31, 0, 3, 55419, 0, 0, 0, 0, '', 'Fel Drain - Target Captain Varo\'then'),
(13, 1, 105073, 0, 0, 31, 0, 3, 55739, 0, 0, 0, 0, '', 'Wrath of Elune - Target Doomguard Devastator'),
(13, 1, 105073, 0, 1, 31, 0, 3, 57410, 0, 0, 0, 0, '', 'Wrath of Elune - Target Doomguard Devastator'),
(13, 1, 105073, 0, 2, 31, 0, 3, 55762, 0, 0, 0, 0, '', 'Wrath of Elune - Target Dreadlord Debilitator'),
(13, 1, 105073, 0, 3, 31, 0, 3, 56001, 0, 0, 0, 0, '', 'Wrath of Elune - Target Felhound'),
(13, 1, 105073, 0, 4, 31, 0, 3, 56002, 0, 0, 0, 0, '', 'Wrath of Elune - Target Felguard'),
(13, 1, 105073, 0, 5, 31, 0, 3, 56036, 0, 0, 0, 0, '', 'Wrath of Elune - Target Infernal'),
(13, 1, 105075, 0, 0, 31, 0, 3, 55739, 0, 0, 0, 0, '', 'Wrath of Elune - Target Doomguard Devastator'),
(13, 1, 105075, 0, 1, 31, 0, 3, 57410, 0, 0, 0, 0, '', 'Wrath of Elune - Target Doomguard Devastator'),
(13, 1, 105075, 0, 2, 31, 0, 3, 55762, 0, 0, 0, 0, '', 'Wrath of Elune - Target Dreadlord Debilitator'),
(13, 1, 105075, 0, 3, 31, 0, 3, 56001, 0, 0, 0, 0, '', 'Wrath of Elune - Target Felhound'),
(13, 1, 105075, 0, 4, 31, 0, 3, 56002, 0, 0, 0, 0, '', 'Wrath of Elune - Target Felguard'),
(13, 1, 105075, 0, 5, 31, 0, 3, 56036, 0, 0, 0, 0, '', 'Wrath of Elune - Target Infernal');

-- Texts
DELETE FROM `creature_text` WHERE `CreatureID` IN (55085, 54853, 54882, 54883, 54884, 54969, 55419, 55500, 55532, 55524, 55570);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55085, 0, 0, 'He is near, lurking in the shadows... I can sense it.', 14, 0, 100, 0, 0, 26118, 0, 54683, 0, 'Peroth\'arn - Intro 1'),
(55085, 1, 0, 'Be on alert.  The portals must not be sealed.', 14, 0, 100, 0, 0, 26119, 0, 54684, 0, 'Peroth\'arn - Intro 2'),
(55085, 2, 0, 'You, Felguard.  Hold this area.', 14, 0, 100, 0, 0, 26120, 0, 54685, 0, 'Peroth\'arn - Intro 3'),
(55085, 3, 0, 'The rest of you, secure the courtyard.', 14, 0, 100, 0, 0, 26121, 0, 54687, 0, 'Peroth\'arn - Intro 4'),
(55085, 4, 0, 'Who shut down the portals? Clever little worms.', 14, 0, 100, 0, 0, 26127, 0, 54833, 0, 'Peroth\'arn - Portals closed 1'),
(55085, 5, 0, 'None will reach the palace without besting Peroth\'arn, first of fel-touched!', 14, 0, 100, 0, 0, 26128, 0, 54834, 0, 'Peroth\'arn - Portals closed 2'),
(55085, 6, 0, 'No mortal may stand before me and live!', 14, 0, 100, 0, 0, 26112, 0, 54778, 0, 'Peroth\'arn - Aggro'),
(55085, 7, 0, 'Your essence... is MINE.', 14, 0, 100, 0, 0, 26132, 0, 54546, 0, 'Peroth\'arn - Drain Essence'),
(55085, 8, 0, 'Let\'s make a game of this, hmmm? Hide well, worms, and you may yet live a little longer...', 14, 0, 100, 0, 0, 26114, 0, 54776, 0, 'Peroth\'arn - Hunt start'),
(55085, 9, 0, 'Hide, worms! The hunt is on...', 14, 0, 100, 0, 0, 26115, 0, 54916, 0, 'Peroth\'arn - Hunt eyes'),
(55085, 10, 0, 'You hide well, worms.  But how long you can delay your doom?', 14, 0, 100, 0, 0, 26123, 0, 54766, 0, 'Peroth\'arn - Hunt taunt 1'),
(55085, 10, 1, 'The shadows will not save you.', 14, 0, 100, 0, 0, 26125, 0, 54818, 0, 'Peroth\'arn - Hunt taunt 2'),
(55085, 10, 2, 'Cower in hiding, heh.', 14, 0, 100, 0, 0, 26126, 0, 54819, 0, 'Peroth\'arn - Hunt taunt 3'),
(55085, 10, 3, 'I will find you!', 14, 0, 100, 0, 0, 26124, 0, 54817, 0, 'Peroth\'arn - Hunt taunt 4'),
(55085, 11, 0, 'I can see you.', 14, 0, 100, 0, 0, 26122, 0, 54790, 0, 'Peroth\'arn - Player found'),
(55085, 12, 0, 'ENOUGH! It is time to end this game!', 14, 0, 100, 0, 0, 26117, 0, 54812, 0, 'Peroth\'arn - Nobody found 1'),
(55085, 12, 1, 'You dare deny me?!', 14, 0, 100, 0, 0, 26116, 0, 54777, 0, 'Peroth\'arn - Nobody found 2'),
(55085, 13, 0, 'Nooooo... how can this be?', 14, 0, 100, 0, 0, 26113, 0, 56991, 0, 'Peroth\'arn - Death'),
(54853, 0, 0, 'Ah, welcome. You are here to join us in the coming celebration? No? A pity.', 12, 0, 100, 0, 0, 26013, 0, 55919, 0, 'Queen Azshara - Intro'),
(54853, 1, 0, 'To prepare for a world of perfection, the imperfect must be swept away.', 14, 0, 100, 0, 0, 26020, 0, 53304, 0, 'Queen Azshara - Aggro'),
(54853, 2, 0, 'I have no time for such diversions. Keepers of Eternity, will you stand for your queen?', 14, 0, 100, 0, 0, 26027, 0, 53300, 0, 'Queen Azshara - Call magi 1'),
(54853, 2, 1, 'Still these strangers would oppose your queen\'s will. Who will stop them?', 14, 0, 100, 0, 0, 26028, 0, 53301, 0, 'Queen Azshara - Call magi 2'),
(54853, 2, 2, 'I beseech of you, my beloved subjects: Put an end to these miscreants.', 14, 0, 100, 0, 0, 26029, 0, 53299, 0, 'Queen Azshara - Call magi 3'),
(54853, 3, 0, 'Dance for the Eternal Court.', 14, 0, 100, 0, 0, 26024, 0, 53306, 0, 'Queen Azshara - Servant of the Queen 1'),
(54853, 3, 1, 'If you intend to play the fool, you may as well look the part.', 14, 0, 100, 0, 0, 26025, 0, 56834, 0, 'Queen Azshara - Servant of the Queen 2'),
(54853, 4, 0, 'Serve Azshara, puppets, and rejoice.', 14, 0, 100, 0, 0, 26026, 0, 55920, 0, 'Queen Azshara - Total Obedience'),
(54853, 5, 0, 'Bold of you, to strike a queen. A lesser monarch might be enraged.', 14, 0, 100, 0, 0, 26014, 0, 53305, 0, 'Queen Azshara - Struck 1'),
(54853, 6, 0, 'Such insolence. My temper grows short.', 14, 0, 100, 0, 0, 26015, 0, 55922, 0, 'Queen Azshara - Struck 2'),
(54853, 7, 0, 'Do not ask for mercy, after such an act.', 14, 0, 100, 0, 0, 26016, 0, 56833, 0, 'Queen Azshara - Struck 3'),
(54853, 8, 0, 'I am unimpressed.', 14, 0, 100, 0, 0, 26021, 0, 53294, 0, 'Queen Azshara - Slay 1'),
(54853, 8, 1, 'Your conduct was inexcusable.', 14, 0, 100, 0, 0, 26022, 0, 53302, 0, 'Queen Azshara - Slay 2'),
(54853, 8, 2, 'Unfortunate, but deserved.', 14, 0, 100, 0, 0, 26023, 0, 53303, 0, 'Queen Azshara - Slay 3'),
(54853, 9, 0, 'Enough! As much as I adore playing hostess, I have more pressing matters to attend to.', 14, 0, 100, 0, 0, 26017, 0, 53280, 0, 'Queen Azshara - Outro 1'),
(54853, 10, 0, 'Riders, to me!', 14, 0, 100, 0, 0, 26018, 0, 53281, 0, 'Queen Azshara - Outro 2'),
(54853, 11, 0, 'My noble Varo\'then, do return and dispose of this murderous band.', 14, 0, 100, 0, 0, 26019, 0, 55910, 0, 'Queen Azshara - Outro 3'),
(54882, 0, 0, 'I pray that the Light of a Thousand Moons will grant me this honor.', 14, 0, 100, 0, 0, 26042, 0, 53285, 0, 'Enchanted Magus - Called by Azshara 1'),
(54882, 0, 1, 'The Flower of Life calls upon me. I WILL NOT fail you, my Queen.', 14, 0, 100, 0, 0, 26047, 0, 53287, 0, 'Enchanted Magus - Called by Azshara 2'),
(54882, 0, 2, 'Yes, Light of Lights! My life is yours!', 14, 0, 100, 0, 0, 26513, 0, 53286, 0, 'Enchanted Magus - Called by Azshara 3'),
(54883, 0, 0, 'I pray that the Light of a Thousand Moons will grant me this honor.', 14, 0, 100, 0, 0, 26042, 0, 53285, 0, 'Enchanted Magus - Called by Azshara 1'),
(54883, 0, 1, 'The Flower of Life calls upon me. I WILL NOT fail you, my Queen.', 14, 0, 100, 0, 0, 26047, 0, 53287, 0, 'Enchanted Magus - Called by Azshara 2'),
(54883, 0, 2, 'Yes, Light of Lights! My life is yours!', 14, 0, 100, 0, 0, 26513, 0, 53286, 0, 'Enchanted Magus - Called by Azshara 3'),
(54884, 0, 0, 'I pray that the Light of a Thousand Moons will grant me this honor.', 14, 0, 100, 0, 0, 26042, 0, 53285, 0, 'Enchanted Magus - Called by Azshara 1'),
(54884, 0, 1, 'The Flower of Life calls upon me. I WILL NOT fail you, my Queen.', 14, 0, 100, 0, 0, 26047, 0, 53287, 0, 'Enchanted Magus - Called by Azshara 2'),
(54884, 0, 2, 'Yes, Light of Lights! My life is yours!', 14, 0, 100, 0, 0, 26513, 0, 53286, 0, 'Enchanted Magus - Called by Azshara 3'),
(54969, 0, 0, 'Varo\'then, see that I am not disrupted by this rabble!', 14, 0, 100, 0, 0, 26480, 0, 54118, 0, 'Mannoroth - Encounter start'),
(54969, 1, 0, 'Come Stormrage, and I will show you what happens to those that betray the lord of the Legion!', 14, 0, 100, 0, 0, 26478, 0, 54223, 0, 'Mannoroth - Aggro'),
(54969, 2, 0, 'Lord Sargeras, I will not fail you! Sweep your molten fist through this world, so that it may be reborn in flames and darkness!', 14, 0, 100, 0, 0, 26481, 0, 54256, 0, 'Mannoroth - Phase 2'),
(54969, 3, 0, 'Yes...yes! I can feel his burning eyes upon me, he is close...so close! And then your world will be unmade, your lives as nothing!', 14, 0, 100, 0, 0, 26484, 0, 54259, 0, 'Mannoroth - Phase 3'),
(54969, 4, 0, 'Your blood is MINE, elf!', 14, 0, 100, 0, 0, 26483, 0, 54595, 0, 'Mannoroth - Fel Drain'),
(54969, 5, 0, 'Fall and DIE before me!', 14, 0, 100, 0, 0, 26485, 0, 56641, 0, 'Mannoroth - Slay 1'),
(54969, 5, 1, 'SQUIRM! SCREAM!', 14, 0, 100, 0, 0, 26486, 0, 56642, 0, 'Mannoroth - Slay 2'),
(54969, 5, 2, 'Useless!', 14, 0, 100, 0, 0, 26487, 0, 56643, 0, 'Mannoroth - Slay 3'),
(54969, 5, 3, '[Demonic] Amanare maev il azgalada zila ashj ashj zila enkil!', 14, 0, 100, 0, 0, 26488, 0, 56644, 0, 'Mannoroth - Slay 4'),
(54969, 6, 0, 'Rrraaaghhh!!', 14, 0, 100, 0, 0, 26482, 0, 54555, 0, 'Mannoroth - Fel Firestorm'),
(54969, 7, 0, 'No...no! This victory will not be ripped from my grasp! I will not return to him in failure! I will not be torn from this pitiful world! No...NOOOOOOOO!!!', 14, 0, 100, 0, 0, 26479, 0, 54271, 0, 'Mannoroth - Death'),
(55419, 0, 0, 'Highguard, to arms! For your queen! For Azshara!', 14, 0, 100, 0, 0, 26137, 0, 54119, 0, 'Captain Varo\'then - Aggro'),
(55419, 1, 0, 'None may cross the Queen!', 14, 0, 100, 0, 0, 26138, 0, 56634, 0, 'Captain Varo\'then - Slay 1'),
(55419, 1, 1, 'A deserved death!', 14, 0, 100, 0, 0, 26139, 0, 56635, 0, 'Captain Varo\'then - Slay 2'),
(55419, 1, 2, 'In Azshara\'s name!', 14, 0, 100, 0, 0, 26140, 0, 56636, 0, 'Captain Varo\'then - Slay 3'),
(55419, 2, 0, 'Light of lights...I have failed you. I am sorry...my Azshara...', 14, 0, 100, 0, 0, 26135, 0, 54253, 0, 'Captain Varo\'then - Death'),
(55419, 3, 0, 'For you, Azshara.', 14, 0, 100, 0, 0, 26134, 0, 54225, 0, 'Captain Varo\'then - Sacrificed'),
(55500, 0, 0, 'Explain your presence.', 12, 0, 100, 0, 0, 26080, 0, 54835, 0, 'Illidan Stormrage - Greeting'),
(55500, 1, 0, 'I think we stand a better chance fighting alongside one another.', 12, 0, 100, 0, 0, 26525, 0, 54277, 0, 'Illidan Stormrage - Escort start'),
(55500, 2, 0, 'We now hide in shadows, hidden from our enemies.', 12, 0, 100, 0, 0, 26054, 0, 54705, 0, 'Illidan Stormrage - Shadowcloak'),
(55500, 3, 0, 'I\'ve seen a single Guardian Demon slaughter a hundred elves.  Tread lightly.', 12, 0, 100, 0, 0, 26068, 0, 54296, 0, 'Illidan Stormrage - Demon 1'),
(55500, 3, 1, 'Cut this one down from the shadows.', 12, 0, 100, 0, 0, 26071, 0, 54514, 0, 'Illidan Stormrage - Demon 2'),
(55500, 4, 0, 'We\'re leaving. Stay close.', 12, 0, 100, 0, 0, 26055, 0, 54511, 0, 'Illidan Stormrage - Follow'),
(55500, 5, 0, 'Another demon, ready to be slaughtered.', 12, 0, 100, 0, 0, 26050, 0, 54574, 0, 'Illidan Stormrage - Attack 1'),
(55500, 5, 1, 'My blades hunger.', 12, 0, 100, 0, 0, 26057, 0, 54503, 0, 'Illidan Stormrage - Attack 2'),
(55500, 5, 2, 'Death to the Legion!', 12, 0, 100, 0, 0, 26056, 0, 54444, 0, 'Illidan Stormrage - Attack 3'),
(55500, 5, 3, 'Your magic is pathetic. Let me show you mine.', 12, 0, 100, 0, 0, 26053, 0, 54775, 0, 'Illidan Stormrage - Attack 4'),
(55500, 6, 0, 'Destroy the crystal so we can move on.', 12, 0, 100, 0, 0, 26103, 0, 54468, 0, 'Illidan Stormrage - Crystal 1'),
(55500, 6, 1, 'Smash the crystal. We need to move.', 12, 0, 100, 0, 0, 26104, 0, 54709, 0, 'Illidan Stormrage - Crystal 2'),
(55500, 7, 0, 'Destroy the portal energy focus!', 12, 0, 100, 0, 0, 26105, 0, 54710, 0, 'Illidan Stormrage - Energy focus 1'),
(55500, 7, 1, 'Shut down the portal and we will continue.', 12, 0, 100, 0, 0, 26106, 0, 54716, 0, 'Illidan Stormrage - Energy focus 2'),
(55500, 8, 0, 'Too easy.', 12, 0, 100, 0, 0, 26075, 0, 54573, 0, 'Illidan Stormrage - Portal closed'),
(55500, 9, 0, 'Let us shut down this final portal and finish this.', 12, 0, 100, 0, 0, 26072, 0, 54736, 0, 'Illidan Stormrage - Last portal'),
(55500, 10, 0, 'The demons should all be leaving. We will be at the palace in no time.', 12, 0, 100, 0, 0, 26073, 0, 54750, 0, 'Illidan Stormrage - All portals closed'),
(55500, 11, 0, 'Waiting to attack...', 12, 0, 100, 0, 0, 26100, 0, 54302, 0, 'Illidan Stormrage - Waiting 1'),
(55500, 11, 1, 'Attack. I don\'t like to be kept waiting.', 12, 0, 100, 0, 0, 26081, 0, 54304, 0, 'Illidan Stormrage - Waiting 2'),
(55500, 11, 2, 'Patience is not one of my virtues.', 12, 0, 100, 0, 0, 26083, 0, 54309, 0, 'Illidan Stormrage - Waiting 3'),
(55500, 11, 3, 'I\'ll let you have the first kill.  Don\'t make me regret that.', 12, 0, 100, 0, 0, 26082, 0, 54308, 0, 'Illidan Stormrage - Waiting 4'),
(55500, 11, 4, 'They stand unaware that their deaths are moments away.', 12, 0, 100, 0, 0, 26101, 0, 54575, 0, 'Illidan Stormrage - Waiting 5'),
(55500, 12, 0, 'Nothing will stop me. Not even you, demon.', 14, 0, 100, 0, 0, 26049, 0, 54829, 0, 'Illidan Stormrage - Interrupts Drain Essence'),
(55500, 13, 0, 'My strength returns.', 14, 0, 100, 0, 0, 26102, 0, 54832, 0, 'Illidan Stormrage - Strength returns'),
(55500, 14, 0, 'The hunter became the prey.', 12, 0, 100, 0, 0, 26051, 0, 54838, 0, 'Illidan Stormrage - Peroth\'arn defeated'),
(55500, 15, 0, 'You did well, but for now I must continue alone.  Good hunting.', 12, 0, 100, 0, 0, 26052, 0, 54839, 0, 'Illidan Stormrage - Farewell'),
(55500, 16, 0, 'Over here, in the shadows.', 12, 0, 100, 0, 0, 26076, 0, 54274, 0, 'Illidan Stormrage - Players lost'),
(55532, 0, 0, 'Can you close the portal, brother?', 12, 0, 100, 0, 0, 26084, 0, 54103, 0, 'Illidan Stormrage - Intro 1'),
(55532, 1, 0, 'Very well, we shall break it for you.', 12, 0, 100, 0, 0, 26086, 0, 54104, 0, 'Illidan Stormrage - Intro 2'),
(55532, 2, 0, 'Let them come.', 12, 0, 100, 0, 0, 26085, 0, 54105, 0, 'Illidan Stormrage - Intro 3'),
(55532, 3, 0, 'There are so MANY of them...', 12, 0, 100, 0, 0, 26087, 0, 54109, 0, 'Illidan Stormrage - Attack 1'),
(55532, 3, 1, 'Weak, pitiful creatures. Hardly worthy of being called a legion.', 12, 0, 100, 0, 0, 26088, 0, 54111, 0, 'Illidan Stormrage - Attack 2'),
(55532, 3, 2, 'Oh this will be fun...', 12, 0, 100, 0, 0, 26089, 0, 54112, 0, 'Illidan Stormrage - Attack 3'),
(55532, 4, 0, 'Wait, I have an idea.', 12, 0, 100, 0, 0, 26090, 0, 54113, 0, 'Illidan Stormrage - Waters of Eternity 1'),
(55532, 5, 0, 'What our people could not.', 12, 0, 100, 0, 0, 26091, 0, 54116, 0, 'Illidan Stormrage - Waters of Eternity 2'),
(55532, 6, 0, 'Yes...YES. I can feel the raw power of the Well of Eternity! It is time to end this charade!', 14, 0, 100, 0, 0, 26092, 0, 54117, 0, 'Illidan Stormrage - Waters of Eternity 3'),
(55532, 7, 0, 'Handle Varo\'then. Mannoroth is mine.', 14, 0, 100, 0, 0, 26094, 0, 54184, 0, 'Illidan Stormrage - Encounter start'),
(55532, 8, 0, 'He is still connected to the Well somehow! Focus your attacks on Mannoroth, we must disrupt his concentration!', 14, 0, 100, 0, 0, 26099, 0, 54257, 0, 'Illidan Stormrage - Varo\'then defeated'),
(55532, 9, 0, 'The sword has pierced his infernal armor! Strike him down!', 14, 0, 100, 0, 0, 26095, 0, 54254, 0, 'Illidan Stormrage - Blade embedded'),
(55532, 10, 0, 'You are not the sole wielder of Sargeras\' power, Mannoroth! Behold!', 14, 0, 100, 0, 0, 26096, 0, 54261, 0, 'Illidan Stormrage - Gift of Sargeras 1'),
(55532, 11, 0, 'I will be the savior of our people! I WILL FULFILL MY DESTINY!', 14, 0, 100, 0, 0, 26098, 0, 54264, 0, 'Illidan Stormrage - Gift of Sargeras 2'),
(55532, 12, 0, 'Brother. A timely arrival...', 12, 0, 100, 0, 0, 26060, 0, 56631, 0, 'Illidan Stormrage - Outro 1'),
(55532, 13, 0, 'Aye. It\'s been twisted and turned by too many spells. The fuss we - especially you - made with the portal was too much! The same spell that sent the Burning Legion back into their foul realm now works on the well! It\'s devouring itself and taking its surroundings with it! Fascinating, isn\'t it?', 12, 0, 100, 0, 0, 26061, 0, 56632, 0, 'Illidan Stormrage - Outro 2'),
(55532, 14, 0, 'If you\'ve a way out of here, we should probably use it! I\'ve tried casting myself and Tyrande out of here, but the well is too much in flux!', 12, 0, 100, 0, 0, 26062, 0, 56633, 0, 'Illidan Stormrage - Outro 3'),
(55524, 0, 0, 'He knows what we attempt. We have not much time, the forest crawls with his demons.', 12, 0, 100, 0, 0, 25993, 0, 54108, 0, 'Tyrande Whisperwind - Intro 1'),
(55524, 1, 0, 'Mother moon, guide us through this darkness.', 12, 0, 100, 0, 0, 25994, 0, 54110, 0, 'Tyrande Whisperwind - Intro 2'),
(55524, 2, 0, 'Illidan, what is in that vial? What are you doing?', 12, 0, 100, 0, 0, 25995, 0, 54114, 0, 'Tyrande Whisperwind - Waters of Eternity'),
(55524, 3, 0, 'I will handle the demons. Elune, guide my arrows!', 14, 0, 100, 0, 0, 25997, 0, 54227, 0, 'Tyrande Whisperwind - Encounter start'),
(55524, 4, 0, 'Light of Elune, save me!', 14, 0, 100, 0, 0, 25998, 0, 54229, 0, 'Tyrande Whisperwind - Debilitated'),
(55524, 5, 0, 'I will hold them back for now!', 14, 0, 100, 0, 0, 25999, 0, 54231, 0, 'Tyrande Whisperwind - Blessing of Elune'),
(55524, 6, 0, 'Illidan, I am out of arrows! Moon goddess, protect us from the darkness, that we may see your light again another night!', 14, 0, 100, 0, 0, 26000, 0, 54258, 0, 'Tyrande Whisperwind - Wrath of Elune'),
(55524, 7, 0, 'Illidan...you musn\'t!', 14, 0, 100, 0, 0, 26001, 0, 54262, 0, 'Tyrande Whisperwind - Gift of Sargeras 1'),
(55524, 7, 1, 'No! Illidan!', 14, 0, 100, 0, 0, 26002, 0, 54265, 0, 'Tyrande Whisperwind - Gift of Sargeras 2'),
(55524, 8, 0, 'Malfurion, he has done it! The portal is collapsing!', 14, 0, 100, 0, 0, 26003, 0, 54270, 0, 'Tyrande Whisperwind - Portal collapses'),
(55524, 9, 0, 'There are too many of them!', 14, 0, 100, 0, 0, 26004, 0, 54609, 0, 'Tyrande Whisperwind - Hand of Elune'),
(55524, 10, 0, 'Malfurion...', 12, 0, 100, 0, 0, 25989, 0, 56620, 0, 'Tyrande Whisperwind - Outro 1'),
(55524, 11, 0, 'By the very edge...', 12, 0, 100, 0, 0, 25990, 0, 56621, 0, 'Tyrande Whisperwind - Outro 2'),
(55524, 12, 0, 'I do not know who you are, but I thank you. Without your aid, our world would be...I do not wish to think about it. Moon goddess light your path.', 12, 0, 100, 0, 0, 25991, 0, 56622, 0, 'Tyrande Whisperwind - Outro 3'),
(55570, 0, 0, 'It is being maintained by the will of a powerful demon...Mannoroth.', 12, 0, 100, 0, 0, 26494, 0, 54106, 0, 'Malfurion Stormrage - Intro 1'),
(55570, 1, 0, 'I cannot break his will alone...', 12, 0, 100, 0, 0, 26495, 0, 54107, 0, 'Malfurion Stormrage - Intro 2'),
(55570, 2, 0, 'Hush, Tyrande. Where is Illidan?', 12, 0, 100, 0, 0, 26490, 0, 56637, 0, 'Malfurion Stormrage - Outro 1'),
(55570, 3, 0, 'Illidan! The well is out of control!', 12, 0, 100, 0, 0, 26491, 0, 56638, 0, 'Malfurion Stormrage - Outro 2'),
(55570, 4, 0, 'Not if we\'re caught up in it! Why weren\'t you running? What have you been doing with your hand in the Well?', 12, 0, 100, 0, 0, 26492, 0, 56639, 0, 'Malfurion Stormrage - Outro 3'),
(55570, 5, 0, 'This way!', 12, 0, 100, 0, 0, 26493, 0, 56640, 0, 'Malfurion Stormrage - Outro 4');

-- -----------------------------------------------------------------------------
-- Hour of Twilight (map 940)
-- -----------------------------------------------------------------------------
UPDATE `creature_template` SET `ScriptName` = 'boss_arcurion' WHERE `entry` = 54590;
UPDATE `creature_template` SET `ScriptName` = 'boss_asira_dawnslayer' WHERE `entry` = 54968;
UPDATE `creature_template` SET `ScriptName` = 'boss_archbishop_benedictus' WHERE `entry` = 54938;
UPDATE `creature_template` SET `ScriptName` = 'npc_arcurion_frozen_servitor' WHERE `entry` = 54555;
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_icy_tomb' WHERE `entry` = 54995;
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_thrall_entrance' WHERE `entry` = 54548;
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_thrall_arcurion' WHERE `entry` = 55779;
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_thrall_canyon' WHERE `entry` = 54972;
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_thrall_wyrmrest' WHERE `entry` = 54634;
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_thrall_benedictus' WHERE `entry` = 54971;
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_earthen_ring' WHERE `entry` IN (54663, 54664, 54665, 54666);
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_faceless' WHERE `entry` IN (54632, 54633, 54686);
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_rising_fire_totem' WHERE `entry` = 55474;
UPDATE `creature_template` SET `ScriptName` = 'npc_hour_of_twilight_life_warden' WHERE `entry` = 55549;
UPDATE `creature_template` SET `ScriptName` = 'npc_benedictus_orb' WHERE `entry` IN (55377, 55467);
UPDATE `creature_template` SET `ScriptName` = 'npc_benedictus_blast' WHERE `entry` IN (55427, 55468);
UPDATE `creature_template` SET `ScriptName` = 'npc_benedictus_wave' WHERE `entry` IN (55441, 55469);
UPDATE `creature_template` SET `ScriptName` = 'npc_benedictus_water_shell' WHERE `entry` = 55447;
UPDATE `gameobject_template` SET `ScriptName` = 'go_hour_of_twilight_portal' WHERE `entry` = 210026;

-- The faceless ones attack as soon as they emerge, they no longer have to taunt from below the ground
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` IN (54632, 54633, 54686);

-- Thrall is neither trapped in ice nor rooted when the players meet him, all of this is part of his script
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` IN (55779, 54634);
UPDATE `creature_template_addon` SET `StandState` = 0 WHERE `entry` = 54972;
UPDATE `creature_addon` `a` JOIN `creature` `c` ON `c`.`guid` = `a`.`guid` SET `a`.`auras` = '' WHERE `c`.`map` = 940 AND `c`.`id` IN (55779, 54634, 54632, 54633, 54686);
UPDATE `creature_addon` `a` JOIN `creature` `c` ON `c`.`guid` = `a`.`guid` SET `a`.`StandState` = 0 WHERE `c`.`map` = 940 AND `c`.`id` = 54972;

-- Thrall and the bosses wait for the players at their places
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `map` = 940 AND `id` IN (54548, 55779, 54972, 54971, 54590, 54968, 54938);

-- The group on the ledge above the canyon does not wander around, it leaps down when Thrall arrives
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` IN (254423, 254424, 254425, 254426, 254427);

-- The drakes land in the canyon, their old places on top of the mountain can hardly be reached on foot
UPDATE `creature` SET `position_x` = 4284, `position_y` = 534, `position_z` = -6.3, `orientation` = 3.1 WHERE `guid` = 254593;
UPDATE `creature` SET `position_x` = 4294, `position_y` = 544, `position_z` = -6.5, `orientation` = 3.1 WHERE `guid` = 254595;
UPDATE `creature` SET `position_x` = 4288, `position_y` = 556, `position_z` = -7.3, `orientation` = 3.1 WHERE `guid` = 254596;
UPDATE `creature` SET `position_x` = 4276, `position_y` = 564, `position_z` = -6.7, `orientation` = 3.1 WHERE `guid` = 254598;
UPDATE `creature` SET `position_x` = 4264, `position_y` = 568, `position_z` = -6.5, `orientation` = 3.1 WHERE `guid` = 254601;

-- The second spell belongs to a quest elsewhere and stuns the player, who is then unable to mount the drake
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 55549 AND `spell_id` = 90102;

-- This target dummy would hit every player of the instance with Seeping Light all the time
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 55445;
UPDATE `creature_addon` `a` JOIN `creature` `c` ON `c`.`guid` = `a`.`guid` SET `a`.`auras` = '' WHERE `c`.`map` = 940 AND `c`.`id` = 55445;

-- Gossip options of Thrall
UPDATE `gossip_menu_option` SET `OptionType` = 1, `OptionNpcflag` = 1 WHERE `MenuID` IN (13015, 13063, 13183) AND `OptionID` = 0;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_asira_dawnslayer_mark_of_silence', 'spell_asira_dawnslayer_throw_knife', 'spell_asira_dawnslayer_choking_smoke_bomb', 'spell_asira_dawnslayer_blade_barrier', 'spell_benedictus_shear', 'spell_benedictus_shear_damage', 'spell_benedictus_orbs_target', 'spell_benedictus_wave');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(102726, 'spell_asira_dawnslayer_mark_of_silence'),
(103597, 'spell_asira_dawnslayer_throw_knife'),
(103558, 'spell_asira_dawnslayer_choking_smoke_bomb'),
(103419, 'spell_asira_dawnslayer_blade_barrier'),
(103562, 'spell_asira_dawnslayer_blade_barrier'),
(103149, 'spell_benedictus_shear'),
(103362, 'spell_benedictus_shear'),
(103161, 'spell_benedictus_shear_damage'),
(103526, 'spell_benedictus_shear_damage'),
(103600, 'spell_benedictus_orbs_target'),
(103768, 'spell_benedictus_orbs_target'),
(103684, 'spell_benedictus_wave'),
(103781, 'spell_benedictus_wave');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (102475, 103637, 103600, 103768, 103762);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 102475, 0, 0, 31, 0, 3, 54555, 0, 0, 0, 0, '', 'Lava Burst - Target Frozen Servitor'),
(13, 1, 103637, 0, 0, 31, 0, 3, 55377, 0, 0, 0, 0, '', 'Chain Lightning - Target Purifying Light'),
(13, 2, 103600, 0, 0, 31, 0, 3, 55377, 0, 0, 0, 0, '', 'Purifying Light - Target Purifying Light'),
(13, 2, 103768, 0, 0, 31, 0, 3, 55467, 0, 0, 0, 0, '', 'Corrupting Twilight - Target Corrupting Twilight'),
(13, 1, 103762, 0, 0, 31, 0, 3, 54971, 0, 0, 0, 0, '', 'Engulfing Twilight - Target Thrall');

-- Third destination of the portal at the entrance
DELETE FROM `spell_target_position` WHERE `ID` = 108930 AND `EffectIndex` = 0;
INSERT INTO `spell_target_position` (`ID`, `EffectIndex`, `MapID`, `PositionX`, `PositionY`, `PositionZ`, `Orientation`, `VerifiedBuild`) VALUES
(108930, 0, 940, 3655, 283, -119.5, 3.2, 0);

-- Twilight's Hammer in the canyon
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (55106, 55107, 55109, 55111, 55112);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (55106, 55107, 55109, 55111, 55112);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(55106, 0, 0, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 11, 102921, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Twilight Assassin - On Reset - Cast Stealth'),
(55106, 0, 1, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 11, 102925, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Twilight Assassin - On Aggro - Cast Garrote'),
(55106, 0, 2, 0, 0, 0, 100, 0, 3000, 5000, 6000, 9000, 0, 11, 102924, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Twilight Assassin - In Combat - Cast Ambush'),
(55107, 0, 0, 0, 0, 0, 100, 0, 1000, 2000, 3000, 4000, 0, 11, 102410, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Twilight Ranger - In Combat - Cast Shoot'),
(55107, 0, 1, 0, 0, 0, 100, 0, 5000, 8000, 12000, 15000, 0, 11, 102411, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Twilight Ranger - In Combat - Cast Multi-Shot'),
(55109, 0, 0, 0, 0, 0, 100, 0, 4000, 7000, 9000, 12000, 0, 11, 102967, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Twilight Shadow-Walker - In Combat - Cast Eviscerate'),
(55111, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 8000, 11000, 0, 11, 103001, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Twilight Thug - In Combat - Cast Cleave'),
(55111, 0, 1, 0, 0, 0, 100, 0, 6000, 9000, 10000, 14000, 0, 11, 103000, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Twilight Thug - In Combat - Cast Mighty Blow'),
(55112, 0, 0, 0, 0, 0, 100, 0, 4000, 6000, 8000, 11000, 0, 11, 103002, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Twilight Bruiser - In Combat - Cast Mortal Strike'),
(55112, 0, 1, 0, 0, 0, 100, 0, 8000, 12000, 18000, 22000, 0, 11, 102989, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Twilight Bruiser - In Combat - Cast Thrash');

-- Texts
DELETE FROM `creature_text` WHERE `CreatureID` IN (54548, 55779, 54972, 54971, 54590, 54968, 54938);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(54548, 0, 0, 'Heroes, we have the Dragon Soul. The Aspects await us within Wyrmrest. Hurry -  come with me!', 12, 0, 100, 0, 0, 25870, 0, 53046, 0, 'Thrall - Entrance start'),
(54548, 1, 0, 'How did they find us? Ready your weapons - we\'ve got to get out of this canyon!', 12, 0, 100, 0, 0, 25871, 0, 53826, 0, 'Thrall - Ambush 1'),
(54548, 2, 0, 'What magic is this?', 12, 0, 100, 0, 0, 25872, 0, 53050, 0, 'Thrall - Magic'),
(54548, 3, 0, 'Look out!', 12, 0, 100, 0, 0, 25873, 0, 54489, 0, 'Thrall - Look out'),
(54548, 4, 0, 'Hurry - we must keep moving.', 12, 0, 100, 0, 0, 25874, 0, 53048, 0, 'Thrall - Hurry'),
(54548, 5, 0, 'Another ambush. Watch your backs!', 12, 0, 100, 0, 0, 25875, 0, 54490, 0, 'Thrall - Ambush 2'),
(54548, 6, 0, 'Take a moment to catch your breath before we move on.', 12, 0, 100, 0, 0, 25876, 0, 54491, 0, 'Thrall - Take a moment'),
(55779, 4, 0, 'Hurry - we must keep moving.', 12, 0, 100, 0, 0, 25874, 0, 53048, 0, 'Thrall - Hurry'),
(55779, 7, 0, 'Show yourself!', 12, 0, 100, 0, 0, 25877, 0, 53049, 0, 'Thrall - Show yourself'),
(55779, 8, 0, 'We\'re surrounded - dispatch the ascendant while I keep the ambushers at bay.', 12, 0, 100, 0, 0, 25878, 0, 54177, 0, 'Thrall - Surrounded'),
(55779, 9, 0, 'You\'ve almost got him! Og\'nor ka Lok\'tar - Now we finish this!', 14, 0, 100, 0, 0, 25881, 0, 53963, 0, 'Thrall - Bloodlust'),
(54972, 0, 0, 'We\'ve been discovered. I know you\'re tired, but we cannot keep the Aspects waiting!', 12, 0, 100, 0, 0, 25882, 0, 54294, 0, 'Thrall - Canyon start'),
(54972, 1, 0, 'Beware. Enemies approach!', 12, 0, 100, 0, 0, 25883, 0, 53553, 0, 'Thrall - Enemies 1'),
(54972, 2, 0, 'Let none stand in our way.', 12, 0, 100, 0, 0, 25884, 0, 53821, 0, 'Thrall - Enemies 2'),
(54972, 3, 0, 'The Twilight\'s Hammer returns.', 12, 0, 100, 0, 0, 25885, 0, 53822, 0, 'Thrall - Enemies 3'),
(54972, 4, 0, 'Let them come!', 12, 0, 100, 0, 0, 25886, 0, 53823, 0, 'Thrall - Enemies 4'),
(54972, 5, 0, 'Alexstrasza\'s drakes should meet us here...', 12, 0, 100, 0, 0, 25887, 0, 53857, 0, 'Thrall - Drakes'),
(54972, 6, 0, 'Up there, above us!', 12, 0, 100, 0, 0, 25888, 0, 53875, 0, 'Thrall - Above us'),
(54972, 7, 0, 'An assassin! Quickly, ready yourselves for battle!', 12, 0, 100, 0, 0, 25889, 0, 53913, 0, 'Thrall - Assassin'),
(54972, 8, 0, 'I haven\'t come to be stopped by the likes of you.', 12, 0, 100, 0, 0, 25890, 0, 53968, 0, 'Thrall - Asira aggro'),
(54972, 9, 0, 'Well done, Let us see to our friend...', 12, 0, 100, 0, 0, 25891, 0, 53986, 0, 'Thrall - Asira dead'),
(54972, 10, 0, 'The rest of the drakes should be here shortly. I\'ll fly on ahead; catch up when you can.', 12, 0, 100, 0, 0, 25892, 0, 53987, 0, 'Thrall - Fly ahead'),
(54971, 0, 0, 'I will NOT, Archbishop. It will never be yours.', 12, 0, 100, 0, 0, 25893, 0, 53275, 0, 'Thrall - Refuse'),
(54971, 1, 0, 'You were a figurehead of the Light, Benedictus. How could you betray your own people?', 12, 0, 100, 0, 0, 25894, 0, 53279, 0, 'Thrall - Betrayal'),
(54590, 0, 0, 'Shaman! The Dragon Soul is not yours. Give it up, and you may yet walk away with your life.', 14, 0, 100, 0, 0, 25798, 0, 53797, 0, 'Arcurion - Intro 1'),
(54590, 1, 0, 'You\'re a fool if you think to take your place as the Aspect of Earth, Shaman!', 14, 0, 100, 0, 0, 25802, 0, 53818, 0, 'Arcurion - Intro 2'),
(54590, 2, 0, 'Destroy them all, but bring the Shaman to me!', 14, 0, 100, 0, 0, 25799, 0, 53798, 0, 'Arcurion - Aggro'),
(54590, 3, 0, 'You will go nowhere, Shaman.', 14, 0, 100, 0, 0, 25800, 0, 53803, 0, 'Arcurion - Icy Tomb 1'),
(54590, 3, 1, 'Enough, Shaman!', 14, 0, 100, 0, 0, 25807, 0, 54496, 0, 'Arcurion - Icy Tomb 2'),
(54590, 3, 2, 'The Shaman is mine, focus on his companions!', 14, 0, 100, 0, 0, 25809, 0, 54498, 0, 'Arcurion - Icy Tomb 3'),
(54590, 4, 0, 'The Hour of Twilight falls - the end of all things - you cannot stop it. You are nothing. NOTHING!', 14, 0, 100, 0, 0, 25801, 0, 54097, 0, 'Arcurion - Torrent of Frost 1'),
(54590, 4, 1, 'None will survive!', 14, 0, 100, 0, 0, 25808, 0, 54497, 0, 'Arcurion - Torrent of Frost 2'),
(54590, 5, 0, 'You\'re a mere mortal. It is time you died like one.', 14, 0, 100, 0, 0, 25804, 0, 54495, 0, 'Arcurion - Slay 1'),
(54590, 5, 1, 'Mere mortals.', 14, 0, 100, 0, 0, 25803, 0, 54499, 0, 'Arcurion - Slay 2'),
(54590, 5, 2, 'Your Shaman can\'t protect you.', 14, 0, 100, 0, 0, 25805, 0, 54500, 0, 'Arcurion - Slay 3'),
(54590, 5, 3, 'The Aspects misplaced their trust.', 14, 0, 100, 0, 0, 25806, 0, 54501, 0, 'Arcurion - Slay 4'),
(54590, 6, 0, 'Nothing! Nothing....', 14, 0, 100, 0, 0, 25797, 0, 54502, 0, 'Arcurion - Death'),
(54968, 0, 0, 'Where do you think you\'re going, little lizard?', 14, 0, 100, 0, 0, 25818, 0, 53825, 0, 'Asira Dawnslayer - Intro 1'),
(54968, 1, 0, '...and with that out of the way, you and your flock of fumbling friends are next on my list. Mmm, I thought you\'d never get here!', 14, 0, 100, 0, 0, 25819, 0, 53751, 0, 'Asira Dawnslayer - Intro 2'),
(54968, 2, 0, 'Let\'s get to work, shall we?', 14, 0, 100, 0, 0, 25816, 0, 53268, 0, 'Asira Dawnslayer - Aggro'),
(54968, 3, 0, 'Now you see me...', 14, 0, 100, 0, 0, 25826, 0, 54828, 0, 'Asira Dawnslayer - Choking Smoke Bomb'),
(54968, 4, 0, 'Surprise.', 14, 0, 100, 0, 0, 25827, 0, 54827, 0, 'Asira Dawnslayer - Mark of Silence'),
(54968, 5, 0, 'Bye-bye.', 14, 0, 100, 0, 0, 25825, 0, 54826, 0, 'Asira Dawnslayer - Blade Barrier'),
(54968, 6, 0, 'Tch!  So soon?', 14, 0, 100, 0, 0, 25821, 0, 54822, 0, 'Asira Dawnslayer - Slay 1'),
(54968, 6, 1, 'I hope your friends can do better.', 14, 0, 100, 0, 0, 25822, 0, 54823, 0, 'Asira Dawnslayer - Slay 2'),
(54968, 6, 2, 'Mmm, too much fun!', 14, 0, 100, 0, 0, 25823, 0, 54824, 0, 'Asira Dawnslayer - Slay 3'),
(54968, 6, 3, 'Good night...', 14, 0, 100, 0, 0, 25824, 0, 54825, 0, 'Asira Dawnslayer - Slay 4'),
(54968, 7, 0, 'You\'re much... better... than I thought...', 14, 0, 100, 0, 0, 25817, 0, 54821, 0, 'Asira Dawnslayer - Death'),
(54968, 8, 0, 'Ah. Well. That was even easier than I thought!', 14, 0, 100, 0, 0, 25820, 0, 54820, 0, 'Asira Dawnslayer - Wipe'),
(54938, 0, 0, 'Get inside, quickly! I\'ll hold them off!', 14, 0, 100, 0, 0, 25866, 0, 53254, 0, 'Archbishop Benedictus - Get inside'),
(54938, 1, 0, 'And now, Shaman, you will give the Dragon Soul to ME.', 14, 0, 100, 0, 0, 25867, 0, 53255, 0, 'Archbishop Benedictus - Dragon Soul'),
(54938, 2, 0, 'The Light will consume you!', 14, 0, 100, 0, 0, 25868, 0, 56542, 0, 'Archbishop Benedictus - Wave of Virtue'),
(54938, 3, 0, 'Drown in Shadow!', 14, 0, 100, 0, 0, 25869, 0, 56543, 0, 'Archbishop Benedictus - Twilight Epiphany'),
(54938, 4, 0, 'I looked into the eyes of The Dragon, and despaired...', 14, 0, 100, 0, 0, 25865, 0, 56538, 0, 'Archbishop Benedictus - Death');
