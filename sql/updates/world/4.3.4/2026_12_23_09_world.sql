-- Zul'Aman: Nalorakk, Halazzi, Hex Lord Malacrass, Daakara and the rewards of the timed run
-- Script names
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_halazzi_spirit_of_the_lynx' WHERE `entry`=24143;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_halazzi_refreshing_water_totem' WHERE `entry`=52755;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_hexlord_malacrass_minion' WHERE `entry` IN (24240,24242,24244,24246);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_hexlord_malacrass_blood_worm' WHERE `entry`=52827;
-- Fire Nova Totem: hostile to players like the other totems of Zul'Aman
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_hexlord_malacrass_fire_nova_totem', `faction`=16 WHERE `entry`=24320;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_daakara_grievous_throw','spell_daakara_energy_storm','spell_hexlord_malacrass_blood_worm');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(43093,'spell_daakara_grievous_throw'),
(97639,'spell_daakara_grievous_throw'),
(42577,'spell_daakara_energy_storm'),
(97628,'spell_hexlord_malacrass_blood_worm');

-- Feather Vortex: Feather Vortex, Column of Fire: Column of Fire
UPDATE `creature_template_addon` SET `auras`='43120' WHERE `entry`=24136;
UPDATE `creature_template_addon` SET `auras`='43218' WHERE `entry`=24187;

-- Refreshing Stream restores players and Halazzi, the Blood Worms heal Malacrass
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (97505,97630);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,97505,0,0,31,0,4,0,0,0,0,0,'','Refreshing Stream - Target players'),
(13,3,97505,0,1,31,0,3,23577,0,0,0,0,'','Refreshing Stream - Target Halazzi'),
(13,1,97630,0,0,31,0,3,24239,0,0,0,0,'','Blood Worm - Target Hex Lord Malacrass');

-- The cages of Norkani and Kasha have to be closed until the prisoners are saved
UPDATE `gameobject` SET `state`=1 WHERE `map`=568 AND `id` IN (187377,187378,187379,187380);

-- Kasha's Bag: Amani Battle Bear for saving all prisoners in time
DELETE FROM `gameobject_loot_template` WHERE `Entry`=22797 AND `Item`=69747;
INSERT INTO `gameobject_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(22797,69747,0,100,0,0,1,0,1,1,'Kasha''s Bag - Amani Battle Bear');
