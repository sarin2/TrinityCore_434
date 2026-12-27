-- bl_w10: Drak'Tharon Keep, The Violet Hold, Gundrak, Halls of Stone, Halls of Lightning, The Culling of Stratholme

-- King Dred announces his slashes with an emote
DELETE FROM `creature_text` WHERE `CreatureID` = 27483 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(27483, 0, 0, '%s raises his talons menacingly!', 41, 0, 100, 0, 0, 0, 0, 26745, 0, 'King Dred - EMOTE_RAISES_TALONS');

-- The flesh model of Tharon'ja had no combat reach: his channel Return Flesh (range 0) then loses all targets at once. ESTIMATE: the values of his other model
UPDATE `creature_model_info` SET `BoundingRadius` = 3, `CombatReach` = 3 WHERE `DisplayID` = 27073;

-- Sjonnir: one kill line was silent, frenzy emote
UPDATE `creature_text` SET `Type` = 14, `Sound` = 14181 WHERE `CreatureID` = 27978 AND `GroupID` = 1 AND `ID` = 2;
DELETE FROM `creature_text` WHERE `CreatureID` = 27978 AND `GroupID` = 3;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(27978, 3, 0, '%s goes into a frenzy!', 16, 0, 100, 0, 0, 0, 0, 38630, 0, 'Sjonnir - EMOTE_FRENZY');

-- Culling of Stratholme: the last point of these paths was there twice, the engine refuses such a path and nobody walked
-- (Uther, the infinite dragonkin of the town hall, Epoch, three citizens of the crate scenes)
DELETE FROM `script_spline_chain_waypoints` WHERE `entry` = 26528 AND `chainId` = 1 AND `splineId` = 0 AND `wpId` = 9;
DELETE FROM `script_spline_chain_waypoints` WHERE `entry` = 26532 AND `chainId` = 1 AND `splineId` = 0 AND `wpId` = 5;
DELETE FROM `script_spline_chain_waypoints` WHERE `entry` = 27742 AND `chainId` IN (1, 3, 4, 5, 6, 7, 8, 9, 11, 12) AND `splineId` = 0 AND `wpId` = 4;
DELETE FROM `script_spline_chain_waypoints` WHERE `entry` = 27742 AND `chainId` IN (2, 10) AND `splineId` = 0 AND `wpId` = 5;
DELETE FROM `script_spline_chain_waypoints` WHERE `entry` IN (27885, 27891, 27892) AND `chainId` = 1 AND `splineId` = 0 AND `wpId` = 5;

-- Arthas has three lines for a killed enemy, each with its voice
DELETE FROM `creature_text` WHERE `CreatureID` = 26499 AND `GroupID` = 39;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(26499, 39, 0, 'I can''t afford to spare you.', 12, 0, 100, 0, 0, 14323, 0, 31355, 0, 'Arthas - LINE_SLAY'),
(26499, 39, 1, 'Mal''Ganis will pay for this.', 12, 0, 100, 0, 0, 14322, 0, 31354, 0, 'Arthas - LINE_SLAY'),
(26499, 39, 2, 'One less obstacle to deal with.', 12, 0, 100, 0, 0, 14324, 0, 31356, 0, 'Arthas - LINE_SLAY');

-- He calls for help at 50 and 20 percent health and has a last line
DELETE FROM `creature_text` WHERE `CreatureID` = 26499 AND `GroupID` IN (41, 42, 43);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(26499, 41, 0, 'Protect your prince, soldiers of Lordaeron! I am in need of aid!', 12, 0, 100, 0, 0, 14320, 0, 31352, 0, 'Arthas - LINE_HEALTH_50'),
(26499, 42, 0, 'I am being overwhelmed! Assist me!', 12, 0, 100, 0, 0, 14321, 0, 31353, 0, 'Arthas - LINE_HEALTH_20'),
(26499, 43, 0, 'Agh! Damn you, Mal''Ganis! Father... Jaina... I have failed Lordaeron....', 12, 0, 100, 0, 0, 14325, 0, 31351, 0, 'Arthas - LINE_DEATH');

-- The Guardian of Time thanks his rescuers
DELETE FROM `creature_text` WHERE `CreatureID` = 32281 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(32281, 0, 0, 'You have my thanks for saving my existence in this timeline. Now I must report back to my superiors. They must know immediately of what I just experienced.', 12, 0, 100, 0, 0, 0, 0, 32645, 0, 'Guardian of Time - SAY_THANKS');

