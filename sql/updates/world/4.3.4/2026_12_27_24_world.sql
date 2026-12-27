-- Utgarde Keep, Prince Keleseth: the emote of the skeletons when they rise again
DELETE FROM `creature_text` WHERE (`CreatureID`,`GroupID`,`ID`) IN ((23970,0,0));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(23970,0,0,'%s rises from the floor!',16,0,100,0,0,0,0,26607,0,'Vrykul Skeleton - EMOTE_RISE');

-- Utgarde Pinnacle, Skadi: the drake flew too slowly, the durations of the recorded paths give 20 yards per second on the long and 10 on the short ones
UPDATE `script_spline_chain_meta` SET `velocity`=20 WHERE `entry`=26893 AND `chainId` IN (1,4,5) AND `splineId`=0;
UPDATE `script_spline_chain_meta` SET `velocity`=10 WHERE `entry`=26893 AND `chainId` IN (2,3) AND `splineId`=0;

-- Utgarde Pinnacle, Skadi: third kill line
DELETE FROM `creature_text` WHERE (`CreatureID`,`GroupID`,`ID`) IN ((26693,1,2));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(26693,1,2,'Mjor na uul kval!',14,0,100,0,0,13503,0,31460,0,'skadi SAY_KILL_3');

-- The Oculus, Drakos: warning before the pull
DELETE FROM `creature_text` WHERE (`CreatureID`,`GroupID`,`ID`) IN ((27654,5,0));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(27654,5,0,'%s begins to cast Magic Pull!',41,0,100,0,0,0,0,27550,0,'drakos EMOTE_PULL');

-- The Oculus, Varos: the other lines for the captains and the two kill lines
DELETE FROM `creature_text` WHERE (`CreatureID`,`GroupID`,`ID`) IN ((27447,1,2),(27447,1,3),(27447,5,0),(27447,5,1));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(27447,1,2,'Take no prisoners! Attack!',14,0,0,0,0,13651,0,31815,0,'Varos Cloudstrider - SAY_CALL_CAPTAIN'),
(27447,1,3,'Strike now! Obliterate them!',14,0,0,0,0,13652,0,31816,0,'Varos Cloudstrider - SAY_CALL_CAPTAIN'),
(27447,5,0,'You were warned.',14,0,100,0,0,13653,0,31817,0,'Varos Cloudstrider - SAY_KILL'),
(27447,5,1,'The Oculus is ours!',14,0,100,0,0,13654,0,31818,0,'Varos Cloudstrider - SAY_KILL');

-- The Oculus, Image of Belgaristrasz after Urom: second line
DELETE FROM `creature_text` WHERE (`CreatureID`,`GroupID`,`ID`) IN ((28012,2,0));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(28012,2,0,'The full power of your drakes has been unlocked.  Use their power to defeat Eregos!',12,0,100,0,0,0,0,28135,0,'Image of Belgaristrasz - SAY_UROM_2');

-- The Oculus, Eregos: warning when he shifts into the Astral Plane
DELETE FROM `creature_text` WHERE (`CreatureID`,`GroupID`,`ID`) IN ((27656,6,0));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(27656,6,0,'Anomalies form as %s shifts into the Astral Plane!',41,0,100,0,0,0,0,31497,0,'Ley-Guardian Eregos - EMOTE_SHIELD');

-- Azjol-Nerub, Krik'thir: third kill line and the emote of the frenzy
DELETE FROM `creature_text` WHERE (`CreatureID`,`GroupID`,`ID`) IN ((28684,1,2),(28684,6,0));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(28684,1,2,'Hassh tak heeeek ta!',14,0,100,0,0,14076,0,32272,0,'krik thir SAY_SLAY_3'),
(28684,6,0,'%s goes into a frenzy!',41,0,100,0,0,0,0,38630,0,'krik thir EMOTE_FRENZY');

-- Ahn'kahet, Elder Nadox: the voice belongs to the line about the young, the emote of the guardian has none
UPDATE `creature_text` SET `Sound`=0 WHERE `CreatureID`=29309 AND `GroupID`=4 AND `ID`=0;

-- Ahn'kahet, Prince Taldaram: the first kill line had a voice but no text
UPDATE `creature_text` SET `Text`='Bin dorei am''ovel!', `BroadcastTextId`=31900 WHERE `CreatureID`=29308 AND `GroupID`=3 AND `ID`=0;

-- Ahn'kahet, Jedoga: every line has its own voice
UPDATE `creature_text` SET `Sound`=14344 WHERE `CreatureID`=29310 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `Sound`=14345 WHERE `CreatureID`=29310 AND `GroupID`=1 AND `ID`=1;
UPDATE `creature_text` SET `Sound`=14346 WHERE `CreatureID`=29310 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `Sound`=14347 WHERE `CreatureID`=29310 AND `GroupID`=2 AND `ID`=1;
UPDATE `creature_text` SET `Sound`=14348 WHERE `CreatureID`=29310 AND `GroupID`=3 AND `ID`=0;
UPDATE `creature_text` SET `Sound`=14349 WHERE `CreatureID`=29310 AND `GroupID`=3 AND `ID`=1;
UPDATE `creature_text` SET `Sound`=14351 WHERE `CreatureID`=29310 AND `GroupID`=4 AND `ID`=0;
UPDATE `creature_text` SET `Sound`=14354 WHERE `CreatureID`=29310 AND `GroupID`=5 AND `ID`=2;
UPDATE `creature_text` SET `Sound`=14355 WHERE `CreatureID`=29310 AND `GroupID`=5 AND `ID`=3;
UPDATE `creature_text` SET `Sound`=14356 WHERE `CreatureID`=29310 AND `GroupID`=5 AND `ID`=4;

