-- Ulduar, second half: Hodir, Thorim, Freya, Mimiron, General Vezax, Yogg-Saron, Algalon and the creatures on the way

-- Sara: her two cries for help are heard in the whole raid
UPDATE `creature_text` SET `TextRange`=3 WHERE `CreatureID`=33134 AND `GroupID` IN (0,1);

-- Freya: the emotes of Eonar's Gift, of her three elementals and of the elders
DELETE FROM `creature_text` WHERE (`CreatureID`=32906 AND `GroupID`=12) OR (`CreatureID` IN (32916,32919,33202) AND `GroupID`=0) OR (`CreatureID`=32913 AND `GroupID`=3) OR (`CreatureID`=32914 AND `GroupID` IN (3,4));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(32906,12,0,'Freya drains the essence of Eonar''s Gift, healing nearby allies!',41,0,100,0,0,0,0,34752,3,'Freya EMOTE_DRAIN_EONARS_GIFT'),
(32916,0,0,'The %s withers into the earth and begins to regenerate.',16,0,100,0,0,0,0,33463,3,'Snaplasher EMOTE_WITHERS'),
(32919,0,0,'The %s withers into the earth and begins to regenerate.',16,0,100,0,0,0,0,33463,3,'Storm Lasher EMOTE_WITHERS'),
(33202,0,0,'The %s withers into the earth and begins to regenerate.',16,0,100,0,0,0,0,33463,3,'Ancient Water Spirit EMOTE_WITHERS'),
(32913,3,0,'Elder Ironbranch casts Iron Roots!',41,0,100,0,0,0,0,33265,0,'Elder Ironbranch EMOTE_ELDER_IRON_ROOTS'),
(32914,3,0,'Elder Stonebark begins to cast |cFFFF0000Ground Tremor!|r',41,0,100,0,0,0,0,33266,0,'Elder Stonebark EMOTE_ELDER_GROUND_TREMOR'),
(32914,4,0,'Elder Stonebark begins to cast Fists of Stone!',41,0,100,0,0,0,0,33268,0,'Elder Stonebark EMOTE_ELDER_FISTS_OF_STONE');

-- Hodir: his emote at the berserk
DELETE FROM `creature_text` WHERE `CreatureID`=32845 AND `GroupID`=9;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(32845,9,0,'%s goes into a berserker rage!',41,0,100,0,0,0,0,34057,0,'Hodir EMOTE_BERSERK');

-- General Vezax: the end of his barrier
DELETE FROM `creature_text` WHERE `CreatureID`=33271 AND `GroupID`=9;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33271,9,0,'The saronite barrier protecting General Vezax shimmers and fades away!',41,0,100,0,0,0,0,33647,0,'General Vezax EMOTE_BARRIER_FADES');

-- Celestial Planetarium Access for 25 players: the keys were removed with patch 4.2.0, the console for 10 players has no lock either
UPDATE `gameobject_template` SET `Data0`=0 WHERE `entry`=194752 AND `Data0`=1831;

-- Ulduar: the tram to Mimiron can be used. The button on the tram is created by the instance as its passenger, the old spawn stood alone in the middle of the map
UPDATE `gameobject_template` SET `ScriptName`='go_ulduar_tram_button' WHERE `entry` IN (194437, 194912, 194914);
DELETE FROM `gameobject` WHERE `guid`=45164 AND `id`=194437;

