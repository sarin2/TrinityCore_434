-- Quests of Northrend whose giver only appears during the story: Brann Bronzebeard and Thorim in the Storm Peaks, the companions of the
-- Frenzyheart and the Oracles in Sholazar Basin, Lord-Commander Arete in Icecrown and Kurzel in Drak'Tharon Keep.
-- "ESTIMATE" marks what is not in the data and was chosen.

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Brann Bronzebeard (29579), called with his communicator
-- ---------------------------------------------------------------------------------------------------------------
-- Aid from the Explorers' League (12871) and Going After the Core (13273) follow Norgannon's Shell (12872 of the Alliance, 12928 of the Horde).
-- They were offered at the very first call, and the first of them takes the communicator away when it is handed in.
UPDATE `quest_template_addon` SET `PrevQuestID`=12872 WHERE `ID`=12871;
UPDATE `quest_template_addon` SET `PrevQuestID`=12928 WHERE `ID`=13273;

-- The quest texts send everyone who has lost the communicator (40971) to Archaeologist Andorin (29650) or Moteha Windborn (29937),
-- but neither had anything to say about it. They hand out a new one as long as Brann is still needed.
DELETE FROM `gossip_menu_option` WHERE (`MenuID`=9929 AND `OptionID`=0) OR (`MenuID`=9854 AND `OptionID`=0);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(9929,0,0,'I lost Brann''s Communicator and need a replacement.',31229,1,1,0,0,0,0,NULL,0,0),
(9854,0,0,'I lost Brann''s Communicator and need a replacement.',33084,1,1,0,0,0,0,NULL,0,0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (9929,9854) AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,9929,0,0,0, 2,0,40971,1,1,1,0,0,'','Andorin: new communicator - the player has none, the bank counts'),
(15,9929,0,0,0,28,0,12855,0,0,0,0,0,'','Andorin: new communicator - Sniffing Out the Perpetrator is complete'),
(15,9929,0,0,1, 2,0,40971,1,1,1,0,0,'','Andorin: new communicator - the player has none, the bank counts'),
(15,9929,0,0,1, 8,0,12855,0,0,0,0,0,'','Andorin: new communicator - Sniffing Out the Perpetrator is rewarded'),
(15,9929,0,0,1,14,0,12885,0,0,0,0,0,'','Andorin: new communicator - The Exiles of Ulduar was never taken'),
(15,9929,0,0,2, 2,0,40971,1,1,1,0,0,'','Andorin: new communicator - the player has none, the bank counts'),
(15,9929,0,0,2, 8,0,12855,0,0,0,0,0,'','Andorin: new communicator - Sniffing Out the Perpetrator is rewarded'),
(15,9929,0,0,2,14,0,12871,0,0,0,0,0,'','Andorin: new communicator - Aid from the Explorers'' League was never taken'),
(15,9854,0,0,0, 2,0,40971,1,1,1,0,0,'','Moteha: new communicator - the player has none, the bank counts'),
(15,9854,0,0,0,28,0,12910,0,0,0,0,0,'','Moteha: new communicator - Sniffing Out the Perpetrator is complete'),
(15,9854,0,0,1, 2,0,40971,1,1,1,0,0,'','Moteha: new communicator - the player has none, the bank counts'),
(15,9854,0,0,1, 8,0,12910,0,0,0,0,0,'','Moteha: new communicator - Sniffing Out the Perpetrator is rewarded'),
(15,9854,0,0,1,14,0,12929,0,0,0,0,0,'','Moteha: new communicator - The Earthen of Ulduar was never taken'),
(15,9854,0,0,2, 2,0,40971,1,1,1,0,0,'','Moteha: new communicator - the player has none, the bank counts'),
(15,9854,0,0,2, 8,0,12910,0,0,0,0,0,'','Moteha: new communicator - Sniffing Out the Perpetrator is rewarded'),
(15,9854,0,0,2, 8,0,13285,0,0,1,0,0,'','Moteha: new communicator - Forging the Keystone is not rewarded');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (29650,29937);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (29650,29937);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(29650,0,0,1,62,0,100,0,9929,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Archaeologist Andorin - On Gossip Option 0 Selected - Close Gossip'),
(29650,0,1,0,61,0,100,0,   0,0,0,0,0,56,40971,1,0,0,0,0,7,0,0,0,0,0,0,0,'Archaeologist Andorin - On Gossip Option 0 Selected - Give Brann''s Communicator'),
(29937,0,0,1,62,0,100,0,9854,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Moteha Windborn - On Gossip Option 0 Selected - Close Gossip'),
(29937,0,1,0,61,0,100,0,   0,0,0,0,0,56,40971,1,0,0,0,0,7,0,0,0,0,0,0,0,'Moteha Windborn - On Gossip Option 0 Selected - Give Brann''s Communicator');

-- ---------------------------------------------------------------------------------------------------------------
-- 2. Thorim (30390) comes to King Jokkum: Krolmir, Hammer of Storms (13010) and The Terrace of the Makers (13057)
-- ---------------------------------------------------------------------------------------------------------------
-- Thorim leaves after eight minutes. King Jokkum only called him while 13010 was open, so whoever was late could neither hand it in nor
-- take 13057. He now calls him again when 13010 is complete, and when it is rewarded but 13057 was never taken.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=9900 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,9900,0,0,0, 5,0, 1119,240,0,0,0,0,'','King Jokkum: Krolmir - the player is at least friendly'),
(15,9900,0,0,0, 9,0,13010,  0,0,0,0,0,'','King Jokkum: Krolmir - Krolmir, Hammer of Storms is in the log'),
(15,9900,0,0,1, 5,0, 1119,240,0,0,0,0,'','King Jokkum: Krolmir - the player is at least friendly'),
(15,9900,0,0,1,28,0,13010,  0,0,0,0,0,'','King Jokkum: Krolmir - Krolmir, Hammer of Storms is complete'),
(15,9900,0,0,2, 5,0, 1119,240,0,0,0,0,'','King Jokkum: Krolmir - the player is at least friendly'),
(15,9900,0,0,2, 8,0,13010,  0,0,0,0,0,'','King Jokkum: Krolmir - Krolmir, Hammer of Storms is rewarded'),
(15,9900,0,0,2,14,0,13057,  0,0,0,0,0,'','King Jokkum: Krolmir - The Terrace of the Makers was never taken');

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Lafoo (28120) digs up treasures: Gods like Shiny Things (12572), also Jaloot and Moodle in Appeasing the Great Rain Stone (12704)
-- ---------------------------------------------------------------------------------------------------------------
-- The Glinting Dirt (28362) counts through eight phases, which decide what is dug up. The way back to the first phase worked only once,
-- so a place that was not dug up in its first sixteen seconds beside the companion gave nothing but bugs from then on.
UPDATE `smart_scripts` SET `event_flags`=0, `event_param3`=100, `event_param4`=100 WHERE `entryorguid`=28362 AND `source_type`=0 AND `id`=9;
-- The companion runs to the dirt, but walks back to the player before he has finished digging. He was then more than two yards away and
-- the dirt was not found any more, unless the player stood right on it. The same search as for the way there is used now.
UPDATE `smart_scripts` SET `target_type`=11, `target_param1`=28362, `target_param2`=10, `target_param3`=0 WHERE `entryorguid`=2812000 AND `source_type`=9 AND `id`=2;

-- ---------------------------------------------------------------------------------------------------------------
-- 4. The two tribes of Sholazar Basin can be fought while a quest asks for it
-- ---------------------------------------------------------------------------------------------------------------
-- The Mistwhisper gorlocs belong to the faction The Oracles (1105), the Frenzyheart tribe to its own faction (1104). Both factions are marked
-- "peace is forced" in the client data, so a player is never at war with them and could not attack anybody of them: The Mist Isn't Listening
-- (12538), The Lost Mistwhisper Treasure (12575) and Forced Hand (12576) could not be finished, and with them everything that follows.
-- Two hidden server-side spells set the reaction to neutral (yellow, can be attacked, does not attack by itself) as long as one of these
-- quests is in the log. ESTIMATE: the way it is done; the client data hold no spell for it.
DELETE FROM `spell_dbc` WHERE `Id` IN (123457,123458);
INSERT INTO `spell_dbc` (`Id`,`Attributes`,`CastingTimeIndex`,`DurationIndex`,`RangeIndex`,`SchoolMask`,`SpellName`) VALUES
(123457,208,1,21,1,1,'Sholazar Basin - The Oracles can be attacked (quest)'),
(123458,208,1,21,1,1,'Sholazar Basin - Frenzyheart Tribe can be attacked (quest)');
DELETE FROM `spelleffect_dbc` WHERE `Id` IN (162260,162261);
INSERT INTO `spelleffect_dbc` (`Id`,`Effect`,`EffectAura`,`EffectBasePoints`,`EffectMiscValue`,`EffectImplicitTargetA`,`SpellID`,`EffectIndex`,`Comment`) VALUES
(162260,6,139,3,1105,1,123457,0,'Sholazar Basin - forced reaction neutral with The Oracles'),
(162261,6,139,3,1104,1,123458,0,'Sholazar Basin - forced reaction neutral with the Frenzyheart Tribe');
-- A change of a quest only looks at the rows that name this quest. The two rows of the Frenzyheart Tribe name each other, in any state (107),
-- so that the tribe can still be attacked for one of the two quests when the other one is handed in or given up.
DELETE FROM `spell_area` WHERE `spell` IN (123457,123458);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(123457,3711,12538,0,0,0,2,3,10,0),
(123458,3711,12575,12576,0,0,2,3,10,107),
(123458,3711,12576,12575,0,0,2,3,10,107);

-- ---------------------------------------------------------------------------------------------------------------
-- 5. Lord-Commander Arete in the Crimson Cathedral: Second Chances (12847), The Admiral Revealed (12852)
-- ---------------------------------------------------------------------------------------------------------------
-- Arete steps through his gate four seconds after it has been opened. A second one was summoned at once at the place of the player.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=26560 AND `spell_effect`=18280;
-- He waits only 98 seconds after his questions and never comes back once Second Chances is handed in. Who missed or gave up The Admiral
-- Revealed could not take it any more. ESTIMATE: Arete at Death's Rise (29344) offers it as well.
DELETE FROM `creature_queststarter` WHERE `id`=29344 AND `quest`=12852;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (29344,12852);

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Kurzel in Drak'Tharon Keep (55677): a new piece of cloth for Head Games (13129)
-- ---------------------------------------------------------------------------------------------------------------
-- "I lost my cloth. Can you rip me off another piece?" was in the data, but was never shown and did nothing.
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=13156 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=13156;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,13156,0,0,0,9,0,13129,0,0,0,0,0,'','Kurzel - new cloth: Head Games is in the quest log'),
(15,13156,0,0,0,2,0,43214,1,1,1,0,0,'','Kurzel - new cloth: no Kurzel''s Blouse Scrap, bank included');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=55677;
DELETE FROM `smart_scripts` WHERE `entryorguid`=55677 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`target_type`,`comment`) VALUES
(55677,0,0,1,62,0,100,0,13156,0,0,0,72,0,0,7,'Kurzel - On Gossip Option 0 Selected - Close Gossip'),
(55677,0,1,0,61,0,100,0,0,0,0,0,56,43214,1,7,'Kurzel - Linked - Add Item Kurzel''s Blouse Scrap');