-- Violet Hold: the lines of the portal guardians, the squads and the other attackers (client texts, groups by event)
DELETE FROM `creature_text` WHERE `CreatureID` IN (30660, 30695, 30666, 30667, 30668, 32191, 30661, 30961, 30664, 30963, 30662, 30962, 30663, 30918);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(30660, 0, 0, 'The portal has stabilized! Attack!', 14, 0, 100, 0, 0, 0, 0, 31524, 0, 'Portal Guardian - SAY_ARRIVAL'),
(30660, 0, 1, 'The way into Dalaran has been opened!', 14, 0, 100, 0, 0, 0, 0, 31657, 0, 'Portal Guardian - SAY_ARRIVAL'),
(30660, 0, 2, 'The destruction of Dalaran is inevitable!', 14, 0, 100, 0, 0, 0, 0, 31658, 0, 'Portal Guardian - SAY_ARRIVAL'),
(30660, 1, 0, 'You shall not disrupt this portal!', 14, 0, 100, 0, 0, 0, 0, 31526, 0, 'Portal Guardian - SAY_AGGRO'),
(30660, 1, 1, 'I will defend this portal with my life!', 14, 0, 100, 0, 0, 0, 0, 31652, 0, 'Portal Guardian - SAY_AGGRO'),
(30660, 1, 2, 'Your pathetic defense ends here!', 14, 0, 100, 0, 0, 0, 0, 31653, 0, 'Portal Guardian - SAY_AGGRO'),
(30660, 2, 0, 'Such a meaningless death!', 14, 0, 100, 0, 0, 0, 0, 31527, 0, 'Portal Guardian - SAY_SLAY'),
(30660, 2, 1, 'Your efforts were misguided!', 14, 0, 100, 0, 0, 0, 0, 31656, 0, 'Portal Guardian - SAY_SLAY'),
(30660, 3, 0, 'Why do you defend the Kirin Tor...', 14, 0, 100, 0, 0, 0, 0, 31525, 0, 'Portal Guardian - SAY_DEATH'),
(30660, 3, 1, 'More portals will take this one''s place!', 14, 0, 100, 0, 0, 0, 0, 31654, 0, 'Portal Guardian - SAY_DEATH'),
(30660, 3, 2, 'My death will not stop this invasion!', 14, 0, 100, 0, 0, 0, 0, 31655, 0, 'Portal Guardian - SAY_DEATH'),
(30695, 0, 0, 'The portal has stabilized! Attack!', 14, 0, 100, 0, 0, 0, 0, 31524, 0, 'Portal Keeper - SAY_ARRIVAL'),
(30695, 0, 1, 'The way into Dalaran has been opened!', 14, 0, 100, 0, 0, 0, 0, 31657, 0, 'Portal Keeper - SAY_ARRIVAL'),
(30695, 0, 2, 'The destruction of Dalaran is inevitable!', 14, 0, 100, 0, 0, 0, 0, 31658, 0, 'Portal Keeper - SAY_ARRIVAL'),
(30695, 1, 0, 'You shall not disrupt this portal!', 14, 0, 100, 0, 0, 0, 0, 31526, 0, 'Portal Keeper - SAY_AGGRO'),
(30695, 1, 1, 'I will defend this portal with my life!', 14, 0, 100, 0, 0, 0, 0, 31652, 0, 'Portal Keeper - SAY_AGGRO'),
(30695, 1, 2, 'Your pathetic defense ends here!', 14, 0, 100, 0, 0, 0, 0, 31653, 0, 'Portal Keeper - SAY_AGGRO'),
(30695, 2, 0, 'Such a meaningless death!', 14, 0, 100, 0, 0, 0, 0, 31527, 0, 'Portal Keeper - SAY_SLAY'),
(30695, 2, 1, 'Your efforts were misguided!', 14, 0, 100, 0, 0, 0, 0, 31656, 0, 'Portal Keeper - SAY_SLAY'),
(30695, 3, 0, 'Why do you defend the Kirin Tor...', 14, 0, 100, 0, 0, 0, 0, 31525, 0, 'Portal Keeper - SAY_DEATH'),
(30695, 3, 1, 'More portals will take this one''s place!', 14, 0, 100, 0, 0, 0, 0, 31654, 0, 'Portal Keeper - SAY_DEATH'),
(30695, 3, 2, 'My death will not stop this invasion!', 14, 0, 100, 0, 0, 0, 0, 31655, 0, 'Portal Keeper - SAY_DEATH'),
(30666, 0, 0, 'For the Spellweaver!', 12, 0, 100, 0, 0, 0, 0, 31535, 0, 'Azure Captain - SAY_TRASH_AGGRO'),
(30666, 0, 1, 'Dalaran must fall!', 12, 0, 100, 0, 0, 0, 0, 31646, 0, 'Azure Captain - SAY_TRASH_AGGRO'),
(30666, 0, 2, 'Destroy all who stand against us!', 12, 0, 100, 0, 0, 0, 0, 31647, 0, 'Azure Captain - SAY_TRASH_AGGRO'),
(30666, 0, 3, 'The Kirin Tor must be stopped!', 12, 0, 100, 0, 0, 0, 0, 31648, 0, 'Azure Captain - SAY_TRASH_AGGRO'),
(30666, 1, 0, 'Your efforts have been in vain!', 12, 0, 100, 0, 0, 0, 0, 31537, 0, 'Azure Captain - SAY_TRASH_SLAY'),
(30666, 1, 1, 'Dalaran will burn!', 12, 0, 100, 0, 0, 0, 0, 31651, 0, 'Azure Captain - SAY_TRASH_SLAY'),
(30666, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Captain - SAY_TRASH_DEATH'),
(30666, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Captain - SAY_TRASH_DEATH'),
(30666, 2, 2, 'You cannot stop us all!', 12, 0, 100, 0, 0, 0, 0, 31650, 0, 'Azure Captain - SAY_TRASH_DEATH'),
(30666, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Captain - SAY_TRASH_DOOR_DESTROYED'),
(30667, 0, 0, 'For the Spellweaver!', 12, 0, 100, 0, 0, 0, 0, 31535, 0, 'Azure Sorceror - SAY_TRASH_AGGRO'),
(30667, 0, 1, 'Dalaran must fall!', 12, 0, 100, 0, 0, 0, 0, 31646, 0, 'Azure Sorceror - SAY_TRASH_AGGRO'),
(30667, 0, 2, 'Destroy all who stand against us!', 12, 0, 100, 0, 0, 0, 0, 31647, 0, 'Azure Sorceror - SAY_TRASH_AGGRO'),
(30667, 0, 3, 'The Kirin Tor must be stopped!', 12, 0, 100, 0, 0, 0, 0, 31648, 0, 'Azure Sorceror - SAY_TRASH_AGGRO'),
(30667, 1, 0, 'Your efforts have been in vain!', 12, 0, 100, 0, 0, 0, 0, 31537, 0, 'Azure Sorceror - SAY_TRASH_SLAY'),
(30667, 1, 1, 'Dalaran will burn!', 12, 0, 100, 0, 0, 0, 0, 31651, 0, 'Azure Sorceror - SAY_TRASH_SLAY'),
(30667, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Sorceror - SAY_TRASH_DEATH'),
(30667, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Sorceror - SAY_TRASH_DEATH'),
(30667, 2, 2, 'You cannot stop us all!', 12, 0, 100, 0, 0, 0, 0, 31650, 0, 'Azure Sorceror - SAY_TRASH_DEATH'),
(30667, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Sorceror - SAY_TRASH_DOOR_DESTROYED'),
(30668, 0, 0, 'For the Spellweaver!', 12, 0, 100, 0, 0, 0, 0, 31535, 0, 'Azure Raider - SAY_TRASH_AGGRO'),
(30668, 0, 1, 'Dalaran must fall!', 12, 0, 100, 0, 0, 0, 0, 31646, 0, 'Azure Raider - SAY_TRASH_AGGRO'),
(30668, 0, 2, 'Destroy all who stand against us!', 12, 0, 100, 0, 0, 0, 0, 31647, 0, 'Azure Raider - SAY_TRASH_AGGRO'),
(30668, 0, 3, 'The Kirin Tor must be stopped!', 12, 0, 100, 0, 0, 0, 0, 31648, 0, 'Azure Raider - SAY_TRASH_AGGRO'),
(30668, 1, 0, 'Your efforts have been in vain!', 12, 0, 100, 0, 0, 0, 0, 31537, 0, 'Azure Raider - SAY_TRASH_SLAY'),
(30668, 1, 1, 'Dalaran will burn!', 12, 0, 100, 0, 0, 0, 0, 31651, 0, 'Azure Raider - SAY_TRASH_SLAY'),
(30668, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Raider - SAY_TRASH_DEATH'),
(30668, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Raider - SAY_TRASH_DEATH'),
(30668, 2, 2, 'You cannot stop us all!', 12, 0, 100, 0, 0, 0, 0, 31650, 0, 'Azure Raider - SAY_TRASH_DEATH'),
(30668, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Raider - SAY_TRASH_DOOR_DESTROYED'),
(32191, 0, 0, 'For the Spellweaver!', 12, 0, 100, 0, 0, 0, 0, 31535, 0, 'Azure Stalker - SAY_TRASH_AGGRO'),
(32191, 0, 1, 'Dalaran must fall!', 12, 0, 100, 0, 0, 0, 0, 31646, 0, 'Azure Stalker - SAY_TRASH_AGGRO'),
(32191, 0, 2, 'Destroy all who stand against us!', 12, 0, 100, 0, 0, 0, 0, 31647, 0, 'Azure Stalker - SAY_TRASH_AGGRO'),
(32191, 0, 3, 'The Kirin Tor must be stopped!', 12, 0, 100, 0, 0, 0, 0, 31648, 0, 'Azure Stalker - SAY_TRASH_AGGRO'),
(32191, 1, 0, 'Your efforts have been in vain!', 12, 0, 100, 0, 0, 0, 0, 31537, 0, 'Azure Stalker - SAY_TRASH_SLAY'),
(32191, 1, 1, 'Dalaran will burn!', 12, 0, 100, 0, 0, 0, 0, 31651, 0, 'Azure Stalker - SAY_TRASH_SLAY'),
(32191, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Stalker - SAY_TRASH_DEATH'),
(32191, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Stalker - SAY_TRASH_DEATH'),
(32191, 2, 2, 'You cannot stop us all!', 12, 0, 100, 0, 0, 0, 0, 31650, 0, 'Azure Stalker - SAY_TRASH_DEATH'),
(32191, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Stalker - SAY_TRASH_DOOR_DESTROYED'),
(30661, 0, 0, 'For the Spellweaver!', 12, 0, 100, 0, 0, 0, 0, 31535, 0, 'Azure Invader - SAY_TRASH_AGGRO'),
(30661, 0, 1, 'Dalaran must fall!', 12, 0, 100, 0, 0, 0, 0, 31646, 0, 'Azure Invader - SAY_TRASH_AGGRO'),
(30661, 0, 2, 'Destroy all who stand against us!', 12, 0, 100, 0, 0, 0, 0, 31647, 0, 'Azure Invader - SAY_TRASH_AGGRO'),
(30661, 0, 3, 'The Kirin Tor must be stopped!', 12, 0, 100, 0, 0, 0, 0, 31648, 0, 'Azure Invader - SAY_TRASH_AGGRO'),
(30661, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Invader - SAY_TRASH_DEATH'),
(30661, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Invader - SAY_TRASH_DEATH'),
(30661, 2, 2, 'You cannot stop us all!', 12, 0, 100, 0, 0, 0, 0, 31650, 0, 'Azure Invader - SAY_TRASH_DEATH'),
(30661, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Invader - SAY_TRASH_DOOR_DESTROYED'),
(30961, 0, 0, 'For the Spellweaver!', 12, 0, 100, 0, 0, 0, 0, 31535, 0, 'Azure Invader - SAY_TRASH_AGGRO'),
(30961, 0, 1, 'Dalaran must fall!', 12, 0, 100, 0, 0, 0, 0, 31646, 0, 'Azure Invader - SAY_TRASH_AGGRO'),
(30961, 0, 2, 'Destroy all who stand against us!', 12, 0, 100, 0, 0, 0, 0, 31647, 0, 'Azure Invader - SAY_TRASH_AGGRO'),
(30961, 0, 3, 'The Kirin Tor must be stopped!', 12, 0, 100, 0, 0, 0, 0, 31648, 0, 'Azure Invader - SAY_TRASH_AGGRO'),
(30961, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Invader - SAY_TRASH_DEATH'),
(30961, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Invader - SAY_TRASH_DEATH'),
(30961, 2, 2, 'You cannot stop us all!', 12, 0, 100, 0, 0, 0, 0, 31650, 0, 'Azure Invader - SAY_TRASH_DEATH'),
(30961, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Invader - SAY_TRASH_DOOR_DESTROYED'),
(30664, 0, 0, 'For the Spellweaver!', 12, 0, 100, 0, 0, 0, 0, 31535, 0, 'Azure Mage Slayer - SAY_TRASH_AGGRO'),
(30664, 0, 1, 'Dalaran must fall!', 12, 0, 100, 0, 0, 0, 0, 31646, 0, 'Azure Mage Slayer - SAY_TRASH_AGGRO'),
(30664, 0, 2, 'Destroy all who stand against us!', 12, 0, 100, 0, 0, 0, 0, 31647, 0, 'Azure Mage Slayer - SAY_TRASH_AGGRO'),
(30664, 0, 3, 'The Kirin Tor must be stopped!', 12, 0, 100, 0, 0, 0, 0, 31648, 0, 'Azure Mage Slayer - SAY_TRASH_AGGRO'),
(30664, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Mage Slayer - SAY_TRASH_DEATH'),
(30664, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Mage Slayer - SAY_TRASH_DEATH'),
(30664, 2, 2, 'You cannot stop us all!', 12, 0, 100, 0, 0, 0, 0, 31650, 0, 'Azure Mage Slayer - SAY_TRASH_DEATH'),
(30664, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Mage Slayer - SAY_TRASH_DOOR_DESTROYED'),
(30963, 0, 0, 'For the Spellweaver!', 12, 0, 100, 0, 0, 0, 0, 31535, 0, 'Azure Mage Slayer - SAY_TRASH_AGGRO'),
(30963, 0, 1, 'Dalaran must fall!', 12, 0, 100, 0, 0, 0, 0, 31646, 0, 'Azure Mage Slayer - SAY_TRASH_AGGRO'),
(30963, 0, 2, 'Destroy all who stand against us!', 12, 0, 100, 0, 0, 0, 0, 31647, 0, 'Azure Mage Slayer - SAY_TRASH_AGGRO'),
(30963, 0, 3, 'The Kirin Tor must be stopped!', 12, 0, 100, 0, 0, 0, 0, 31648, 0, 'Azure Mage Slayer - SAY_TRASH_AGGRO'),
(30963, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Mage Slayer - SAY_TRASH_DEATH'),
(30963, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Mage Slayer - SAY_TRASH_DEATH'),
(30963, 2, 2, 'You cannot stop us all!', 12, 0, 100, 0, 0, 0, 0, 31650, 0, 'Azure Mage Slayer - SAY_TRASH_DEATH'),
(30963, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Mage Slayer - SAY_TRASH_DOOR_DESTROYED'),
(30662, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Spellbreaker - SAY_TRASH_DEATH'),
(30662, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Spellbreaker - SAY_TRASH_DEATH'),
(30662, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Spellbreaker - SAY_TRASH_DOOR_DESTROYED'),
(30962, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Spellbreaker - SAY_TRASH_DEATH'),
(30962, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Spellbreaker - SAY_TRASH_DEATH'),
(30962, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Spellbreaker - SAY_TRASH_DOOR_DESTROYED'),
(30663, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Binder - SAY_TRASH_DEATH'),
(30663, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Binder - SAY_TRASH_DEATH'),
(30663, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Binder - SAY_TRASH_DOOR_DESTROYED'),
(30918, 2, 0, 'The Nexus War will not be stopped!', 12, 0, 100, 0, 0, 0, 0, 31536, 0, 'Azure Binder - SAY_TRASH_DEATH'),
(30918, 2, 1, 'Magic must be... contained...', 12, 0, 100, 0, 0, 0, 0, 31649, 0, 'Azure Binder - SAY_TRASH_DEATH'),
(30918, 3, 0, 'We''ve broken through the prison gate! The way into Dalaran is clear! Now we finally put an end to the Nexus War!', 14, 0, 100, 0, 0, 0, 0, 31692, 0, 'Azure Binder - SAY_TRASH_DOOR_DESTROYED');

-- they speak on arrival, sometimes at the pull, when they kill a player and at their death
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (30660, 30695) AND `id` BETWEEN 10 AND 13;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(30660, 0, 10, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Portal Guardian - Just Summoned - Say Line 0'),
(30660, 0, 11, 0, 4, 0, 65, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Portal Guardian - On Aggro - Say Line 1'),
(30660, 0, 12, 0, 5, 0, 100, 0, 0, 0, 1, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Portal Guardian - On Killed Player - Say Line 2'),
(30660, 0, 13, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Portal Guardian - On Just Died - Say Line 3'),
(30695, 0, 10, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Portal Keeper - Just Summoned - Say Line 0'),
(30695, 0, 11, 0, 4, 0, 65, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Portal Keeper - On Aggro - Say Line 1'),
(30695, 0, 12, 0, 5, 0, 100, 0, 0, 0, 1, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Portal Keeper - On Killed Player - Say Line 2'),
(30695, 0, 13, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Portal Keeper - On Just Died - Say Line 3');