-- Ulduar: Freya, her elders and allies and Hodir used the spells of 10 players in a raid of 25, the client has no difficulty entry for these pairs
DELETE FROM `spelldifficulty_dbc` WHERE `id` IN (62217,62240,62283,62285,62310,62325,62437,62438,62451,62478,62528,62584,62589,62598,62623,62648,62649,62654,62664);
INSERT INTO `spelldifficulty_dbc` (`id`,`spellid0`,`spellid1`,`spellid2`,`spellid3`) VALUES
(62217,62217,62922,0,0), -- Brightleaf's Sun Beam: Unstable Energy
(62240,62240,62920,0,0), -- Elder Brightleaf: Solar Flare
(62283,62283,62930,0,0), -- Elder Ironbranch: Iron Roots
(62285,62285,62931,0,0), -- Elder Ironbranch: Thorn Swarm
(62310,62310,62928,0,0), -- Elder Ironbranch: Impale
(62325,62325,62932,0,0), -- Elder Stonebark: Ground Tremor
(62437,62437,62859,0,0), -- Freya: Ground Tremor
(62438,62438,62861,0,0), -- Freya: Strengthened Iron Roots
(62451,62451,62865,0,0), -- Freya's Sun Beam: Unstable Energy
(62478,62478,63512,0,0), -- Hodir: Frozen Blows
(62528,62528,62892,0,0), -- Freya: Touch of Eonar
(62584,62584,64185,0,0), -- Eonar's Gift: Lifebinder's Gift
(62589,62589,63571,0,0), -- Ancient Conservator: Nature's Fury
(62598,62598,62937,0,0), -- Detonating Lasher: Detonate
(62623,62623,62872,0,0), -- Freya: Sunbeam
(62648,62648,62939,0,0), -- Storm Lasher: Lightning Lash
(62649,62649,62938,0,0), -- Storm Lasher: Stormbolt
(62654,62654,62936,0,0), -- Ancient Water Spirit: Tidal Wave
(62664,62664,64191,0,0); -- Snaplasher: Hardened Bark

