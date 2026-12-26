-- 5870 Fireside Chat: the talk option of Deldren Ravenelm (52921) and its answer never appeared, type and npc flag of the options were 0
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID` IN (12795, 12981) AND `OptionID`=0;
-- the same for Dordaen Nightweaver (52986)
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=12914 AND `OptionID`=0;

-- ---------------------------------------------------------------------------
-- Earthmender Norsala (43503): she offered to begin the fight only with the quest "Wrath of the Fungalmancer" (26583),
-- in the daily quest "Glop, Son of Glop" (28390) Fungalmancer Glop could not be attacked.
-- achievements: 5445
-- ---------------------------------------------------------------------------
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11739 AND `SourceEntry`=0 AND `ElseGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(15,11739,0,0,1,9,0,28390,0,0,0,'Show gossip option if quest ''Glop, Son of Glop'' is taken');

-- ---------------------------------------------------------------------------
-- The Hatchery (area 5050) did not give the phase 194 of the other areas of Mount Hyjal: Aviana's Guardians (40720, 40723), who stand there, could not be seen.
-- achievements: 5860, 4959
-- ---------------------------------------------------------------------------
DELETE FROM `phase_area` WHERE `AreaId`=5050 AND `PhaseId`=194;
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(5050,194,'Mount Hyjal - The Hatchery - Phase 194');

-- ---------------------------------------------------------------------------
-- Rotations of new objects that were not normalized (the server used the orientation instead and logged an error)
-- ---------------------------------------------------------------------------
UPDATE `gameobject` SET `rotation0`=0,`rotation1`=0,`rotation2`=SIN(`orientation`/2),`rotation3`=COS(`orientation`/2) WHERE `guid` IN (
262000,262018,262020,262026,262062,262081,262084,262091,262134,262153,262192,262193,262221,262229,262233,
262235,262237,262238,262240,262249,262267,262282,262295,262306,262311,262353,262357,262364,262367,262372,
262374,262375,262385,262399,262417,262456,262465,262484,262502,262503,262522,262551,262553,262554,262555,
262556,262575,262584,262597,263044,263049,263050,263069,263085,263097,263099,263105,263125,263128,263129,
263131,263204,263230,263234,263250,263252,263269,263276,263279,270033,270034);

-- ---------------------------------------------------------------------------
-- Firelands invasion: the Regrowth exists only after Aessina's Miracle (25372, warcraft.wiki.gg "Opening the Door" and
-- "Guardians of Hyjal: Firelands Invasion!"). Without it a player of level 85 could start the chain, but stood in the old terrain
-- (terrain swap 719), whose areas do not give the phases of the invasion: the camp of the next quest was empty.
-- achievements: 5859, 5866, 5870, 5879
-- ---------------------------------------------------------------------------
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (29145,29387,29388,29389);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29145,0,0,8,0,25372,0,0,0,'Opening the Door - only after Aessina''s Miracle'),
(19,0,29387,0,0,8,0,25372,0,0,0,'Guardians of Hyjal: Firelands Invasion! - only after Aessina''s Miracle'),
(19,0,29388,0,0,8,0,25372,0,0,0,'Guardians of Hyjal: Firelands Invasion! - only after Aessina''s Miracle'),
(19,0,29389,0,0,8,0,25372,0,0,0,'Guardians of Hyjal: Firelands Invasion! - only after Aessina''s Miracle');

-- ---------------------------------------------------------------------------
-- Firelands invasion, Sanctuary of Malorne in phase 425: Hamuul, Malfurion, Saynna Stormrunner and Elderlimb are hidden with
-- quest invisibility that no spell uncovered, so 29199, 29200, 29201 and the way to the Molten Front could not be taken.
-- Hamuul gets the second kind (49415, seen with 49417), the detection of his original one is too weak (81497).
-- Nothing uncovers the kind of Saynna (89304), she stands there openly.
-- The times are estimates from the quest chain: Hamuul until Leyara burns him (29200), Malfurion until he is in the Molten Front (29201),
-- Elderlimb from Calling the Ancients (29283).
-- achievements: 5859, 5866, 5870, 5879
-- ---------------------------------------------------------------------------
UPDATE `creature_addon` SET `auras`='49415' WHERE `guid`=387828;
UPDATE `creature_addon` SET `auras`='' WHERE `guid`=387834;
DELETE FROM `spell_area` WHERE (`spell`=49417 AND `area`=5019) OR (`spell`=94567 AND `area`=5019) OR (`spell`=100615 AND `area`=5019);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(49417,5019,0,29200,0,0,2,3,64,11),
(94567,5019,0,29201,0,0,2,3,64,11),
(100615,5019,29283,0,0,0,2,3,74,11);