-- Ahn'kahet, Jedoga: she floats at her place and does not walk around
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `guid`=131953 AND `id`=29310;

-- Ahn'kahet, Jedoga: the volunteers of the ring (start positions, the script sends them to the ring)
UPDATE `creature_template` SET `ScriptName`='npc_jedoga_twilight_volunteer' WHERE `entry`=30385;
-- Ahn'kahet, Jedoga: the line of the chosen volunteer
DELETE FROM `creature_text` WHERE (`CreatureID`,`GroupID`,`ID`) IN ((30385,0,0));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(30385,0,0,'I have been chosen!',14,0,100,0,0,0,0,31179,0,'Twilight Volunteer - SAY_CHOSEN');

DELETE FROM `creature_summon_groups` WHERE `summonerId`=29310 AND `summonerType`=0 AND `groupId`=1;
INSERT INTO `creature_summon_groups` (`summonerId`,`summonerType`,`groupId`,`entry`,`position_x`,`position_y`,`position_z`,`orientation`,`summonType`,`summonTime`) VALUES
(29310,0,1,30385,408.33,-705.28,-15.9,3.142,8,0),
(29310,0,1,30385,407.20,-696.33,-15.9,3.393,8,0),
(29310,0,1,30385,403.88,-687.94,-15.9,3.644,8,0),
(29310,0,1,30385,398.57,-680.64,-15.9,3.896,8,0),
(29310,0,1,30385,391.62,-674.88,-15.9,4.147,8,0),
(29310,0,1,30385,383.45,-671.04,-15.9,4.398,8,0),
(29310,0,1,30385,374.59,-669.35,-15.9,4.650,8,0),
(29310,0,1,30385,367.46,-679.74,-15.9,4.901,8,0),
(29310,0,1,30385,361.26,-681.75,-15.9,5.152,8,0),
(29310,0,1,30385,355.76,-685.25,-15.9,5.404,8,0),
(29310,0,1,30385,351.30,-690.00,-15.9,5.655,8,0),
(29310,0,1,30385,348.16,-695.71,-15.9,5.906,8,0),
(29310,0,1,30385,346.54,-702.02,-15.9,6.158,8,0),
(29310,0,1,30385,336.61,-709.79,-15.9,0.126,8,0),
(29310,0,1,30385,338.86,-718.53,-15.9,0.377,8,0),
(29310,0,1,30385,343.21,-726.44,-15.9,0.628,8,0),
(29310,0,1,30385,349.38,-733.02,-15.9,0.880,8,0),
(29310,0,1,30385,357.00,-737.85,-15.9,1.131,8,0),
(29310,0,1,30385,365.58,-740.64,-15.9,1.382,8,0),
(29310,0,1,30385,374.59,-741.21,-15.9,1.634,8,0),
(29310,0,1,30385,383.45,-739.52,-15.9,1.885,8,0),
(29310,0,1,30385,391.62,-735.68,-15.9,2.136,8,0),
(29310,0,1,30385,398.57,-729.92,-15.9,2.388,8,0),
(29310,0,1,30385,403.88,-722.62,-15.9,2.639,8,0),
(29310,0,1,30385,407.20,-714.23,-15.9,2.890,8,0);

-- Ahn'kahet, Herald Volazj: every line in the old language is followed by a whisper with its meaning (group + 6)
DELETE FROM `creature_text` WHERE `CreatureID`=29311;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(29311,0,0,'Shgla''yos plahf mh''naus.',14,0,100,0,0,14043,0,32596,0,'Herald Volazj - SAY_AGGRO'),
(29311,1,0,'Ywaq puul skshgn: on''ma yeh''glu zuq.',14,0,100,0,0,14045,0,32600,0,'Herald Volazj - SAY_SLAY_1'),
(29311,2,0,'Ywaq ma phgwa''cul hnakf.',14,0,100,0,0,14046,0,32598,0,'Herald Volazj - SAY_SLAY_2'),
(29311,3,0,'Ywaq maq oou; ywaq maq ssaggh. Ywaq ma shg''fhn.',14,0,100,0,0,14047,0,32602,0,'Herald Volazj - SAY_SLAY_3'),
(29311,4,0,'Iilth vwah, uhn''agth fhssh za.',14,0,100,0,0,14048,0,32601,0,'Herald Volazj - SAY_DEATH'),
(29311,5,0,'Gul''kafh an''shel. Yoq''al shn ky ywaq nuul.',14,0,100,0,0,14044,0,32603,0,'Herald Volazj - SAY_PHASE'),
(29311,6,0,'They who dine on lost souls know only hunger.',15,0,100,0,0,0,0,32597,0,'Herald Volazj - WHISPER_AGGRO'),
(29311,7,0,'They drink your fear: it is the blood of life.',15,0,100,0,0,0,0,32607,0,'Herald Volazj - WHISPER_SLAY_1'),
(29311,8,0,'They are the whisper on the shivering wind.',15,0,100,0,0,0,0,32605,0,'Herald Volazj - WHISPER_SLAY_2'),
(29311,9,0,'They do not die; they do not live. They are outside the cycle.',15,0,100,0,0,0,0,32609,0,'Herald Volazj - WHISPER_SLAY_3'),
(29311,10,0,'Where one falls, many shall take its place.',15,0,100,0,0,0,0,32608,0,'Herald Volazj - WHISPER_DEATH'),
(29311,11,0,'Gaze into the void. It is the perpetuity in which they dwell.',15,0,100,0,0,0,0,32604,0,'Herald Volazj - WHISPER_PHASE');