-- Ulduar, trash of the second half: abilities of creatures that only hit
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (33354,33355,33430,33431,33525,33526,33527,33528,33754,33755,33818,33819,33820,33822,33823,33824,33838,34133,34134,34135,34183,34184,34193,34223,34224) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3413300,3413301) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33818,0,0,0,74,0,100,0,0,60,40,8000,12000,11,63760,0,0,0,0,0,7,0,0,0,0,0,0,0,'Twilight Adherent - Friendly Between 0-60% Health - Cast Greater Heal'),
(33818,0,1,0,74,0,100,0,0,85,40,10000,14000,11,37978,32,0,0,0,0,7,0,0,0,0,0,0,0,'Twilight Adherent - Friendly Between 0-85% Health - Cast Renew'),
(33818,0,2,0,0,0,100,0,10000,15000,20000,30000,0,11,13704,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Adherent - In Combat - Cast Psychic Scream'),
(33818,0,3,0,0,0,100,0,12000,18000,20000,28000,0,11,64662,0,0,0,0,0,28,40,1,1,0,0,0,0,'Twilight Adherent - In Combat - Cast Blink'),
(33818,0,4,0,8,0,100,0,64662,0,0,0,0,11,64663,2,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Adherent - On Spellhit Blink - Cast Arcane Burst'),
(33820,0,0,0,0,0,100,0,1000,2500,3500,5000,0,11,63789,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Pyromancer - In Combat - Cast Fireball'),
(33820,0,1,0,0,0,100,0,5000,9000,12000,18000,0,11,63775,0,0,0,0,0,5,30,1,0,0,0,0,0,'Twilight Pyromancer - In Combat - Cast Flamestrike'),
(33820,0,2,0,0,0,100,0,10000,16000,20000,28000,0,11,64662,0,0,0,0,0,28,40,1,1,0,0,0,0,'Twilight Pyromancer - In Combat - Cast Blink'),
(33820,0,3,0,8,0,100,0,64662,0,0,0,0,11,64663,2,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Pyromancer - On Spellhit Blink - Cast Arcane Burst'),
(33838,0,0,0,0,0,100,0,4000,8000,10000,15000,0,11,38064,0,0,0,0,0,1,0,0,0,0,0,0,0,'Enslaved Fire Elemental - In Combat - Cast Blast Wave'),
(33819,0,0,0,0,0,100,0,1000,2500,3500,5000,0,11,63913,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Frost Mage - In Combat - Cast Frostbolt'),
(33819,0,1,0,0,0,100,0,6000,10000,12000,18000,0,11,63758,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Frost Mage - In Combat - Cast Frost Bolt Volley'),
(33819,0,2,0,0,0,100,0,5000,9000,15000,20000,0,11,63912,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Frost Mage - In Combat - Cast Frost Nova'),
(33819,0,3,0,0,0,100,0,10000,16000,20000,28000,0,11,64662,0,0,0,0,0,28,40,1,1,0,0,0,0,'Twilight Frost Mage - In Combat - Cast Blink'),
(33819,0,4,0,8,0,100,0,64662,0,0,0,0,11,64663,2,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Frost Mage - On Spellhit Blink - Cast Arcane Burst'),
(33822,0,0,0,0,0,100,0,2000,4000,5000,8000,0,11,57807,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Guardian - In Combat - Cast Sunder Armor'),
(33822,0,1,0,0,0,100,0,3000,6000,5000,8000,0,11,62317,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Guardian - In Combat - Cast Devastate'),
(33822,0,2,0,0,0,100,0,5000,8000,12000,16000,0,11,63757,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Guardian - In Combat - Cast Thunderclap'),
(33822,0,3,0,0,0,100,0,8000,12000,15000,20000,0,11,52719,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Guardian - In Combat - Cast Concussion Blow'),
(33824,0,0,0,0,0,100,0,2000,4000,6000,9000,0,11,63755,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Shadowblade - In Combat - Cast Deadly Poison'),
(33824,0,1,0,0,0,100,0,4000,6000,5000,8000,0,11,63754,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Shadowblade - In Combat - Cast Backstab'),
(33824,0,2,0,0,0,100,0,6000,10000,10000,14000,0,11,63753,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Shadowblade - In Combat - Cast Fan of Knives'),
(33823,0,0,0,0,0,100,0,3000,6000,8000,12000,0,11,35054,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Slayer - In Combat - Cast Mortal Strike'),
(33823,0,1,0,0,0,100,0,10000,15000,25000,30000,0,11,63784,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Slayer - In Combat - Cast Bladestorm'),
(33754,0,0,0,25,0,100,2,0,0,0,0,0,11,63610,34,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Rune Thunderer - On Reset - Cast Lightning Brand (10 players)'),
(33754,0,1,0,25,0,100,4,0,0,0,0,0,11,63674,34,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Rune Thunderer - On Reset - Cast Lightning Brand (25 players)'),
(33755,0,0,0,25,0,100,0,0,0,0,0,0,11,63616,34,0,0,0,0,1,0,0,0,0,0,0,0,'Dark Rune Ravager - On Reset - Cast Ravage Armor'),
(34134,0,0,0,25,0,100,0,0,0,0,0,0,11,64644,34,0,0,0,0,1,0,0,0,0,0,0,0,'Winter Revenant - On Reset - Cast Shield of the Winter Revenant'),
(34134,0,1,0,0,0,100,2,4000,8000,12000,18000,0,11,64642,0,0,0,0,0,5,50,1,0,0,0,0,0,'Winter Revenant - In Combat - Cast Blizzard (10 players)'),
(34134,0,2,0,0,0,100,4,4000,8000,12000,18000,0,11,64653,0,0,0,0,0,5,50,1,0,0,0,0,0,'Winter Revenant - In Combat - Cast Blizzard (25 players)'),
(34134,0,3,0,0,0,100,0,6000,10000,10000,15000,0,11,64643,0,0,0,0,0,1,0,0,0,0,0,0,0,'Winter Revenant - In Combat - Cast Whirling Strike'),
(34135,0,0,0,0,0,100,2,4000,7000,10000,14000,0,11,64645,0,0,0,0,0,2,0,0,0,0,0,0,0,'Winter Rumbler - In Combat - Cast Cone of Cold (10 players)'),
(34135,0,1,0,0,0,100,4,4000,7000,10000,14000,0,11,64655,0,0,0,0,0,2,0,0,0,0,0,0,0,'Winter Rumbler - In Combat - Cast Cone of Cold (25 players)'),
(34135,0,2,0,0,0,100,2,6000,10000,12000,18000,0,11,64647,0,0,0,0,0,5,60,1,0,0,0,0,0,'Winter Rumbler - In Combat - Cast Snow Blindness (10 players)'),
(34135,0,3,0,0,0,100,4,6000,10000,12000,18000,0,11,64654,0,0,0,0,0,5,60,1,0,0,0,0,0,'Winter Rumbler - In Combat - Cast Snow Blindness (25 players)'),
(34133,0,0,0,0,0,100,2,7000,11000,24000,28000,0,80,3413300,1,0,0,0,0,1,0,0,0,0,0,0,0,'Champion of Hodir - In Combat - Run Script (10 players)'),
(3413300,9,0,0,0,0,100,0,0,0,0,0,0,11,64640,0,0,0,0,0,5,60,1,0,0,0,0,0,'Champion of Hodir - On Script - Cast Freezing Breath'),
(3413300,9,1,0,0,0,100,0,10000,12000,0,0,0,11,64639,0,0,0,0,0,1,0,0,0,0,0,0,0,'Champion of Hodir - On Script - Cast Stomp'),
(34133,0,1,0,0,0,100,4,7000,11000,24000,28000,0,80,3413301,1,0,0,0,0,1,0,0,0,0,0,0,0,'Champion of Hodir - In Combat - Run Script (25 players)'),
(3413301,9,0,0,0,0,100,0,0,0,0,0,0,11,64640,0,0,0,0,0,5,60,1,0,0,0,0,0,'Champion of Hodir - On Script - Cast Freezing Breath'),
(3413301,9,1,0,0,0,100,0,10000,12000,0,0,0,11,64652,0,0,0,0,0,1,0,0,0,0,0,0,0,'Champion of Hodir - On Script - Cast Stomp'),
(34133,0,2,0,31,0,100,0,64640,0,0,0,0,11,64649,0,0,0,0,0,7,0,0,0,0,0,0,0,'Champion of Hodir - On Target Spellhit Freezing Breath - Cast Freezing Breath'),
(33430,0,0,0,25,0,100,0,0,0,0,0,0,11,63007,34,0,0,0,0,1,0,0,0,0,0,0,0,'Guardian Lasher - On Reset - Cast Guardian Pheromones'),
(33430,0,1,0,0,0,100,0,4000,7000,10000,14000,0,11,63047,0,0,0,0,0,2,0,0,0,0,0,0,0,'Guardian Lasher - In Combat - Cast Guardian''s Lash'),
(33431,0,0,0,0,0,100,0,10000,30000,60000,90000,0,11,63059,0,0,0,0,0,1,0,0,0,0,0,0,0,'Forest Swarmer - In Combat - Cast Pollinate'),
(33354,0,0,0,0,0,100,0,4000,7000,12000,16000,0,11,63169,0,0,0,0,0,2,0,0,0,0,0,0,0,'Corrupted Servitor - In Combat - Cast Petrify Joints'),
(33354,0,1,0,0,0,100,2,6000,10000,10000,15000,0,11,63149,0,0,0,0,0,5,60,1,0,0,0,0,0,'Corrupted Servitor - In Combat - Cast Violent Earth (10 players)'),
(33354,0,2,0,0,0,100,4,6000,10000,10000,15000,0,11,63547,0,0,0,0,0,5,60,1,0,0,0,0,0,'Corrupted Servitor - In Combat - Cast Violent Earth (25 players)'),
(33355,0,0,0,74,0,100,0,0,60,45,12000,16000,11,63082,0,0,0,0,0,7,0,0,0,0,0,0,0,'Misguided Nymph - Friendly Between 0-60% Health - Cast Bind Life'),
(33355,0,1,0,0,0,100,0,3000,6000,8000,12000,0,11,63111,0,0,0,0,0,5,60,1,0,0,0,0,0,'Misguided Nymph - In Combat - Cast Frost Spear'),
(33355,0,2,0,16,0,100,2,63136,40,15000,25000,0,11,63136,0,0,0,0,0,7,0,0,0,0,0,0,0,'Misguided Nymph - Friendly Missing Buff - Cast Winter''s Embrace (10 players)'),
(33355,0,3,0,16,0,100,4,63564,40,15000,25000,0,11,63136,0,0,0,0,0,7,0,0,0,0,0,0,0,'Misguided Nymph - Friendly Missing Buff - Cast Winter''s Embrace (25 players)'),
(33525,0,0,0,0,0,100,2,5000,8000,15000,20000,0,11,63272,0,0,0,0,0,5,30,1,0,0,0,0,0,'Mangrove Ent - In Combat - Cast Hurricane (10 players)'),
(33525,0,1,0,0,0,100,4,5000,8000,15000,20000,0,11,63557,0,0,0,0,0,5,30,1,0,0,0,0,0,'Mangrove Ent - In Combat - Cast Hurricane (25 players)'),
(33525,0,2,0,74,0,100,0,0,70,40,8000,12000,11,63242,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mangrove Ent - Friendly Between 0-70% Health - Cast Nourish'),
(33525,0,3,0,2,0,100,1,0,40,0,0,0,11,63241,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mangrove Ent - Between 0-40% Health - Cast Tranquility (No Repeat)'),
(33526,0,0,0,16,0,100,2,63240,40,12000,18000,0,11,63240,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ironroot Lasher - Friendly Missing Buff - Cast Ironroot Thorns (10 players)'),
(33526,0,1,0,16,0,100,4,63553,40,12000,18000,0,11,63240,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ironroot Lasher - Friendly Missing Buff - Cast Ironroot Thorns (25 players)'),
(33527,0,0,0,0,0,100,0,5000,9000,14000,20000,0,11,63247,0,0,0,0,0,2,0,0,0,0,0,0,0,'Nature''s Blade - In Combat - Cast Living Tsunami'),
(33528,0,0,0,0,0,100,0,5000,9000,14000,20000,0,11,63226,0,0,0,0,0,2,0,0,0,0,0,0,0,'Guardian of Life - In Combat - Cast Poison Breath'),
(34183,0,0,0,1,0,100,513,0,0,0,0,0,11,64703,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arachnopod Destroyer - Out of Combat - Cast Summon Clockwork Mechanic (No Repeat)'),
(34183,0,1,0,25,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,29,0,0,0,0,0,0,0,'Arachnopod Destroyer - On Reset - Despawn Passenger'),
(34183,0,2,0,2,0,100,1,0,20,0,0,0,28,63313,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arachnopod Destroyer - Between 0-20% Health - Remove Aura Ride Vehicle (No Repeat)'),
(34183,0,3,0,28,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,7,0,0,0,0,0,0,0,'Arachnopod Destroyer - On Passenger Removed - Set Data 1 1 on Passenger'),
(34183,0,4,0,0,0,100,0,3000,6000,10000,14000,0,11,64776,0,0,0,0,0,5,40,1,0,0,0,0,0,'Arachnopod Destroyer - In Combat - Cast Machine Gun'),
(34183,0,5,0,0,0,100,0,7000,10000,14000,18000,0,11,64717,0,0,0,0,0,2,0,0,0,0,0,0,0,'Arachnopod Destroyer - In Combat - Cast Flame Spray'),
(34183,0,6,0,0,0,100,0,8000,12000,20000,25000,0,11,64779,0,0,1,0,0,17,10,40,0,0,0,0,0,'Arachnopod Destroyer - In Combat - Cast Charged Leap'),
(34184,0,0,0,54,0,100,512,0,0,0,0,0,11,63313,0,0,0,0,0,7,0,0,0,0,0,0,0,'Clockwork Mechanic - On Just Summoned - Cast Ride Vehicle'),
(34184,0,1,2,38,0,100,0,1,1,0,0,0,19,33554432,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clockwork Mechanic - On Data Set 1 1 - Remove Flag Not Selectable'),
(34184,0,2,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Clockwork Mechanic - On Data Set 1 1 - Start Attack'),
(34184,0,3,0,0,0,100,0,2000,4000,30000,40000,0,11,64966,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clockwork Mechanic - In Combat - Cast Ice Turret'),
(34184,0,4,0,7,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clockwork Mechanic - On Evade - Despawn'),
(34224,0,0,1,54,0,100,0,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ice Turret - On Just Summoned - Disable Combat Movement'),
(34224,0,1,2,61,0,100,0,0,0,0,0,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ice Turret - On Just Summoned - Stop Attacking'),
(34224,0,2,0,61,0,100,0,0,0,0,0,0,11,64920,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ice Turret - On Just Summoned - Cast Ice Nova'),
(34224,0,3,0,1,0,100,0,15000,15000,15000,15000,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ice Turret - Out of Combat - Despawn'),
(34193,0,0,0,0,0,100,0,4000,8000,20000,30000,0,11,65008,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clockwork Sapper - In Combat - Cast Energy Sap'),
(34193,0,1,0,6,0,100,0,0,0,0,0,0,11,64873,2,0,0,0,0,1,0,0,0,0,0,0,0,'Clockwork Sapper - On Just Died - Cast Sapper Explosion'),
(34223,0,0,1,54,0,100,0,0,0,0,0,0,11,64875,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sapper Explosion - On Just Summoned - Cast Sapper Explosion'),
(34223,0,1,0,61,0,100,0,0,0,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sapper Explosion - On Just Summoned - Despawn In 6000 ms');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33354,33355,33430,33431,33525,33526,33527,33528,33754,33755,33818,33819,33820,33822,33823,33824,33838,34133,34134,34135,34183,34184,34193,34223,34224);

-- Guardian Pheromones (63006) help the Forest Swarmers only, Pollinate (63059) is for the Guardian Lasher
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (63006,63059);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,63006,0,0,31,0,3,33431,0,0,0,0,'','Swarming Pheromones - targets Forest Swarmer'),
(13,7,63059,0,0,31,0,3,33430,0,0,0,0,'','Pollinate - targets Guardian Lasher');

-- Faceless Horror: script, raid emote at 50 % and the pull of its Death Grip
UPDATE `creature_template` SET `ScriptName`='npc_faceless_horror' WHERE `entry`=33772;
DELETE FROM `creature_text` WHERE `CreatureID`=33772 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33772,0,0,'%s surrounds itself with a void barrier as a dark shadow coalesces nearby!',41,0,100,0,0,0,0,33826,0,'Faceless Horror EMOTE_VOID_BARRIER');
DELETE FROM `spell_script_names` WHERE `spell_id`=64430 AND `ScriptName`='spell_dk_death_grip';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (64430,'spell_dk_death_grip');

-- Champion of Hodir: short jump of his Stomp
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_champion_of_hodir_stomp';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (64639,'spell_champion_of_hodir_stomp'),(64652,'spell_champion_of_hodir_stomp');

-- Ulduar: two more pairs without a difficulty entry in the client: Mimiron's Napalm Shell and the Petrified Bark of Elder Stonebark
DELETE FROM `spelldifficulty_dbc` WHERE `id` IN (62337,63666);
INSERT INTO `spelldifficulty_dbc` (`id`,`spellid0`,`spellid1`,`spellid2`,`spellid3`) VALUES
(62337,62337,62933,0,0), -- Elder Stonebark: Petrified Bark
(63666,63666,65026,0,0); -- Leviathan Mk II: Napalm Shell