-- ---------------------------------------------------------------------------------------------------------------
-- 7. The crystals of Mastery of the Crystals (12761)
-- ---------------------------------------------------------------------------------------------------------------
-- The three crystals of the quest appeared, but did nothing. The client data hold one spell of the same name for each of them:
-- Frozen Grip slows and roots, Violent Storm strikes with lightning, Unstable Energy burns. They stand still and never fight themselves.
-- Without the line about evading a crystal lost its spell as soon as the first wolvar beside it was dead.
-- A summoned crystal has no owner, so what it killed counted for nobody. The player who has set it up now does one point of damage to
-- everybody the crystal hits, with the helper spell that the client data hold for this purpose (94619). The wolvar then belong to this
-- player: kills count for the player and for the group nearby, once each, and the bodies can be looted. ESTIMATE: the way it is done.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (29125,29126,29127);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (29125,29126,29127);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`target_type`,`comment`) VALUES
(29125,0,0,1,54,0,100,0,    0,0,0,0,  8,    0,0, 0,1,'Crystal of the Frozen Grip - On Just Summoned - Set Reactstate Passive'),
(29125,0,1,2,61,0,100,0,    0,0,0,0, 21,    0,0, 0,1,'Crystal of the Frozen Grip - Linked - Disable Combat Movement'),
(29125,0,2,3,61,0,100,0,    0,0,0,0,117,    1,0, 0,1,'Crystal of the Frozen Grip - Linked - Disable Evade'),
(29125,0,3,0,61,0,100,0,    0,0,0,0, 11,53219,0, 0,1,'Crystal of the Frozen Grip - Linked - Cast ''Frozen Grip'''),
(29126,0,0,1,54,0,100,0,    0,0,0,0,  8,    0,0, 0,1,'Crystal of the Violent Storm - On Just Summoned - Set Reactstate Passive'),
(29126,0,1,2,61,0,100,0,    0,0,0,0, 21,    0,0, 0,1,'Crystal of the Violent Storm - Linked - Disable Combat Movement'),
(29126,0,2,3,61,0,100,0,    0,0,0,0,117,    1,0, 0,1,'Crystal of the Violent Storm - Linked - Disable Evade'),
(29126,0,3,0,61,0,100,0,    0,0,0,0, 11,53229,0, 0,1,'Crystal of the Violent Storm - Linked - Cast ''Violent Storm'''),
(29126,0,4,0,31,0,100,0,53250,0,0,0, 86,94619,2,23,7,'Crystal of the Violent Storm - On Target Hit by ''Violent Storm'' - Summoner Casts ''Get Tapped by Target (1 Damage Effect)'''),
(29127,0,0,1,54,0,100,0,    0,0,0,0,  8,    0,0, 0,1,'Crystal of Unstable Energy - On Just Summoned - Set Reactstate Passive'),
(29127,0,1,2,61,0,100,0,    0,0,0,0, 21,    0,0, 0,1,'Crystal of Unstable Energy - Linked - Disable Combat Movement'),
(29127,0,2,3,61,0,100,0,    0,0,0,0,117,    1,0, 0,1,'Crystal of Unstable Energy - Linked - Disable Evade'),
(29127,0,3,0,61,0,100,0,    0,0,0,0, 11,53247,0, 0,1,'Crystal of Unstable Energy - Linked - Cast ''Unstable Energy'''),
(29127,0,4,0,31,0,100,0,53235,0,0,0, 86,94619,2,23,7,'Crystal of Unstable Energy - On Target Hit by ''Unstable Energy'' - Summoner Casts ''Get Tapped by Target (1 Damage Effect)''');
