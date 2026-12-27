-- Icecrown Citadel: Crok says "Push forward!" at the second group of the hall and stays behind after the death of Sister Svalna
DELETE FROM `creature_text` WHERE `CreatureID`=37129 AND `GroupID` IN (9,10);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(37129,9,0,'Push forward!',14,0,100,0,0,16822,37014,0,'Crok Scourgebane - SAY_CROK_COMBAT_WP_1'),
(37129,10,0,'I''ll remain and inform Tirion of our progress. You must press on and bring down Sindragosa. Lok''tar, champions!',14,0,100,0,0,16830,37018,0,'Crok Scourgebane - SAY_CROK_FAREWELL');

-- Icecrown Citadel: the defenders of the room before the lair of Sindragosa. Her Ward calls them when the first player steps on the rune in the middle
DELETE FROM `areatrigger_scripts` WHERE `entry`=5623;
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES (5623,'at_sindragosas_ward');
DELETE FROM `creature_text` WHERE `CreatureID`=37503;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(37503,0,0,'You must not approach the Frost Queen. Quickly, stop them!',14,0,100,0,0,17167,37105,0,'Sindragosa''s Ward - SAY_WARD_INTRUDERS');
UPDATE `creature_template` SET `ScriptName`='npc_sindragosas_ward' WHERE `entry`=37503;
UPDATE `creature_template` SET `ScriptName`='npc_sindragosas_ward_defender' WHERE `entry` IN (37501,37502,37232,37228,37229);
-- ESTIMATE: the Frostwarden still had the default damage modifier 1. All other elites of this raid have 3.37 / 5.84 (warriors) and 3.21 / 5.57 (mages) for 10 / 25 players
UPDATE `creature_template` SET `DamageModifier`=3.37 WHERE `entry`=37228;
UPDATE `creature_template` SET `DamageModifier`=5.84 WHERE `entry`=38134;
UPDATE `creature_template` SET `DamageModifier`=3.21 WHERE `entry`=37229;
UPDATE `creature_template` SET `DamageModifier`=5.57 WHERE `entry`=38137;
DELETE FROM `creature` WHERE `guid`=411400;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`MovementType`) VALUES
(411400,37503,631,4812,4812,15,1,169,4181.28,2483.65,211.033,3.14159,604800,0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (71316,71317);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(71316,'spell_trash_npc_glacial_strike'),
(71317,'spell_trash_npc_glacial_strike');

-- Icecrown Citadel: abilities of the Ymirjar in the Frostwing Halls, they had none. Summon Ymirjar and Frozen Orb need a script
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (37127,37132,37133,37134,38125);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (37127,37132,37133,37134,38125);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38125,0,0,0,0,0,100,1,2500,8000,0,0,0,11,71303,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ymirjar Deathbringer - In Combat - Cast Summon Ymirjar (No Repeat)'),
(38125,0,1,0,0,0,100,0,3500,7000,11000,21000,0,11,71298,0,0,0,0,0,5,20,1,0,0,0,0,0,'Ymirjar Deathbringer - In Combat - Cast Banish'),
(38125,0,2,0,2,0,100,1,0,30,0,0,0,11,71299,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ymirjar Deathbringer - Between 0-30% Health - Cast Death''s Embrace (No Repeat)'),
(38125,0,3,0,0,0,100,0,0,500,3200,3400,0,11,71296,64,0,0,0,0,2,0,0,0,0,0,0,0,'Ymirjar Deathbringer - In Combat CMC - Cast Shadow Bolt'),
(37127,0,0,0,4,0,100,0,0,0,0,0,0,11,71270,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ymirjar Frostbinder - On Aggro - Cast Arctic Chill'),
(37127,0,1,0,0,0,100,0,2000,4000,11000,11500,0,11,71274,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ymirjar Frostbinder - In Combat - Cast Frozen Orb'),
(37133,0,0,0,0,0,100,0,6000,8000,15000,20000,0,11,41056,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ymirjar Warlord - In Combat - Cast Whirlwind'),
(37132,0,0,0,0,0,100,0,3000,5000,3500,6000,0,11,71257,0,0,0,0,0,2,0,0,0,0,0,0,0,'Ymirjar Battle-Maiden - In Combat - Cast Barbaric Strike'),
(37132,0,1,0,0,0,100,0,10000,15000,20000,25000,0,11,71258,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ymirjar Battle-Maiden - In Combat - Cast Adrenaline Rush'),
(37134,0,0,0,11,0,100,20,0,0,0,0,0,11,71705,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ymirjar Huntress - On Respawn - Cast Summon Warhawk (25 Players)'),
(37134,0,1,0,0,0,100,0,8000,12000,30000,35000,0,11,71249,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ymirjar Huntress - In Combat - Cast Ice Trap'),
(37134,0,2,0,0,0,100,0,10000,15000,15000,20000,0,11,71252,0,0,0,0,0,28,40,1,1,0,0,0,0,'Ymirjar Huntress - In Combat - Cast Volley'),
(37134,0,3,0,9,0,100,0,5,30,2000,2500,0,11,71253,64,0,0,0,0,2,0,0,0,0,0,0,0,'Ymirjar Huntress - Within 5-30 Range CMC - Cast Shoot');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (71274,71303);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(71274,'spell_icc_frozen_orb'),
(71303,'spell_icc_summon_ymirjar');

-- Icecrown Citadel: Crok Scourgebane and his captains arrive through the Scourge transporter of the Upper Spire
DELETE FROM `creature_text` WHERE (`CreatureID`=37129 AND `GroupID`=11) OR (`CreatureID` IN (37123,37125) AND `GroupID`=5);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(37129,11,0,'Our champions have lost much blood in the struggle to activate this Scourge transporter. We must be prepared to return the favor. Follow me, men!',14,0,100,0,0,0,37391,0,'Crok Scourgebane - SAY_CROK_ARRIVAL'),
(37123,5,0,'By the light, the transporter worked!',14,0,100,0,0,0,37435,0,'Captain Brandon - SAY_CAPTAIN_ARRIVAL'),
(37125,5,0,'I can feel the Lich King reaching out...watching us.',14,0,100,0,0,0,37437,0,'Captain Rupert - SAY_CAPTAIN_ARRIVAL');
