-- Sunwell Plateau: Kil'jaeden
-- The Hands of the Deceiver are summoned by the controller, the static spawns are duplicates
DELETE FROM `creature` WHERE `id`=25588 AND `guid` IN (44468,45514,55063);

-- Orbs of the Blue Flight
UPDATE `gameobject_template` SET `ScriptName`='go_orb_of_the_blue_flight' WHERE `entry` IN (187869,188114,188115,188116);
UPDATE `gameobject_template` SET `ScriptName`='' WHERE `entry`=188415;

-- Power of the Blue Flight: Blink, Breath: Haste, Breath: Revitalize, Shield of the Blue
UPDATE `creature_template` SET `spell1`=45862, `spell2`=45856, `spell3`=45860, `spell4`=45848 WHERE `entry`=25653;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_kiljaeden_fire_bloom','spell_kiljaeden_shield_orb_shadow_bolt','spell_kiljaeden_shadow_spike','spell_kiljaeden_vengeance_of_the_blue_flight');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(45641,'spell_kiljaeden_fire_bloom'),
(45680,'spell_kiljaeden_shield_orb_shadow_bolt'),
(46680,'spell_kiljaeden_shadow_spike'),
(45839,'spell_kiljaeden_vengeance_of_the_blue_flight');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (45680,45885);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,45680,0,0,31,0,4,0,0,0,0,0,'','Shadow Bolt (Shield Orb) - Target players'),
(13,3,45885,0,0,31,0,4,0,0,0,0,0,'','Shadow Spike (Kil''jaeden) - Target players');
