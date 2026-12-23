-- Instances: doors of the disabled battlefields, Lady Vashj generators, Halion cutter, spell scripts, Mutanus
-- Lady Vashj: the shield generators are used with the Tainted Core, the script handles the click
UPDATE `gameobject_template` SET `ScriptName`='go_vashj_shield_generator' WHERE `entry` IN (185051,185052,185053,185054);
UPDATE `gameobject_template_addon` SET `flags`=32 WHERE `entry` IN (185051,185052,185053,185054);

-- Baradin Hold (Tol Barad) and Vault of Archavon (Wintergrasp): open the way in, only the disabled battlefield scripts would do it
UPDATE `gameobject` SET `state`=0 WHERE `guid`=233476 AND `id`=206576;
UPDATE `gameobject` SET `state`=0 WHERE `guid`=60070 AND `id`=194323;

-- Halion: Orb Carrier and Orb Rotation Focus exist in all difficulties
UPDATE `creature` SET `spawnMask`=15 WHERE `guid` IN (42639,42651) AND `id` IN (40091,40081);

-- Spell scripts: Koralon - Flaming Cinder, Mage-Lord Urom - Time Bomb
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_koralon_flaming_cinder','spell_urom_time_bomb');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66690,'spell_koralon_flaming_cinder'),
(51121,'spell_urom_time_bomb'),
(59376,'spell_urom_time_bomb');

-- Mutanus the Devourer: his three abilities
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=3654 AND `id` IN (1,2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3654,0,1,0,0,0,100,0,8000,12000,25000,32000,11,7967,0,0,0,0,0,5,0,0,0,0,0,0,0,'Mutanus the Devourer - In Combat - Cast Naralex''s Nightmare'),
(3654,0,2,0,0,0,100,0,15000,20000,22000,30000,11,7399,0,0,0,0,0,5,0,0,0,0,0,0,0,'Mutanus the Devourer - In Combat - Cast Terrify'),
(3654,0,3,0,0,0,100,0,5000,8000,14000,20000,11,8150,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mutanus the Devourer - In Combat - Cast Thundercrack');
