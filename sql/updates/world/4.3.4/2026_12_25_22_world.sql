-- Vashj'ir, Shimmering Expanse (area 5144): quest givers in story phases, spawns, quest order and objectives of both factions
-- Positions: quest_poi, neighbouring spawns, public map pins (web pin); heights from the server maps. Everything else is marked as estimate

-- Phases. The three visions of the Battlemaiden (auras 73974, 77565, 78264) hide the present
DELETE FROM `phase_area` WHERE `AreaId`=5144 AND `PhaseId` IN (169,123,124,125,126,127,180,182,183,184,185,186,187,188,189,190,191,192,209,223,230,231,233,234,235,240,269,273,290,295,303,307,308);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(5144,169,'Shimmering Expanse - Default phase'),
(5144,123,'Shimmering Expanse - Engineer Hexascrub on Biel''aran Ridge'),
(5144,124,'Shimmering Expanse - Jorlan Trueblade on Biel''aran Ridge'),
(5144,125,'Shimmering Expanse - Alliance rescue balloon'),
(5144,126,'Shimmering Expanse - Captain Taylor aboard Voldrin''s Hold'),
(5144,127,'Shimmering Expanse - Horde captives inside Nespirah'),
(5144,180,'Shimmering Expanse - Earthmender Duarn inside Nespirah'),
(5144,182,'Shimmering Expanse - Alliance captives inside Nespirah'),
(5144,183,'Shimmering Expanse - Captain Taylor in the Tranquil Wash'),
(5144,184,'Shimmering Expanse - Admiral Dvorek in the Tranquil Wash'),
(5144,185,'Shimmering Expanse - Wavespeaker Valoren in the Tranquil Wash'),
(5144,186,'Shimmering Expanse - Levia Dreamwaker in the Tranquil Wash'),
(5144,187,'Shimmering Expanse - Alliance forward post'),
(5144,188,'Shimmering Expanse - Wavespeaker Valoren at the scene of battle'),
(5144,189,'Shimmering Expanse - Alliance on Nar''shola Terrace'),
(5144,190,'Shimmering Expanse - Wavespeaker Valoren in the northwest of the terrace'),
(5144,191,'Shimmering Expanse - Injured Alliance volunteers'),
(5144,192,'Shimmering Expanse - Alliance forward post after the attack'),
(5144,209,'Shimmering Expanse - Legionnaire Nazgrim in Legion''s Rest'),
(5144,223,'Shimmering Expanse - Captain Vilethorn in Legion''s Rest'),
(5144,230,'Shimmering Expanse - Wavespeaker Tulra in Legion''s Rest'),
(5144,231,'Shimmering Expanse - Elendri Goldenbrow in Legion''s Rest'),
(5144,233,'Shimmering Expanse - Horde forward post'),
(5144,234,'Shimmering Expanse - Wavespeaker Tulra at the scene of battle'),
(5144,235,'Shimmering Expanse - Horde on Nar''shola Terrace'),
(5144,240,'Shimmering Expanse - Wavespeaker Tulra in the northwest of the terrace'),
(5144,269,'Shimmering Expanse - Injured Horde volunteers'),
(5144,273,'Shimmering Expanse - Horde forward post after the attack'),
(5144,290,'Shimmering Expanse - Fiasco Sizzlegrin on Biel''aran Ridge'),
(5144,295,'Shimmering Expanse - Blood Guard Toldrek on Biel''aran Ridge'),
(5144,303,'Shimmering Expanse - Horde rescue balloon'),
(5144,307,'Shimmering Expanse - Legionnaire Nazgrim aboard the Stygian Bounty'),
(5144,308,'Shimmering Expanse - Assault on Nar''shola Terrace');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=5144 AND `SourceGroup` IN (169,123,124,125,126,127,180,182,183,184,185,186,187,188,189,190,191,192,209,223,230,231,233,234,235,240,269,273,290,295,303,307,308);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,169,5144,0,0,1,0,73974,2,0,1,0,0,'','Shimmering Expanse - Default phase if the player is not in a vision of the Battlemaiden'),
(26,169,5144,0,0,1,0,77565,2,0,1,0,0,'','Shimmering Expanse - Default phase if the player is not in a vision of the Battlemaiden'),
(26,169,5144,0,0,1,0,78264,2,0,1,0,0,'','Shimmering Expanse - Default phase if the player is not in a vision of the Battlemaiden'),
(26,123,5144,0,0,47,0,25893,74,0,0,0,0,'','Engineer Hexascrub on Biel''aran Ridge if quest 25893 is taken or rewarded'),
(26,123,5144,0,0,47,0,25898,64,0,1,0,0,'','Engineer Hexascrub on Biel''aran Ridge if quest 25898 is not rewarded'),
(26,123,5144,0,0,1,0,73974,2,0,1,0,0,'','Engineer Hexascrub on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,123,5144,0,0,1,0,77565,2,0,1,0,0,'','Engineer Hexascrub on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,123,5144,0,0,1,0,78264,2,0,1,0,0,'','Engineer Hexascrub on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,124,5144,0,0,47,0,25893,64,0,0,0,0,'','Jorlan Trueblade on Biel''aran Ridge if quest 25893 is rewarded'),
(26,124,5144,0,0,47,0,25898,74,0,1,0,0,'','Jorlan Trueblade on Biel''aran Ridge if quest 25898 is not taken or rewarded'),
(26,124,5144,0,0,1,0,73974,2,0,1,0,0,'','Jorlan Trueblade on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,124,5144,0,0,1,0,77565,2,0,1,0,0,'','Jorlan Trueblade on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,124,5144,0,0,1,0,78264,2,0,1,0,0,'','Jorlan Trueblade on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,125,5144,0,0,47,0,25898,74,0,0,0,0,'','Alliance rescue balloon if quest 25898 is taken or rewarded'),
(26,125,5144,0,0,47,0,25911,64,0,1,0,0,'','Alliance rescue balloon if quest 25911 is not rewarded'),
(26,125,5144,0,0,1,0,73974,2,0,1,0,0,'','Alliance rescue balloon if the player is not in a vision of the Battlemaiden'),
(26,125,5144,0,0,1,0,77565,2,0,1,0,0,'','Alliance rescue balloon if the player is not in a vision of the Battlemaiden'),
(26,125,5144,0,0,1,0,78264,2,0,1,0,0,'','Alliance rescue balloon if the player is not in a vision of the Battlemaiden'),
(26,126,5144,0,0,47,0,25626,64,0,0,0,0,'','Captain Taylor aboard Voldrin''s Hold if quest 25626 is rewarded'),
(26,126,5144,0,0,1,0,73974,2,0,1,0,0,'','Captain Taylor aboard Voldrin''s Hold if the player is not in a vision of the Battlemaiden'),
(26,126,5144,0,0,1,0,77565,2,0,1,0,0,'','Captain Taylor aboard Voldrin''s Hold if the player is not in a vision of the Battlemaiden'),
(26,126,5144,0,0,1,0,78264,2,0,1,0,0,'','Captain Taylor aboard Voldrin''s Hold if the player is not in a vision of the Battlemaiden'),
(26,127,5144,0,0,47,0,25991,74,0,0,0,0,'','Horde captives inside Nespirah if quest 25991 is taken or rewarded'),
(26,127,5144,0,0,47,0,25996,64,0,1,0,0,'','Horde captives inside Nespirah if quest 25996 is not rewarded'),
(26,127,5144,0,0,1,0,73974,2,0,1,0,0,'','Horde captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,127,5144,0,0,1,0,77565,2,0,1,0,0,'','Horde captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,127,5144,0,0,1,0,78264,2,0,1,0,0,'','Horde captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,127,5144,0,1,47,0,25992,10,0,0,0,0,'','Horde captives inside Nespirah if quest 25992 is taken'),
(26,127,5144,0,1,1,0,73974,2,0,1,0,0,'','Horde captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,127,5144,0,1,1,0,77565,2,0,1,0,0,'','Horde captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,127,5144,0,1,1,0,78264,2,0,1,0,0,'','Horde captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,127,5144,0,2,47,0,25994,10,0,0,0,0,'','Horde captives inside Nespirah if quest 25994 is taken'),
(26,127,5144,0,2,1,0,73974,2,0,1,0,0,'','Horde captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,127,5144,0,2,1,0,77565,2,0,1,0,0,'','Horde captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,127,5144,0,2,1,0,78264,2,0,1,0,0,'','Horde captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,180,5144,0,0,47,0,25890,74,0,0,0,0,'','Earthmender Duarn inside Nespirah if quest 25890 is taken or rewarded'),
(26,180,5144,0,0,47,0,25922,64,0,1,0,0,'','Earthmender Duarn inside Nespirah if quest 25922 is not rewarded'),
(26,180,5144,0,0,47,0,25996,64,0,1,0,0,'','Earthmender Duarn inside Nespirah if quest 25996 is not rewarded'),
(26,180,5144,0,0,1,0,73974,2,0,1,0,0,'','Earthmender Duarn inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,180,5144,0,0,1,0,77565,2,0,1,0,0,'','Earthmender Duarn inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,180,5144,0,0,1,0,78264,2,0,1,0,0,'','Earthmender Duarn inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,182,5144,0,0,47,0,25917,74,0,0,0,0,'','Alliance captives inside Nespirah if quest 25917 is taken or rewarded'),
(26,182,5144,0,0,47,0,25922,64,0,1,0,0,'','Alliance captives inside Nespirah if quest 25922 is not rewarded'),
(26,182,5144,0,0,1,0,73974,2,0,1,0,0,'','Alliance captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,182,5144,0,0,1,0,77565,2,0,1,0,0,'','Alliance captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,182,5144,0,0,1,0,78264,2,0,1,0,0,'','Alliance captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,182,5144,0,1,47,0,25918,10,0,0,0,0,'','Alliance captives inside Nespirah if quest 25918 is taken'),
(26,182,5144,0,1,1,0,73974,2,0,1,0,0,'','Alliance captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,182,5144,0,1,1,0,77565,2,0,1,0,0,'','Alliance captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,182,5144,0,1,1,0,78264,2,0,1,0,0,'','Alliance captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,182,5144,0,2,47,0,25920,10,0,0,0,0,'','Alliance captives inside Nespirah if quest 25920 is taken'),
(26,182,5144,0,2,1,0,73974,2,0,1,0,0,'','Alliance captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,182,5144,0,2,1,0,77565,2,0,1,0,0,'','Alliance captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,182,5144,0,2,1,0,78264,2,0,1,0,0,'','Alliance captives inside Nespirah if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,0,47,0,25922,74,0,0,0,0,'','Captain Taylor in the Tranquil Wash if quest 25922 is taken or rewarded'),
(26,183,5144,0,0,47,0,25747,64,0,1,0,0,'','Captain Taylor in the Tranquil Wash if quest 25747 is not rewarded'),
(26,183,5144,0,0,1,0,73974,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,0,1,0,77565,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,0,1,0,78264,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,1,47,0,25755,64,0,0,0,0,'','Captain Taylor in the Tranquil Wash if quest 25755 is rewarded'),
(26,183,5144,0,1,47,0,25626,64,0,1,0,0,'','Captain Taylor in the Tranquil Wash if quest 25626 is not rewarded'),
(26,183,5144,0,1,1,0,73974,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,1,1,0,77565,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,1,1,0,78264,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,2,47,0,25536,10,0,0,0,0,'','Captain Taylor in the Tranquil Wash if quest 25536 is taken'),
(26,183,5144,0,2,1,0,73974,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,2,1,0,77565,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,2,1,0,78264,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,3,47,0,25580,10,0,0,0,0,'','Captain Taylor in the Tranquil Wash if quest 25580 is taken'),
(26,183,5144,0,3,1,0,73974,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,3,1,0,77565,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,3,1,0,78264,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,4,47,0,25749,10,0,0,0,0,'','Captain Taylor in the Tranquil Wash if quest 25749 is taken'),
(26,183,5144,0,4,1,0,73974,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,4,1,0,77565,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,4,1,0,78264,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,5,47,0,25753,10,0,0,0,0,'','Captain Taylor in the Tranquil Wash if quest 25753 is taken'),
(26,183,5144,0,5,1,0,73974,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,5,1,0,77565,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,183,5144,0,5,1,0,78264,2,0,1,0,0,'','Captain Taylor in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,184,5144,0,0,47,0,25922,74,0,0,0,0,'','Admiral Dvorek in the Tranquil Wash if quest 25922 is taken or rewarded'),
(26,184,5144,0,0,47,0,25747,74,0,1,0,0,'','Admiral Dvorek in the Tranquil Wash if quest 25747 is not taken or rewarded'),
(26,184,5144,0,0,1,0,73974,2,0,1,0,0,'','Admiral Dvorek in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,184,5144,0,0,1,0,77565,2,0,1,0,0,'','Admiral Dvorek in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,184,5144,0,0,1,0,78264,2,0,1,0,0,'','Admiral Dvorek in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,184,5144,0,1,47,0,25892,66,0,0,0,0,'','Admiral Dvorek in the Tranquil Wash if quest 25892 is complete or rewarded'),
(26,184,5144,0,1,47,0,25579,10,0,0,0,0,'','Admiral Dvorek in the Tranquil Wash if quest 25579 is taken'),
(26,184,5144,0,1,1,0,73974,2,0,1,0,0,'','Admiral Dvorek in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,184,5144,0,1,1,0,77565,2,0,1,0,0,'','Admiral Dvorek in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,184,5144,0,1,1,0,78264,2,0,1,0,0,'','Admiral Dvorek in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,185,5144,0,0,47,0,25922,74,0,0,0,0,'','Wavespeaker Valoren in the Tranquil Wash if quest 25922 is taken or rewarded'),
(26,185,5144,0,0,47,0,25760,74,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if quest 25760 is not taken or rewarded'),
(26,185,5144,0,0,1,0,73974,2,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,185,5144,0,0,1,0,77565,2,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,185,5144,0,0,1,0,78264,2,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,185,5144,0,1,47,0,25892,66,0,0,0,0,'','Wavespeaker Valoren in the Tranquil Wash if quest 25892 is complete or rewarded'),
(26,185,5144,0,1,47,0,26005,64,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if quest 26005 is not rewarded'),
(26,185,5144,0,1,1,0,73974,2,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,185,5144,0,1,1,0,77565,2,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,185,5144,0,1,1,0,78264,2,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,185,5144,0,2,47,0,26005,64,0,0,0,0,'','Wavespeaker Valoren in the Tranquil Wash if quest 26005 is rewarded'),
(26,185,5144,0,2,47,0,25540,10,0,0,0,0,'','Wavespeaker Valoren in the Tranquil Wash if quest 25540 is taken'),
(26,185,5144,0,2,1,0,73974,2,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,185,5144,0,2,1,0,77565,2,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,185,5144,0,2,1,0,78264,2,0,1,0,0,'','Wavespeaker Valoren in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,186,5144,0,0,47,0,25922,74,0,0,0,0,'','Levia Dreamwaker in the Tranquil Wash if quest 25922 is taken or rewarded'),
(26,186,5144,0,0,47,0,26005,64,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if quest 26005 is not rewarded'),
(26,186,5144,0,0,1,0,73974,2,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,186,5144,0,0,1,0,77565,2,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,186,5144,0,0,1,0,78264,2,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,186,5144,0,1,47,0,25581,10,0,0,0,0,'','Levia Dreamwaker in the Tranquil Wash if quest 25581 is taken'),
(26,186,5144,0,1,1,0,73974,2,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,186,5144,0,1,1,0,77565,2,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,186,5144,0,1,1,0,78264,2,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,186,5144,0,2,47,0,27716,10,0,0,0,0,'','Levia Dreamwaker in the Tranquil Wash if quest 27716 is taken'),
(26,186,5144,0,2,1,0,73974,2,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,186,5144,0,2,1,0,77565,2,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,186,5144,0,2,1,0,78264,2,0,1,0,0,'','Levia Dreamwaker in the Tranquil Wash if the player is not in a vision of the Battlemaiden'),
(26,187,5144,0,0,47,0,25747,74,0,0,0,0,'','Alliance forward post if quest 25747 is taken or rewarded'),
(26,187,5144,0,0,47,0,25752,66,0,1,0,0,'','Alliance forward post if quest 25752 is not complete or rewarded'),
(26,187,5144,0,0,1,0,73974,2,0,1,0,0,'','Alliance forward post if the player is not in a vision of the Battlemaiden'),
(26,187,5144,0,0,1,0,77565,2,0,1,0,0,'','Alliance forward post if the player is not in a vision of the Battlemaiden'),
(26,187,5144,0,0,1,0,78264,2,0,1,0,0,'','Alliance forward post if the player is not in a vision of the Battlemaiden'),
(26,188,5144,0,0,47,0,25760,74,0,0,0,0,'','Wavespeaker Valoren at the scene of battle if quest 25760 is taken or rewarded'),
(26,188,5144,0,0,47,0,25752,66,0,1,0,0,'','Wavespeaker Valoren at the scene of battle if quest 25752 is not complete or rewarded'),
(26,188,5144,0,0,1,0,73974,2,0,1,0,0,'','Wavespeaker Valoren at the scene of battle if the player is not in a vision of the Battlemaiden'),
(26,188,5144,0,0,1,0,77565,2,0,1,0,0,'','Wavespeaker Valoren at the scene of battle if the player is not in a vision of the Battlemaiden'),
(26,188,5144,0,0,1,0,78264,2,0,1,0,0,'','Wavespeaker Valoren at the scene of battle if the player is not in a vision of the Battlemaiden'),
(26,189,5144,0,0,47,0,25752,66,0,0,0,0,'','Alliance on Nar''shola Terrace if quest 25752 is complete or rewarded'),
(26,189,5144,0,0,47,0,25755,66,0,1,0,0,'','Alliance on Nar''shola Terrace if quest 25755 is not complete or rewarded'),
(26,189,5144,0,0,1,0,73974,2,0,1,0,0,'','Alliance on Nar''shola Terrace if the player is not in a vision of the Battlemaiden'),
(26,189,5144,0,0,1,0,77565,2,0,1,0,0,'','Alliance on Nar''shola Terrace if the player is not in a vision of the Battlemaiden'),
(26,189,5144,0,0,1,0,78264,2,0,1,0,0,'','Alliance on Nar''shola Terrace if the player is not in a vision of the Battlemaiden'),
(26,190,5144,0,0,47,0,25755,66,0,0,0,0,'','Wavespeaker Valoren in the northwest of the terrace if quest 25755 is complete or rewarded'),
(26,190,5144,0,0,47,0,25892,66,0,1,0,0,'','Wavespeaker Valoren in the northwest of the terrace if quest 25892 is not complete or rewarded'),
(26,190,5144,0,0,1,0,73974,2,0,1,0,0,'','Wavespeaker Valoren in the northwest of the terrace if the player is not in a vision of the Battlemaiden'),
(26,190,5144,0,0,1,0,77565,2,0,1,0,0,'','Wavespeaker Valoren in the northwest of the terrace if the player is not in a vision of the Battlemaiden'),
(26,190,5144,0,0,1,0,78264,2,0,1,0,0,'','Wavespeaker Valoren in the northwest of the terrace if the player is not in a vision of the Battlemaiden'),
(26,191,5144,0,0,47,0,25753,10,0,0,0,0,'','Injured Alliance volunteers if quest 25753 is taken'),
(26,191,5144,0,0,1,0,73974,2,0,1,0,0,'','Injured Alliance volunteers if the player is not in a vision of the Battlemaiden'),
(26,191,5144,0,0,1,0,77565,2,0,1,0,0,'','Injured Alliance volunteers if the player is not in a vision of the Battlemaiden'),
(26,191,5144,0,0,1,0,78264,2,0,1,0,0,'','Injured Alliance volunteers if the player is not in a vision of the Battlemaiden'),
(26,192,5144,0,0,47,0,25892,10,0,0,0,0,'','Alliance forward post after the attack if quest 25892 is taken'),
(26,192,5144,0,0,1,0,73974,2,0,1,0,0,'','Alliance forward post after the attack if the player is not in a vision of the Battlemaiden'),
(26,192,5144,0,0,1,0,77565,2,0,1,0,0,'','Alliance forward post after the attack if the player is not in a vision of the Battlemaiden'),
(26,192,5144,0,0,1,0,78264,2,0,1,0,0,'','Alliance forward post after the attack if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,0,47,0,25996,74,0,0,0,0,'','Legionnaire Nazgrim in Legion''s Rest if quest 25996 is taken or rewarded'),
(26,209,5144,0,0,47,0,25958,64,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if quest 25958 is not rewarded'),
(26,209,5144,0,0,1,0,73974,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,0,1,0,77565,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,0,1,0,78264,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,1,47,0,25966,64,0,0,0,0,'','Legionnaire Nazgrim in Legion''s Rest if quest 25966 is rewarded'),
(26,209,5144,0,1,47,0,26135,64,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if quest 26135 is not rewarded'),
(26,209,5144,0,1,1,0,73974,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,1,1,0,77565,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,1,1,0,78264,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,2,47,0,25592,10,0,0,0,0,'','Legionnaire Nazgrim in Legion''s Rest if quest 25592 is taken'),
(26,209,5144,0,2,1,0,73974,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,2,1,0,77565,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,2,1,0,78264,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,3,47,0,25953,10,0,0,0,0,'','Legionnaire Nazgrim in Legion''s Rest if quest 25953 is taken'),
(26,209,5144,0,3,1,0,73974,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,3,1,0,77565,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,3,1,0,78264,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,4,47,0,25960,10,0,0,0,0,'','Legionnaire Nazgrim in Legion''s Rest if quest 25960 is taken'),
(26,209,5144,0,4,1,0,73974,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,4,1,0,77565,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,4,1,0,78264,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,5,47,0,25964,10,0,0,0,0,'','Legionnaire Nazgrim in Legion''s Rest if quest 25964 is taken'),
(26,209,5144,0,5,1,0,73974,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,5,1,0,77565,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,209,5144,0,5,1,0,78264,2,0,1,0,0,'','Legionnaire Nazgrim in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,223,5144,0,0,47,0,25996,74,0,0,0,0,'','Captain Vilethorn in Legion''s Rest if quest 25996 is taken or rewarded'),
(26,223,5144,0,0,47,0,25958,74,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if quest 25958 is not taken or rewarded'),
(26,223,5144,0,0,1,0,73974,2,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,223,5144,0,0,1,0,77565,2,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,223,5144,0,0,1,0,78264,2,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,223,5144,0,1,47,0,25967,66,0,0,0,0,'','Captain Vilethorn in Legion''s Rest if quest 25967 is complete or rewarded'),
(26,223,5144,0,1,47,0,25593,10,0,0,0,0,'','Captain Vilethorn in Legion''s Rest if quest 25593 is taken'),
(26,223,5144,0,1,1,0,73974,2,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,223,5144,0,1,1,0,77565,2,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,223,5144,0,1,1,0,78264,2,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,223,5144,0,2,47,0,25967,66,0,0,0,0,'','Captain Vilethorn in Legion''s Rest if quest 25967 is complete or rewarded'),
(26,223,5144,0,2,47,0,25952,10,0,0,0,0,'','Captain Vilethorn in Legion''s Rest if quest 25952 is taken'),
(26,223,5144,0,2,1,0,73974,2,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,223,5144,0,2,1,0,77565,2,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,223,5144,0,2,1,0,78264,2,0,1,0,0,'','Captain Vilethorn in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,230,5144,0,0,47,0,25996,74,0,0,0,0,'','Wavespeaker Tulra in Legion''s Rest if quest 25996 is taken or rewarded'),
(26,230,5144,0,0,47,0,25957,74,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if quest 25957 is not taken or rewarded'),
(26,230,5144,0,0,1,0,73974,2,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,230,5144,0,0,1,0,77565,2,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,230,5144,0,0,1,0,78264,2,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,230,5144,0,1,47,0,25967,66,0,0,0,0,'','Wavespeaker Tulra in Legion''s Rest if quest 25967 is complete or rewarded'),
(26,230,5144,0,1,47,0,26006,64,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if quest 26006 is not rewarded'),
(26,230,5144,0,1,1,0,73974,2,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,230,5144,0,1,1,0,77565,2,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,230,5144,0,1,1,0,78264,2,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,230,5144,0,2,47,0,26006,64,0,0,0,0,'','Wavespeaker Tulra in Legion''s Rest if quest 26006 is rewarded'),
(26,230,5144,0,2,47,0,25595,10,0,0,0,0,'','Wavespeaker Tulra in Legion''s Rest if quest 25595 is taken'),
(26,230,5144,0,2,1,0,73974,2,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,230,5144,0,2,1,0,77565,2,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,230,5144,0,2,1,0,78264,2,0,1,0,0,'','Wavespeaker Tulra in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,231,5144,0,0,47,0,25996,74,0,0,0,0,'','Elendri Goldenbrow in Legion''s Rest if quest 25996 is taken or rewarded'),
(26,231,5144,0,0,47,0,26006,64,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if quest 26006 is not rewarded'),
(26,231,5144,0,0,1,0,73974,2,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,231,5144,0,0,1,0,77565,2,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,231,5144,0,0,1,0,78264,2,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,231,5144,0,1,47,0,25954,10,0,0,0,0,'','Elendri Goldenbrow in Legion''s Rest if quest 25954 is taken'),
(26,231,5144,0,1,1,0,73974,2,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,231,5144,0,1,1,0,77565,2,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,231,5144,0,1,1,0,78264,2,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,231,5144,0,2,47,0,27717,10,0,0,0,0,'','Elendri Goldenbrow in Legion''s Rest if quest 27717 is taken'),
(26,231,5144,0,2,1,0,73974,2,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,231,5144,0,2,1,0,77565,2,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,231,5144,0,2,1,0,78264,2,0,1,0,0,'','Elendri Goldenbrow in Legion''s Rest if the player is not in a vision of the Battlemaiden'),
(26,233,5144,0,0,47,0,25958,74,0,0,0,0,'','Horde forward post if quest 25958 is taken or rewarded'),
(26,233,5144,0,0,47,0,25963,66,0,1,0,0,'','Horde forward post if quest 25963 is not complete or rewarded'),
(26,233,5144,0,0,1,0,73974,2,0,1,0,0,'','Horde forward post if the player is not in a vision of the Battlemaiden'),
(26,233,5144,0,0,1,0,77565,2,0,1,0,0,'','Horde forward post if the player is not in a vision of the Battlemaiden'),
(26,233,5144,0,0,1,0,78264,2,0,1,0,0,'','Horde forward post if the player is not in a vision of the Battlemaiden'),
(26,234,5144,0,0,47,0,25957,74,0,0,0,0,'','Wavespeaker Tulra at the scene of battle if quest 25957 is taken or rewarded'),
(26,234,5144,0,0,47,0,25963,66,0,1,0,0,'','Wavespeaker Tulra at the scene of battle if quest 25963 is not complete or rewarded'),
(26,234,5144,0,0,1,0,73974,2,0,1,0,0,'','Wavespeaker Tulra at the scene of battle if the player is not in a vision of the Battlemaiden'),
(26,234,5144,0,0,1,0,77565,2,0,1,0,0,'','Wavespeaker Tulra at the scene of battle if the player is not in a vision of the Battlemaiden'),
(26,234,5144,0,0,1,0,78264,2,0,1,0,0,'','Wavespeaker Tulra at the scene of battle if the player is not in a vision of the Battlemaiden'),
(26,235,5144,0,0,47,0,25963,66,0,0,0,0,'','Horde on Nar''shola Terrace if quest 25963 is complete or rewarded'),
(26,235,5144,0,0,47,0,25966,66,0,1,0,0,'','Horde on Nar''shola Terrace if quest 25966 is not complete or rewarded'),
(26,235,5144,0,0,1,0,73974,2,0,1,0,0,'','Horde on Nar''shola Terrace if the player is not in a vision of the Battlemaiden'),
(26,235,5144,0,0,1,0,77565,2,0,1,0,0,'','Horde on Nar''shola Terrace if the player is not in a vision of the Battlemaiden'),
(26,235,5144,0,0,1,0,78264,2,0,1,0,0,'','Horde on Nar''shola Terrace if the player is not in a vision of the Battlemaiden'),
(26,240,5144,0,0,47,0,25966,66,0,0,0,0,'','Wavespeaker Tulra in the northwest of the terrace if quest 25966 is complete or rewarded'),
(26,240,5144,0,0,47,0,25967,66,0,1,0,0,'','Wavespeaker Tulra in the northwest of the terrace if quest 25967 is not complete or rewarded'),
(26,240,5144,0,0,1,0,73974,2,0,1,0,0,'','Wavespeaker Tulra in the northwest of the terrace if the player is not in a vision of the Battlemaiden'),
(26,240,5144,0,0,1,0,77565,2,0,1,0,0,'','Wavespeaker Tulra in the northwest of the terrace if the player is not in a vision of the Battlemaiden'),
(26,240,5144,0,0,1,0,78264,2,0,1,0,0,'','Wavespeaker Tulra in the northwest of the terrace if the player is not in a vision of the Battlemaiden'),
(26,269,5144,0,0,47,0,25964,10,0,0,0,0,'','Injured Horde volunteers if quest 25964 is taken'),
(26,269,5144,0,0,1,0,73974,2,0,1,0,0,'','Injured Horde volunteers if the player is not in a vision of the Battlemaiden'),
(26,269,5144,0,0,1,0,77565,2,0,1,0,0,'','Injured Horde volunteers if the player is not in a vision of the Battlemaiden'),
(26,269,5144,0,0,1,0,78264,2,0,1,0,0,'','Injured Horde volunteers if the player is not in a vision of the Battlemaiden'),
(26,273,5144,0,0,47,0,25967,10,0,0,0,0,'','Horde forward post after the attack if quest 25967 is taken'),
(26,273,5144,0,0,1,0,73974,2,0,1,0,0,'','Horde forward post after the attack if the player is not in a vision of the Battlemaiden'),
(26,273,5144,0,0,1,0,77565,2,0,1,0,0,'','Horde forward post after the attack if the player is not in a vision of the Battlemaiden'),
(26,273,5144,0,0,1,0,78264,2,0,1,0,0,'','Horde forward post after the attack if the player is not in a vision of the Battlemaiden'),
(26,290,5144,0,0,47,0,25968,74,0,0,0,0,'','Fiasco Sizzlegrin on Biel''aran Ridge if quest 25968 is taken or rewarded'),
(26,290,5144,0,0,47,0,25972,64,0,1,0,0,'','Fiasco Sizzlegrin on Biel''aran Ridge if quest 25972 is not rewarded'),
(26,290,5144,0,0,1,0,73974,2,0,1,0,0,'','Fiasco Sizzlegrin on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,290,5144,0,0,1,0,77565,2,0,1,0,0,'','Fiasco Sizzlegrin on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,290,5144,0,0,1,0,78264,2,0,1,0,0,'','Fiasco Sizzlegrin on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,295,5144,0,0,47,0,25968,64,0,0,0,0,'','Blood Guard Toldrek on Biel''aran Ridge if quest 25968 is rewarded'),
(26,295,5144,0,0,47,0,25972,74,0,1,0,0,'','Blood Guard Toldrek on Biel''aran Ridge if quest 25972 is not taken or rewarded'),
(26,295,5144,0,0,1,0,73974,2,0,1,0,0,'','Blood Guard Toldrek on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,295,5144,0,0,1,0,77565,2,0,1,0,0,'','Blood Guard Toldrek on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,295,5144,0,0,1,0,78264,2,0,1,0,0,'','Blood Guard Toldrek on Biel''aran Ridge if the player is not in a vision of the Battlemaiden'),
(26,303,5144,0,0,47,0,25972,74,0,0,0,0,'','Horde rescue balloon if quest 25972 is taken or rewarded'),
(26,303,5144,0,0,47,0,25973,64,0,1,0,0,'','Horde rescue balloon if quest 25973 is not rewarded'),
(26,303,5144,0,0,1,0,73974,2,0,1,0,0,'','Horde rescue balloon if the player is not in a vision of the Battlemaiden'),
(26,303,5144,0,0,1,0,77565,2,0,1,0,0,'','Horde rescue balloon if the player is not in a vision of the Battlemaiden'),
(26,303,5144,0,0,1,0,78264,2,0,1,0,0,'','Horde rescue balloon if the player is not in a vision of the Battlemaiden'),
(26,307,5144,0,0,47,0,26135,64,0,0,0,0,'','Legionnaire Nazgrim aboard the Stygian Bounty if quest 26135 is rewarded'),
(26,307,5144,0,0,1,0,73974,2,0,1,0,0,'','Legionnaire Nazgrim aboard the Stygian Bounty if the player is not in a vision of the Battlemaiden'),
(26,307,5144,0,0,1,0,77565,2,0,1,0,0,'','Legionnaire Nazgrim aboard the Stygian Bounty if the player is not in a vision of the Battlemaiden'),
(26,307,5144,0,0,1,0,78264,2,0,1,0,0,'','Legionnaire Nazgrim aboard the Stygian Bounty if the player is not in a vision of the Battlemaiden'),
(26,308,5144,0,0,1,0,77322,1,0,0,0,0,'','Assault on Nar''shola Terrace if the player has aura 77322'),
(26,308,5144,0,0,1,0,46598,1,0,0,0,0,'','Assault on Nar''shola Terrace if the player has aura 46598'),
(26,308,5144,0,1,1,0,78051,1,0,0,0,0,'','Assault on Nar''shola Terrace if the player has aura 78051'),
(26,308,5144,0,1,1,0,46598,1,0,0,0,0,'','Assault on Nar''shola Terrace if the player has aura 46598');

-- Quest order (estimate where the client data has no previous quest; taken from the quest texts and the hubs)
UPDATE `quest_template_addon` SET `PrevQuestID`=25539 WHERE `ID` IN (25540);
UPDATE `quest_template_addon` SET `PrevQuestID`=25540 WHERE `ID` IN (25579,25580,25582);
UPDATE `quest_template_addon` SET `PrevQuestID`=25582 WHERE `ID` IN (27393);
UPDATE `quest_template_addon` SET `PrevQuestID`=25583 WHERE `ID` IN (25760);
UPDATE `quest_template_addon` SET `PrevQuestID`=25593 WHERE `ID` IN (25952,25953,25955);
UPDATE `quest_template_addon` SET `PrevQuestID`=25747 WHERE `ID` IN (25749,25751);
UPDATE `quest_template_addon` SET `PrevQuestID`=25748 WHERE `ID` IN (25752);
UPDATE `quest_template_addon` SET `PrevQuestID`=25752 WHERE `ID` IN (25753);
UPDATE `quest_template_addon` SET `PrevQuestID`=25754 WHERE `ID` IN (25755);
UPDATE `quest_template_addon` SET `PrevQuestID`=25893 WHERE `ID` IN (25894,25895,25897);
UPDATE `quest_template_addon` SET `PrevQuestID`=25894 WHERE `ID` IN (25898);
UPDATE `quest_template_addon` SET `PrevQuestID`=25900 WHERE `ID` IN (25907,25908);
UPDATE `quest_template_addon` SET `PrevQuestID`=25907 WHERE `ID` IN (25909,25989);
UPDATE `quest_template_addon` SET `PrevQuestID`=25911 WHERE `ID` IN (25626);
UPDATE `quest_template_addon` SET `PrevQuestID`=25917 WHERE `ID` IN (25918,25920);
UPDATE `quest_template_addon` SET `PrevQuestID`=25919 WHERE `ID` IN (25921);
UPDATE `quest_template_addon` SET `PrevQuestID`=25922 WHERE `ID` IN (25535,25536,25537,25581);
UPDATE `quest_template_addon` SET `PrevQuestID`=25955 WHERE `ID` IN (27394);
UPDATE `quest_template_addon` SET `PrevQuestID`=25956 WHERE `ID` IN (25957);
UPDATE `quest_template_addon` SET `PrevQuestID`=25958 WHERE `ID` IN (25960,25962);
UPDATE `quest_template_addon` SET `PrevQuestID`=25959 WHERE `ID` IN (25963);
UPDATE `quest_template_addon` SET `PrevQuestID`=25963 WHERE `ID` IN (25964);
UPDATE `quest_template_addon` SET `PrevQuestID`=25965 WHERE `ID` IN (25966);
UPDATE `quest_template_addon` SET `PrevQuestID`=25968 WHERE `ID` IN (25969,25970,25971);
UPDATE `quest_template_addon` SET `PrevQuestID`=25969 WHERE `ID` IN (25972);
UPDATE `quest_template_addon` SET `PrevQuestID`=25973 WHERE `ID` IN (26135);
UPDATE `quest_template_addon` SET `PrevQuestID`=25991 WHERE `ID` IN (25992,25994);
UPDATE `quest_template_addon` SET `PrevQuestID`=25993 WHERE `ID` IN (25995);
UPDATE `quest_template_addon` SET `PrevQuestID`=25996 WHERE `ID` IN (25592,25593,25594,25595,25954);
UPDATE `quest_template_addon` SET `PrevQuestID`=26005 WHERE `ID` IN (26219);
UPDATE `quest_template_addon` SET `PrevQuestID`=26006 WHERE `ID` IN (26221);
-- every quest of such a group has to be rewarded before the next one
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25907, `NextQuestID`=0 WHERE `ID` IN (25907,25908);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25748, `NextQuestID`=0 WHERE `ID` IN (25748,25749,25751);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25894, `NextQuestID`=0 WHERE `ID` IN (25894,25895,25897);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25959, `NextQuestID`=0 WHERE `ID` IN (25959,25960,25962);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25969, `NextQuestID`=0 WHERE `ID` IN (25969,25970,25971);
-- The Call of the Blade was open to both factions
UPDATE `quest_template_addon` `a` JOIN `quest_template_addon` `b` ON `b`.`ID`=25583 SET `a`.`AllowableRaces`=`b`.`AllowableRaces` WHERE `a`.`ID`=27393;
UPDATE `quest_template_addon` `a` JOIN `quest_template_addon` `b` ON `b`.`ID`=25956 SET `a`.`AllowableRaces`=`b`.`AllowableRaces` WHERE `a`.`ID`=27394;
-- Nazgrim on the ship must not offer the first quest of Legion's Rest
DELETE FROM `creature_queststarter` WHERE `id`=42410 AND `quest`=25592;

-- Creatures
DELETE FROM `creature` WHERE `guid` BETWEEN 400000 AND 400399;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
-- Nespirah (quest_poi, web pin)
(400000,41531,0,5144,4962,1,180,-6445,4178,-424.99,1.3,120,0,0),
(400001,41540,0,5144,4962,1,182,-6369,3641,-406.38,1.6,120,0,0),
(400002,41541,0,5144,4962,1,182,-6371,3645,-406.83,1.6,120,0,0),
(400003,41802,0,5144,4962,1,182,-6358,3644,-407.66,1.9,120,0,0),
(400004,41542,0,5144,4962,1,182,-6368,3633,-405.29,1.6,120,0,0),
(400005,41810,0,5144,4962,1,127,-6816,3760,-403.54,0.8,120,0,0),
(400006,41811,0,5144,4962,1,127,-6817,3764,-403.95,0.8,120,0,0),
(400007,41813,0,5144,4962,1,127,-6804,3748,-403.75,1,120,0,0),
(400008,41812,0,5144,4962,1,127,-6812,3755,-403.8,0.8,120,0,0),
(400009,41776,0,5144,4962,1,180,-6549,4244,-492,2.4,120,0,0),
-- Tranquil Wash (web pin; quest_poi shows the mouth of the cave)
(400010,40642,0,5144,4969,1,183,-6601,4293,-562.6,3.6,120,0,0),
(400011,40643,0,5144,4969,1,184,-6603,4289,-562.9,3,120,0,0),
(400012,40644,0,5144,4969,1,186,-6607,4274,-562.7,1.6,120,0,0),
(400013,39881,0,5144,4969,1,185,-6614,4283,-563.2,0.3,120,0,0),
-- Alliance forward post (web pin; quest_poi shows the entrance)
(400014,40643,0,5144,4967,1,187,-6943,5078,-610,3.1,120,0,0),
(400015,40642,0,5144,4967,1,187,-6963,5069,-610,2.9,120,0,0),
(400016,40639,0,5144,4967,1,187,-6995,5088,-610,2.9,120,0,0),
-- Scene of battle (quest_poi, web pin)
(400017,39881,0,5144,4967,1,188,-7183,4712,-595.9,2.2,120,0,0),
(400018,40919,0,5144,4967,1,234,-7183,4712,-595.9,2.2,120,0,0),
-- Nar'shola Terrace (quest_poi, web pin)
(400019,40642,0,5144,5090,1,189,-7296,4784,-426.7,1.4,120,0,0),
(400020,40643,0,5144,5090,1,189,-7302,4789,-426.7,1.2,120,0,0),
(400021,39881,0,5144,5090,1,189,-7299,4778,-426.7,1.4,120,0,0),
(400022,40917,0,5144,5090,1,235,-7296,4784,-426.7,1.4,120,0,0),
(400023,40916,0,5144,5090,1,235,-7302,4789,-426.7,1.2,120,0,0),
(400024,40919,0,5144,5090,1,235,-7299,4778,-426.7,1.4,120,0,0),
(400025,39881,0,5144,5090,1,190,-7304,5266,-426.7,4.7,120,0,0),
(400026,40919,0,5144,5090,1,240,-7317,5246,-426.7,4.7,120,0,0),
-- Forward posts after the attack (web pin)
(400027,41562,0,5144,4967,1,192,-7002,5075,-612.85,3,120,0,0),
(400028,41779,0,5144,4967,1,273,-6520,4758,-604.6,2.2,120,0,0),
-- Biel'aran Ridge and the surface above it (quest_poi, web pin)
(400029,41535,0,5144,4966,1,123,-7359,3920,-235.6,2.3,120,0,0),
(400030,40645,0,5144,4966,1,124,-7364,3914,-235.2,1.5,120,0,0),
(400031,40645,0,5144,5144,1,125,-7351,3943,0.2,4.6,120,0,0),
(400032,41572,0,5144,5144,1,125,-7352,3938,0.5,0,120,0,0),
(400033,41770,0,5144,4966,1,290,-7312,4244,-269.4,4.6,120,0,0),
(400034,40921,0,5144,4966,1,295,-7312,4234,-269.2,1.5,120,0,0),
(400035,40921,0,5144,5144,1,303,-7313,4259,0.2,4.7,120,0,0),
(400036,41572,0,5144,5144,1,303,-7316,4235,0.5,0,120,0,0),
-- Ships (quest_poi)
(400037,42411,0,5144,5144,1,126,-7210,3920,3.9,3.1,120,0,0),
(400038,42410,0,5144,5144,1,307,-6895,4274,5.1,1.6,120,0,0),
-- Legion's Rest (web pin; quest_poi shows the mouth of the cave)
(400039,40917,0,5144,4970,1,209,-6795,4196,-479.8,0.3,120,0,0),
(400040,40916,0,5144,4970,1,223,-6792,4200,-480.2,6,120,0,0),
(400041,40919,0,5144,4970,1,230,-6782,4182,-480.2,1.4,120,0,0),
(400042,40920,0,5144,4970,1,231,-6775,4196,-479.9,3.3,120,0,0),
-- Horde forward post (web pin; quest_poi shows the entrance)
(400043,40917,0,5144,4967,1,233,-6504,4766,-604.6,2.6,120,0,0),
(400044,40916,0,5144,4967,1,233,-6505,4759,-604.6,2.6,120,0,0),
(400045,40918,0,5144,4967,1,233,-6523,4768,-604.6,2.4,120,0,0),
-- Scouting points (quest_poi)
(400046,40963,0,5144,4967,1,169,-6619,4782,-604,0,120,0,0),
(400047,40964,0,5144,4967,1,169,-6794,5011,-602,0,120,0,0),
(400048,40965,0,5144,4967,1,169,-7156,4699,-604,0,120,0,0),
(400049,41304,0,5144,4967,1,169,-6781,5039,-601,0,120,0,0),
(400050,41303,0,5144,5090,1,169,-7110,5255,-425,0,120,0,0),
-- Lookouts of the forward posts (web pin, height is an estimate)
(400051,41235,0,5144,4967,1,187,-7015,5253,-604.9,3.1,120,0,0),
(400052,41235,0,5144,4967,1,187,-7015,5243,-562,3.1,120,0,0),
(400053,41235,0,5144,4967,1,187,-7241,5204,-478.6,3.1,120,0,0),
(400054,41235,0,5144,4967,1,187,-7015,5195,-605.9,3.1,120,0,0),
(400055,41235,0,5144,4967,1,187,-7209,5117,-602,3.1,120,0,0),
(400056,41235,0,5144,4967,1,187,-7002,5107,-478.6,3.1,120,0,0),
(400057,41235,0,5144,4967,1,187,-7215,5069,-520.4,3.1,120,0,0),
(400058,41235,0,5144,4967,1,187,-7215,5049,-520.4,3.1,120,0,0),
(400059,41235,0,5144,4967,1,187,-7163,5010,-529.6,3.1,120,0,0),
(400060,41235,0,5144,4967,1,187,-7015,4972,-478.6,3.1,120,0,0),
(400061,41235,0,5144,4967,1,187,-7241,4962,-516.4,3.1,120,0,0),
(400062,41235,0,5144,4967,1,187,-7260,4943,-478.6,3.1,120,0,0),
(400063,41235,0,5144,4967,1,187,-6985,5190,-514.5,3.1,120,0,0),
(400064,41235,0,5144,4967,1,187,-6998,4932,-514.5,3.1,120,0,0),
(400065,41780,0,5144,4967,1,233,-6821,4904,-602.4,4,120,0,0),
(400066,41780,0,5144,4967,1,233,-6711,4894,-605,4,120,0,0),
(400067,41780,0,5144,4967,1,233,-6756,4894,-595.7,4,120,0,0),
(400068,41780,0,5144,4967,1,233,-6575,4816,-604.6,4,120,0,0),
(400069,41780,0,5144,4967,1,233,-6588,4787,-594.5,4,120,0,0),
(400070,41780,0,5144,4967,1,233,-6569,4758,-607.1,4,120,0,0),
(400071,41780,0,5144,4967,1,233,-6633,4749,-605.5,4,120,0,0),
(400072,41780,0,5144,4967,1,233,-6562,4700,-607.9,4,120,0,0),
(400073,41780,0,5144,4967,1,233,-6678,4700,-608.1,4,120,0,0),
(400074,41780,0,5144,4967,1,233,-6634,4636,-605,4,120,0,0),
-- Injured volunteers on the terrace (web pin)
(400075,41281,0,5144,5090,1,191,-7338,5272,-425.6,0.0,30,0,0),
(400076,41281,0,5144,5090,1,191,-7254,5253,-426.5,1.3,30,0,0),
(400077,41281,0,5144,5090,1,191,-7254,5243,-426.5,2.6,30,0,0),
(400078,41281,0,5144,5090,1,191,-7364,5224,-426.5,3.9,30,0,0),
(400079,41281,0,5144,5090,1,191,-7442,5224,-426.5,5.2,30,0,0),
(400080,41281,0,5144,5090,1,191,-7325,5156,-426.5,0.3,30,0,0),
(400081,41281,0,5144,5090,1,191,-7325,5146,-426.5,1.6,30,0,0),
(400082,41281,0,5144,5090,1,191,-7474,5117,-426.5,2.9,30,0,0),
(400083,41281,0,5144,5090,1,191,-7280,5098,-426.5,4.2,30,0,0),
(400084,41281,0,5144,5090,1,191,-7325,5088,-426.5,5.5,30,0,0),
(400085,41281,0,5144,5090,1,191,-7461,5049,-426.5,0.6,30,0,0),
(400086,41281,0,5144,5090,1,191,-7293,5010,-426.5,1.9,30,0,0),
(400087,41281,0,5144,5090,1,191,-7325,4981,-426.5,3.2,30,0,0),
(400088,41281,0,5144,5090,1,191,-7442,4972,-426.5,4.5,30,0,0),
(400089,41281,0,5144,5090,1,191,-7377,4952,-426.5,5.8,30,0,0),
(400090,41281,0,5144,5090,1,191,-7189,4943,-426.5,0.9,30,0,0),
(400091,41281,0,5144,5090,1,191,-7215,4943,-426.5,2.2,30,0,0),
(400092,41281,0,5144,5090,1,191,-7273,4923,-426.5,3.5,30,0,0),
(400093,41281,0,5144,5090,1,191,-7325,4923,-426.5,4.8,30,0,0),
(400094,41281,0,5144,5090,1,191,-7467,4913,-426.5,6.1,30,0,0),
(400095,41281,0,5144,5090,1,191,-7248,4904,-426.5,1.2,30,0,0),
(400096,41281,0,5144,5090,1,191,-7416,4894,-426.5,2.5,30,0,0),
(400097,41281,0,5144,5090,1,191,-7176,4875,-426.5,3.8,30,0,0),
(400098,41281,0,5144,5090,1,191,-7345,4865,-426.5,5.1,30,0,0),
(400099,41281,0,5144,5090,1,191,-7409,4855,-426.5,0.2,30,0,0),
(400100,41281,0,5144,5090,1,191,-7189,4846,-426.5,1.5,30,0,0),
(400101,41784,0,5144,5090,1,269,-7338,5272,-425.6,0.0,30,0,0),
(400102,41784,0,5144,5090,1,269,-7254,5253,-426.5,1.3,30,0,0),
(400103,41784,0,5144,5090,1,269,-7254,5243,-426.5,2.6,30,0,0),
(400104,41784,0,5144,5090,1,269,-7364,5224,-426.5,3.9,30,0,0),
(400105,41784,0,5144,5090,1,269,-7442,5224,-426.5,5.2,30,0,0),
(400106,41784,0,5144,5090,1,269,-7325,5156,-426.5,0.3,30,0,0),
(400107,41784,0,5144,5090,1,269,-7325,5146,-426.5,1.6,30,0,0),
(400108,41784,0,5144,5090,1,269,-7474,5117,-426.5,2.9,30,0,0),
(400109,41784,0,5144,5090,1,269,-7280,5098,-426.5,4.2,30,0,0),
(400110,41784,0,5144,5090,1,269,-7325,5088,-426.5,5.5,30,0,0),
(400111,41784,0,5144,5090,1,269,-7461,5049,-426.5,0.6,30,0,0),
(400112,41784,0,5144,5090,1,269,-7293,5010,-426.5,1.9,30,0,0),
(400113,41784,0,5144,5090,1,269,-7325,4981,-426.5,3.2,30,0,0),
(400114,41784,0,5144,5090,1,269,-7442,4972,-426.5,4.5,30,0,0),
(400115,41784,0,5144,5090,1,269,-7377,4952,-426.5,5.8,30,0,0),
(400116,41784,0,5144,5090,1,269,-7189,4943,-426.5,0.9,30,0,0),
(400117,41784,0,5144,5090,1,269,-7215,4943,-426.5,2.2,30,0,0),
(400118,41784,0,5144,5090,1,269,-7273,4923,-426.5,3.5,30,0,0),
(400119,41784,0,5144,5090,1,269,-7325,4923,-426.5,4.8,30,0,0),
(400120,41784,0,5144,5090,1,269,-7467,4913,-426.5,6.1,30,0,0),
(400121,41784,0,5144,5090,1,269,-7248,4904,-426.5,1.2,30,0,0),
(400122,41784,0,5144,5090,1,269,-7416,4894,-426.5,2.5,30,0,0),
(400123,41784,0,5144,5090,1,269,-7176,4875,-426.5,3.8,30,0,0),
(400124,41784,0,5144,5090,1,269,-7345,4865,-426.5,5.1,30,0,0),
(400125,41784,0,5144,5090,1,269,-7409,4855,-426.5,0.2,30,0,0),
(400126,41784,0,5144,5090,1,269,-7189,4846,-426.5,1.5,30,0,0),
-- Naga under the bombing run (web pin, groups of five and the points under the path are estimates)
(400127,41249,0,5144,5090,1,308,-7055,5166,-426.5,0.0,15,3,1),
(400128,41249,0,5144,5090,1,308,-7058.5,5170.8,-426.5,1.3,15,3,1),
(400129,41249,0,5144,5090,1,308,-7064,5168.9,-426.5,2.5,15,3,1),
(400130,41249,0,5144,5090,1,308,-7064,5163.1,-426.5,3.8,15,3,1),
(400131,41249,0,5144,5090,1,308,-7058.4,5161.2,-426.5,5.0,15,3,1),
(400132,41249,0,5144,5090,1,308,-7316.3,5160.2,-426.5,1.0,15,3,1),
(400133,41249,0,5144,5090,1,308,-7322.2,5159.9,-426.5,2.3,15,3,1),
(400134,41249,0,5144,5090,1,308,-7323.7,5154.2,-426.5,3.5,15,3,1),
(400135,41249,0,5144,5090,1,308,-7318.7,5151,-426.5,4.8,15,3,1),
(400136,41249,0,5144,5090,1,308,-7314.2,5154.7,-426.5,6.0,15,3,1),
(400137,41249,0,5144,5090,1,308,-7321.1,5150.5,-426.5,2.0,15,3,1),
(400138,41249,0,5144,5090,1,308,-7324,5145.4,-426.5,3.3,15,3,1),
(400139,41249,0,5144,5090,1,308,-7320,5141.1,-426.5,4.5,15,3,1),
(400140,41249,0,5144,5090,1,308,-7314.6,5143.5,-426.5,5.8,15,3,1),
(400141,41249,0,5144,5090,1,308,-7315.3,5149.4,-426.5,0.7,15,3,1),
(400142,41249,0,5144,5090,1,308,-7284.9,5098.7,-426.5,3.0,15,3,1),
(400143,41249,0,5144,5090,1,308,-7282.2,5093.5,-426.5,4.3,15,3,1),
(400144,41249,0,5144,5090,1,308,-7276.4,5094.5,-426.5,5.5,15,3,1),
(400145,41249,0,5144,5090,1,308,-7275.6,5100.3,-426.5,0.5,15,3,1),
(400146,41249,0,5144,5090,1,308,-7280.9,5102.9,-426.5,1.7,15,3,1),
(400147,41249,0,5144,5090,1,308,-7108.3,5074.2,-426.5,4.0,15,3,1),
(400148,41249,0,5144,5090,1,308,-7102.4,5073.7,-426.5,5.3,15,3,1),
(400149,41249,0,5144,5090,1,308,-7100.1,5079.1,-426.5,0.2,15,3,1),
(400150,41249,0,5144,5090,1,308,-7104.6,5083,-426.5,1.5,15,3,1),
(400151,41249,0,5144,5090,1,308,-7109.6,5079.9,-426.5,2.7,15,3,1),
(400152,41249,0,5144,5090,1,308,-7478.6,4957.2,-426.5,5.0,15,3,1),
(400153,41249,0,5144,5090,1,308,-7475,4961.9,-426.5,6.3,15,3,1),
(400154,41249,0,5144,5090,1,308,-7478.3,4966.7,-426.5,1.2,15,3,1),
(400155,41249,0,5144,5090,1,308,-7484,4965,-426.5,2.5,15,3,1),
(400156,41249,0,5144,5090,1,308,-7484.1,4959.2,-426.5,3.7,15,3,1),
(400157,41249,0,5144,5090,1,308,-7372.2,4950.6,-426.5,6.0,15,3,1),
(400158,41249,0,5144,5090,1,308,-7374.2,4956.1,-426.5,1.0,15,3,1),
(400159,41249,0,5144,5090,1,308,-7380.1,4955.9,-426.5,2.2,15,3,1),
(400160,41249,0,5144,5090,1,308,-7381.7,4950.3,-426.5,3.5,15,3,1),
(400161,41249,0,5144,5090,1,308,-7376.8,4947,-426.5,4.7,15,3,1),
(400162,41249,0,5144,5090,1,308,-7075.2,4916.3,-426.5,0.7,15,3,1),
(400163,41249,0,5144,5090,1,308,-7081,4917.6,-426.5,2.0,15,3,1),
(400164,41249,0,5144,5090,1,308,-7084,4912.6,-426.5,3.2,15,3,1),
(400165,41249,0,5144,5090,1,308,-7080.1,4908.1,-426.5,4.5,15,3,1),
(400166,41249,0,5144,5090,1,308,-7074.7,4910.4,-426.5,5.7,15,3,1),
(400167,41249,0,5144,5090,1,308,-7280.7,4908.9,-426.5,1.7,15,3,1),
(400168,41249,0,5144,5090,1,308,-7284.9,4904.8,-426.5,3.0,15,3,1),
(400169,41249,0,5144,5090,1,308,-7282.3,4899.6,-426.5,4.2,15,3,1),
(400170,41249,0,5144,5090,1,308,-7276.5,4900.4,-426.5,5.5,15,3,1),
(400171,41249,0,5144,5090,1,308,-7275.5,4906.2,-426.5,0.5,15,3,1),
(400172,41249,0,5144,5090,1,308,-7387.6,4857.1,-426.5,2.7,15,3,1),
(400173,41249,0,5144,5090,1,308,-7386.4,4851.3,-426.5,4.0,15,3,1),
(400174,41249,0,5144,5090,1,308,-7380.5,4850.7,-426.5,5.2,15,3,1),
(400175,41249,0,5144,5090,1,308,-7378.1,4856,-426.5,0.2,15,3,1),
(400176,41249,0,5144,5090,1,308,-7382.5,4860,-426.5,1.5,15,3,1),
(400177,41249,0,5144,5090,1,308,-7290.2,4794.3,-426.5,3.7,15,3,1),
(400178,41249,0,5144,5090,1,308,-7284.7,4792.2,-426.5,5.0,15,3,1),
(400179,41249,0,5144,5090,1,308,-7281,4796.7,-426.5,6.2,15,3,1),
(400180,41249,0,5144,5090,1,308,-7284.2,4801.7,-426.5,1.2,15,3,1),
(400181,41249,0,5144,5090,1,308,-7289.9,4800.1,-426.5,2.5,15,3,1),
(400182,41249,0,5144,5090,1,308,-7200,4857,-426.5,4.7,15,3,1),
(400183,41249,0,5144,5090,1,308,-7195.2,4860.5,-426.5,6.0,15,3,1),
(400184,41249,0,5144,5090,1,308,-7197.1,4866.1,-426.5,1.0,15,3,1),
(400185,41249,0,5144,5090,1,308,-7203,4866,-426.5,2.2,15,3,1),
(400186,41249,0,5144,5090,1,308,-7204.7,4860.4,-426.5,3.5,15,3,1),
(400187,41249,0,5144,5090,1,308,-7225.8,4897.3,-426.5,5.7,15,3,1),
(400188,41249,0,5144,5090,1,308,-7226.1,4903.2,-426.5,0.7,15,3,1),
(400189,41249,0,5144,5090,1,308,-7231.8,4904.6,-426.5,2.0,15,3,1),
(400190,41249,0,5144,5090,1,308,-7235,4899.7,-426.5,3.2,15,3,1),
(400191,41249,0,5144,5090,1,308,-7231.2,4895.2,-426.5,4.5,15,3,1),
(400192,41249,0,5144,5090,1,308,-7340.5,4892.1,-426.5,0.4,15,3,1),
(400193,41249,0,5144,5090,1,308,-7345.6,4895,-426.5,1.7,15,3,1),
(400194,41249,0,5144,5090,1,308,-7349.9,4891,-426.5,3.0,15,3,1),
(400195,41249,0,5144,5090,1,308,-7347.4,4885.6,-426.5,4.2,15,3,1),
(400196,41249,0,5144,5090,1,308,-7341.6,4886.3,-426.5,5.5,15,3,1),
(400197,41249,0,5144,5090,1,308,-7439.3,4905,-426.5,1.4,15,3,1),
(400198,41249,0,5144,5090,1,308,-7444.5,4902.2,-426.5,2.7,15,3,1),
(400199,41249,0,5144,5090,1,308,-7443.5,4896.4,-426.5,4.0,15,3,1),
(400200,41249,0,5144,5090,1,308,-7437.6,4895.6,-426.5,5.2,15,3,1),
(400201,41249,0,5144,5090,1,308,-7435.1,4900.9,-426.5,0.2,15,3,1),
(400202,41249,0,5144,5090,1,308,-7453.8,4968.3,-426.5,2.4,15,3,1),
(400203,41249,0,5144,5090,1,308,-7454.3,4962.4,-426.5,3.7,15,3,1),
(400204,41249,0,5144,5090,1,308,-7448.8,4960.1,-426.5,5.0,15,3,1),
(400205,41249,0,5144,5090,1,308,-7445,4964.6,-426.5,6.2,15,3,1),
(400206,41249,0,5144,5090,1,308,-7448.1,4969.6,-426.5,1.2,15,3,1),
(400207,41249,0,5144,4967,1,308,-7359.8,5028.6,-443.3,3.4,15,3,1),
(400208,41249,0,5144,4967,1,308,-7355.1,5025,-443.3,4.7,15,3,1),
(400209,41249,0,5144,4967,1,308,-7350.3,5028.4,-443.3,6.0,15,3,1),
(400210,41249,0,5144,4967,1,308,-7352,5034,-443.3,0.9,15,3,1),
(400211,41249,0,5144,4967,1,308,-7357.9,5034.1,-443.3,2.2,15,3,1),
(400212,41249,0,5144,4967,1,308,-7356.4,5105.2,-443.3,4.4,15,3,1),
(400213,41249,0,5144,4967,1,308,-7350.9,5107.2,-443.3,5.7,15,3,1),
(400214,41249,0,5144,4967,1,308,-7351.1,5113.1,-443.3,0.7,15,3,1),
(400215,41249,0,5144,4967,1,308,-7356.7,5114.7,-443.3,1.9,15,3,1),
(400216,41249,0,5144,4967,1,308,-7360,5109.8,-443.3,3.2,15,3,1),
(400217,41249,0,5144,4967,1,308,-7401.7,5146.2,-443.3,5.4,15,3,1),
(400218,41249,0,5144,4967,1,308,-7400.4,5152,-443.3,0.4,15,3,1),
(400219,41249,0,5144,4967,1,308,-7405.5,5155,-443.3,1.7,15,3,1),
(400220,41249,0,5144,4967,1,308,-7409.9,5151.1,-443.3,2.9,15,3,1),
(400221,41249,0,5144,4967,1,308,-7407.5,5145.7,-443.3,4.2,15,3,1),
(400222,41249,0,5144,5090,1,308,-7385.1,5235.7,-426.5,0.2,15,3,1),
(400223,41249,0,5144,5090,1,308,-7389.2,5239.9,-425.5,1.4,15,3,1),
(400224,41249,0,5144,5090,1,308,-7394.4,5237.3,-426.5,2.7,15,3,1),
(400225,41249,0,5144,5090,1,308,-7393.6,5231.5,-426.5,3.9,15,3,1),
(400226,41249,0,5144,5090,1,308,-7387.8,5230.5,-426.5,5.2,15,3,1),
(400227,41249,0,5144,5090,1,308,-7268,5259.6,-426.5,1.2,15,3,1),
(400228,41249,0,5144,5090,1,308,-7273.7,5258.3,-426.5,2.4,15,3,1),
(400229,41249,0,5144,5090,1,308,-7274.3,5252.5,-426.5,3.7,15,3,1),
(400230,41249,0,5144,5090,1,308,-7269,5250.1,-426.5,4.9,15,3,1),
(400231,41249,0,5144,5090,1,308,-7265,5254.5,-426.5,6.2,15,3,1),
(400232,41249,0,5144,5090,1,308,-7142.7,5154.2,-426.5,2.2,15,3,1),
(400233,41249,0,5144,5090,1,308,-7144.8,5148.7,-426.5,3.4,15,3,1),
(400234,41249,0,5144,5090,1,308,-7140.2,5145,-426.5,4.7,15,3,1),
(400235,41249,0,5144,5090,1,308,-7135.3,5148.2,-426.5,5.9,15,3,1),
(400236,41249,0,5144,5090,1,308,-7136.9,5153.9,-426.5,0.9,15,3,1),
(400237,41250,0,5144,5090,1,308,-7396,5301,-426.5,0.0,15,3,1),
(400238,41250,0,5144,5090,1,308,-7138,5156,-426.5,0.9,15,3,1),
(400239,41250,0,5144,5090,1,308,-7325,5156,-426.5,1.8,15,3,1),
(400240,41250,0,5144,5090,1,308,-7319,5137,-426.5,2.7,15,3,1),
(400241,41250,0,5144,5090,1,308,-7286,5088,-426.5,3.6,15,3,1),
(400242,41250,0,5144,5090,1,308,-7299,5001,-426.5,4.5,15,3,1),
(400243,41250,0,5144,5090,1,308,-7442,4972,-426.5,5.4,15,3,1),
(400244,41250,0,5144,5090,1,308,-7370,4952,-426.5,0.1,15,3,1),
(400245,41250,0,5144,5090,1,308,-7196,4943,-426.5,1.0,15,3,1),
(400246,41250,0,5144,5090,1,308,-7319,4923,-426.5,1.9,15,3,1),
(400247,41250,0,5144,5090,1,308,-7332,4923,-426.5,2.8,15,3,1),
(400248,41250,0,5144,5090,1,308,-7222,4913,-426.5,3.7,15,3,1),
(400249,41250,0,5144,5090,1,308,-7286,4913,-426.5,4.6,15,3,1),
(400250,41250,0,5144,5090,1,308,-7467,4904,-426.5,5.5,15,3,1),
(400251,41250,0,5144,5090,1,308,-7319,4894,-426.5,0.2,15,3,1),
(400252,41250,0,5144,5090,1,308,-7345,4865,-426.5,1.1,15,3,1),
(400253,41250,0,5144,5090,1,308,-7189,4846,-426.5,2.0,15,3,1),
(400254,41250,0,5144,5090,1,308,-7390,4846,-426.5,2.9,15,3,1),
(400255,41250,0,5144,5090,1,308,-7118,4940,-426.5,3.8,15,3,1),
(400256,41250,0,5144,5090,1,308,-7095,5060,-426.5,4.7,15,3,1),
(400257,42549,0,5144,5090,1,308,-7290,4918,-426.5,0.0,15,0,0),
(400258,42549,0,5144,5090,1,308,-7392,4862,-426.5,0.7,15,0,0),
(400259,42549,0,5144,5090,1,308,-7325,4981,-426.5,1.4,15,0,0),
(400260,42549,0,5144,4967,1,308,-7335,5090,-443.3,2.1,15,0,0),
(400261,42549,0,5144,5090,1,308,-7254,5243,-426.5,2.8,15,0,0),
(400262,42549,0,5144,5090,1,308,-7100,5085,-426.5,3.5,15,0,0),
(400263,42549,0,5144,5090,1,308,-7364,5265,-423.9,4.2,15,0,0),
(400264,42549,0,5144,5090,1,308,-7105,5117,-426.5,4.9,15,0,0),
(400265,42549,0,5144,5090,1,308,-7125,5069,-426.5,5.6,15,0,0),
(400266,42549,0,5144,5090,1,308,-7157,4962,-426.5,0.1,15,0,0),
(400267,42549,0,5144,5090,1,308,-7118,4933,-426.5,0.8,15,0,0),
(400268,42549,0,5144,5090,1,308,-7230,4890,-426.5,1.5,15,0,0),
(400269,42549,0,5144,5090,1,308,-7340,4880,-426.5,2.2,15,0,0),
(400270,42549,0,5144,5090,1,308,-7460,4920,-426.5,2.9,15,0,0),
(400271,42549,0,5144,5090,1,308,-7330,5250,-426.5,3.6,15,0,0),
(400272,42549,0,5144,5090,1,308,-7145,5150,-426.5,4.3,15,0,0);

-- Survival kits beside the balloons (web pin)
DELETE FROM `gameobject` WHERE `guid` BETWEEN 241700 AND 241899;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(241700,203403,0,5144,4966,1,125,-7354,3934,0,0,0,0,0,1,5,255,1),
(241701,203403,0,5144,4966,1,125,-7361,3934,0,0,0,0,0,1,5,255,1),
(241702,203410,0,5144,4966,1,303,-7312,4234,0,0,0,0,0,1,5,255,1),
(241703,203410,0,5144,4966,1,303,-7312,4230,0,0,0,0,0,1,5,255,1);

-- Seahorses: both client vehicles have the one mounted seat which cannot be left (840 without, 816 with a spell bar); the ids are missing in the server data (estimate)
UPDATE `creature_template` SET `VehicleId`=840 WHERE `entry` IN (41778,41785);
UPDATE `creature_template` SET `VehicleId`=816, `spell1`=77330 WHERE `entry` IN (41247,41868);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128 WHERE `entry` IN (40963,40964,40965,41303,41304);
-- The naga of Nespirah were immune to players and lay on the ground as dead; nobody could complete quest 25908
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~256, `unit_flags2`=`unit_flags2`&~1 WHERE `entry` IN (41466,41467);
UPDATE `creature_template` SET `ScriptName`='npc_shimmering_expanse_earthmender_duarn' WHERE `entry` IN (41531);
UPDATE `creature_template` SET `ScriptName`='npc_shimmering_expanse_voice_of_nespirah' WHERE `entry` IN (41633,41801);
UPDATE `creature_template` SET `ScriptName`='npc_shimmering_expanse_erunak' WHERE `entry` IN (41788);
UPDATE `creature_template` SET `ScriptName`='npc_shimmering_expanse_escape_seahorse' WHERE `entry` IN (41778,41785);
UPDATE `creature_template` SET `ScriptName`='npc_shimmering_expanse_bombing_seahorse' WHERE `entry` IN (41247,41868);
UPDATE `creature_template` SET `ScriptName`='npc_shimmering_expanse_visit_credit' WHERE `entry` IN (40963,40964,40965,41303,41304,41562,41779,40645,40921);
DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_shimmering\_expanse\_%';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(77664,'spell_shimmering_expanse_duarns_rope'),
(77682,'spell_shimmering_expanse_duarns_net'),
(77682,'spell_shimmering_expanse_duarns_net_aura'),
(86358,'spell_shimmering_expanse_seahorse_manual'),
(77927,'spell_shimmering_expanse_summon_escape_seahorse'),
(76033,'spell_shimmering_expanse_anemone_applicator'),
(77313,'spell_shimmering_expanse_crossbow_bolts'),
(76350,'spell_shimmering_expanse_spiralung'),
(77741,'spell_shimmering_expanse_rescue_flare');

-- The auras of the bombing run change the phase and must not survive a logout
DELETE FROM `spell_custom_attr` WHERE `entry` IN (77322,78051);
INSERT INTO `spell_custom_attr` (`entry`,`attributes`) VALUES (77322,16777216),(78051,16777216);

-- Gossip options of Duarn and of the injured volunteers were never offered
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID` IN (11481,11525);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (39745,41520);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(39745,76337,2,0),
(41520,77684,1,0);
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216, `AIName`='SmartAI' WHERE `entry`=39745;
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (11481,11525)) OR (`SourceTypeOrReferenceId`=18 AND `SourceGroup` IN (39745,41776)) OR (`SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (75868,77664,77741));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11525,0,0,0,47,0,25900,8,0,0,0,0,'','Duarn - Observe him if quest 25900 is in progress'),
(15,11525,0,0,0,1,0,77804,1,0,1,0,0,'','Duarn - Observe him if Nespirah does not speak already'),
(15,11525,0,0,1,47,0,25916,8,0,0,0,0,'','Duarn - Observe him if quest 25916 is in progress'),
(15,11525,0,0,1,1,0,77804,1,0,1,0,0,'','Duarn - Observe him if Nespirah does not speak already'),
(15,11525,0,0,2,47,0,25990,8,0,0,0,0,'','Duarn - Observe him if quest 25990 is in progress'),
(15,11525,0,0,2,1,0,77804,1,0,1,0,0,'','Duarn - Observe him if Nespirah does not speak already'),
(15,11525,1,0,0,47,0,25922,8,0,0,0,0,'','Duarn - Speak with Nespirah if quest 25922 is in progress'),
(15,11525,1,0,0,1,0,77945,2,0,1,0,0,'','Duarn - Speak with Nespirah if she does not speak already'),
(15,11525,1,0,1,47,0,25996,8,0,0,0,0,'','Duarn - Speak with Nespirah if quest 25996 is in progress'),
(15,11525,1,0,1,1,0,77945,2,0,1,0,0,'','Duarn - Speak with Nespirah if she does not speak already'),
(15,11481,0,0,0,47,0,25753,8,0,0,0,0,'','Injured volunteer - Option if quest 25753 is in progress'),
(15,11481,0,0,1,47,0,25964,8,0,0,0,0,'','Injured volunteer - Option if quest 25964 is in progress'),
(18,41776,86358,0,0,47,0,25922,10,0,0,0,0,'','Swiftfin Seahorse - Ride if quest 25922 is taken'),
(18,41776,86358,0,1,47,0,25996,10,0,0,0,0,'','Swiftfin Seahorse - Ride if quest 25996 is taken'),
(18,39745,76337,0,0,47,0,25593,8,0,0,0,0,'','Spiralung - Collect if quest 25593 is in progress'),
(13,1,75868,0,0,31,0,3,40654,0,0,0,0,'','Anemone chemicals from Anemone Gas Bunny'),
(13,1,77664,0,0,31,0,3,41494,0,0,0,0,'','Rope for enslaved pearl miners'),
(13,1,77664,0,0,1,0,77664,0,0,1,0,0,'','Rope for miners who have none yet'),
(13,1,77664,0,1,31,0,3,41495,0,0,0,0,'','Rope for enslaved pearl miners'),
(13,1,77664,0,1,1,0,77664,0,0,1,0,0,'','Rope for miners who have none yet'),
(13,1,77741,0,0,31,0,3,41572,0,0,0,0,'','Rescue flare from the rescue balloon');

-- Dialogue (broadcast_text of the client)
DELETE FROM `creature_text` WHERE `CreatureID` IN (41531,41633,41801,41788,41494,41495,41281,41784,41562,41779,40645,40921);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT `x`.`c`,`x`.`g`,`x`.`i`,`b`.`Text`,`x`.`t`,0,100,0,0,0,0,`b`.`ID`,0,`x`.`m` FROM (
SELECT 41531 AS `c`,0 AS `g`,0 AS `i`,12 AS `t`,41555 AS `b`,'Earthmender Duarn - inside Nespirah' AS `m` UNION ALL
SELECT 41531,1,0,12,41462,'Earthmender Duarn - calls the elements' UNION ALL
SELECT 41531,2,0,12,41463,'Earthmender Duarn - calls the elements' UNION ALL
SELECT 41531,3,0,16,41464,'Earthmender Duarn - waits' UNION ALL
SELECT 41531,4,0,12,41465,'Earthmender Duarn - no answer' UNION ALL
SELECT 41633,0,0,12,41531,'Voice of Nespirah - first contact' UNION ALL
SELECT 41633,1,0,12,41532,'Voice of Nespirah - first contact' UNION ALL
SELECT 41633,2,0,12,41533,'Voice of Nespirah - first contact' UNION ALL
SELECT 41633,3,0,12,41534,'Voice of Nespirah - first contact' UNION ALL
SELECT 41633,4,0,12,41535,'Voice of Nespirah - first contact' UNION ALL
SELECT 41633,5,0,12,41536,'Voice of Nespirah - first contact' UNION ALL
SELECT 41801,0,0,12,41601,'Voice of Nespirah - freed' UNION ALL
SELECT 41801,1,0,12,41602,'Voice of Nespirah - freed' UNION ALL
SELECT 41801,2,0,12,41603,'Voice of Nespirah - freed' UNION ALL
SELECT 41801,3,0,12,41604,'Voice of Nespirah - freed' UNION ALL
SELECT 41788,0,0,12,41598,'Erunak Stonespeaker - escape' UNION ALL
SELECT 41788,1,0,12,41600,'Erunak Stonespeaker - escape' UNION ALL
SELECT 41494,0,0,12,41471,'Enslaved Alliance Pearl Miner - freed' UNION ALL
SELECT 41494,0,1,12,41472,'Enslaved Alliance Pearl Miner - freed' UNION ALL
SELECT 41494,0,2,12,41473,'Enslaved Alliance Pearl Miner - freed' UNION ALL
SELECT 41494,0,3,12,41474,'Enslaved Alliance Pearl Miner - freed' UNION ALL
SELECT 41494,0,4,12,41475,'Enslaved Alliance Pearl Miner - freed' UNION ALL
SELECT 41494,0,5,12,41476,'Enslaved Alliance Pearl Miner - freed' UNION ALL
SELECT 41495,0,0,12,41477,'Enslaved Horde Pearl Miner - freed' UNION ALL
SELECT 41495,0,1,12,41478,'Enslaved Horde Pearl Miner - freed' UNION ALL
SELECT 41495,0,2,12,41479,'Enslaved Horde Pearl Miner - freed' UNION ALL
SELECT 41495,0,3,12,41480,'Enslaved Horde Pearl Miner - freed' UNION ALL
SELECT 41495,0,4,12,41481,'Enslaved Horde Pearl Miner - freed' UNION ALL
SELECT 41495,0,5,12,41482,'Enslaved Horde Pearl Miner - freed' UNION ALL
SELECT 41281,0,0,12,41222,'Injured Assault Volunteer - rescued' UNION ALL
SELECT 41281,0,1,12,41224,'Injured Assault Volunteer - rescued' UNION ALL
SELECT 41281,0,2,12,41225,'Injured Assault Volunteer - rescued' UNION ALL
SELECT 41784,0,0,12,41222,'Injured Assault Volunteer - rescued' UNION ALL
SELECT 41784,0,1,12,41224,'Injured Assault Volunteer - rescued' UNION ALL
SELECT 41784,0,2,12,41225,'Injured Assault Volunteer - rescued' UNION ALL
SELECT 41562,0,0,12,41483,'Injured Lookout - after the attack' UNION ALL
SELECT 41779,0,0,12,42256,'Injured Lookout - after the attack' UNION ALL
SELECT 40645,0,0,12,42257,'Jorlan Trueblade - surface' UNION ALL
SELECT 40645,1,0,12,42079,'Jorlan Trueblade - flare' UNION ALL
SELECT 40921,0,0,12,42258,'Blood Guard Toldrek - surface' UNION ALL
SELECT 40921,1,0,12,42079,'Blood Guard Toldrek - flare'
) `x` JOIN `broadcast_text` `b` ON `b`.`ID`=`x`.`b`;

-- Smart scripts
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid` IN (41281,41784) AND `id` BETWEEN 1 AND 5) OR (`entryorguid`=41520 AND `id`=1) OR `entryorguid`=39745);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41281,0,1,2,62,0,100,0,11481,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Assault Volunteer - On Gossip Option 0 Selected - Close Gossip'),
(41281,0,2,3,61,0,100,0,0,0,0,0,11,77398,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Assault Volunteer - Linked - Cast Rescue Injured Volunteer Credit'),
(41281,0,3,4,61,0,100,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Assault Volunteer - Linked - Say Line 0'),
(41281,0,4,5,61,0,100,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Assault Volunteer - Linked - Remove Npc Flag Gossip'),
(41281,0,5,0,61,0,100,0,0,0,0,0,41,5000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Assault Volunteer - Linked - Despawn In 5000 ms'),
(41784,0,1,2,62,0,100,0,11481,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Assault Volunteer - On Gossip Option 0 Selected - Close Gossip'),
(41784,0,2,3,61,0,100,0,0,0,0,0,11,77398,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Assault Volunteer - Linked - Cast Rescue Injured Volunteer Credit'),
(41784,0,3,4,61,0,100,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Assault Volunteer - Linked - Say Line 0'),
(41784,0,4,5,61,0,100,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Assault Volunteer - Linked - Remove Npc Flag Gossip'),
(41784,0,5,0,61,0,100,0,0,0,0,0,41,5000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Assault Volunteer - Linked - Despawn In 5000 ms'),
(41520,0,1,0,73,0,100,0,0,0,0,0,41,500,60,0,0,0,0,1,0,0,0,0,0,0,0,'Deepseeker Crab - On Spellclick - Despawn In 500 ms'),
(39745,0,0,0,73,0,100,0,0,0,0,0,41,500,30,0,0,0,0,1,0,0,0,0,0,0,0,'Spiralung - On Spellclick - Despawn In 500 ms');
