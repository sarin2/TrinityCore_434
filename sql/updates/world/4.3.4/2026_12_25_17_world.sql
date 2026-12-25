-- Teleport locations inside the Wrath of the Lich King and Cataclysm dungeons and raids
-- Inside the entrance of each instance, where players arrive (areatrigger_teleport). The rows without "Instance"
-- in their names are the places outside.
DELETE FROM `game_tele` WHERE `name` IN ('UtgardeKeepInstance','UtgardePinnacleInstance','TheNexusInstance','TheOculusInstance','AzjolNerubInstance','AhnKahetInstance','DrakTharonKeepInstance','TheVioletHoldInstance','GundrakInstance','HallsOfStoneInstance','HallsOfLightningInstance','CullingOfStratholmeInstance','TrialOfTheChampionInstance','ForgeOfSoulsInstance','PitOfSaronInstance','HallsOfReflectionInstance','ObsidianSanctumInstance','EyeOfEternityInstance','VaultOfArchavonInstance','UlduarInstance','TrialOfTheCrusaderInstance','IcecrownCitadelInstance','RubySanctumInstance','BlackrockCavernsInstance','ThroneOfTheTidesInstance','TheStonecoreInstance','TheVortexPinnacleInstance','GrimBatolInstance','HallsOfOriginationInstance','LostCityOfTheTolvirInstance','DeadminesInstance','ZulGurubInstance','EndTimeInstance','WellOfEternityInstance','HourOfTwilightInstance','BaradinHoldInstance','BastionOfTwilightInstance','BlackwingDescentInstance','ThroneOfTheFourWindsInstance','FirelandsInstance','DragonSoulInstance');

-- Wrath of the Lich King: dungeons
INSERT INTO `game_tele` (`position_x`,`position_y`,`position_z`,`orientation`,`map`,`name`) VALUES
(157.878,-84.7025,12.5537,6.28319,574,'UtgardeKeepInstance'),
(580.698,-327.796,110.141,3.14159,575,'UtgardePinnacleInstance'),
(152.213,-5.50178,-16.6367,0,576,'TheNexusInstance'),
(1056.96,986.421,361.07,5.89921,578,'TheOculusInstance'),
(411.37,794.947,831.323,5.49779,601,'AzjolNerubInstance'),
(335.736,-1108.36,68.5133,0.645772,619,'AhnKahetInstance'),
(-517.15,-489.201,11.0179,4.7822,600,'DrakTharonKeepInstance'),
(1806.37,803.374,44.3647,0,608,'TheVioletHoldInstance'),
(1880.74,853.76,176.696,3.14159,604,'GundrakInstance'),
(1153.95,809.891,195.835,4.71239,599,'HallsOfStoneInstance'),
(1331.41,241.904,52.5046,4.71239,602,'HallsOfLightningInstance'),
(1431.47,555.038,36.2723,5.06145,595,'CullingOfStratholmeInstance'),
(801.505,618.052,412.393,3.14159,650,'TrialOfTheChampionInstance'),
(4921.31,2177.36,638.733,2.05949,632,'ForgeOfSoulsInstance'),
(432.568,212.344,528.709,0,658,'PitOfSaronInstance'),
(5239.46,1932.99,707.695,0.785398,668,'HallsOfReflectionInstance');

-- Wrath of the Lich King: raids
INSERT INTO `game_tele` (`position_x`,`position_y`,`position_z`,`orientation`,`map`,`name`) VALUES
(3228.34,394.577,62.1694,1.53589,615,'ObsidianSanctumInstance'),
(728.055,1329.03,275,5.51524,616,'EyeOfEternityInstance'),
(-507.946,-103.067,157,0,624,'VaultOfArchavonInstance'),
(-879.548,-148.966,458.884,0,603,'UlduarInstance'),
(563.646,92.1233,395.208,1.5708,649,'TrialOfTheCrusaderInstance'),
(73.0174,2211.49,30.1157,3.14159,631,'IcecrownCitadelInstance'),
(3273.88,533.497,87.6648,3.14159,724,'RubySanctumInstance');

-- Cataclysm: dungeons
INSERT INTO `game_tele` (`position_x`,`position_y`,`position_z`,`orientation`,`map`,`name`) VALUES
(209.903,1133.02,205.569,4.67748,645,'BlackrockCavernsInstance'),
(-601.151,809.526,244.809,0,643,'ThroneOfTheTidesInstance'),
(851.052,986.474,317.266,0,725,'TheStonecoreInstance'),
(-337.627,15.3073,626.979,3.89208,657,'TheVortexPinnacleInstance'),
(-624.155,-189.365,272.04,4.954,670,'GrimBatolInstance'),
(-954.106,462.408,51.9705,1.5708,644,'HallsOfOriginationInstance'),
(-10700.4,-1312.69,17.6029,3.45575,755,'LostCityOfTheTolvirInstance'),
(-14.5732,-385.475,62.4561,1.5708,36,'DeadminesInstance'),
(-11916,-1253.71,92.2921,4.71239,859,'ZulGurubInstance'),
(3726.54,-400.181,110.834,1.85005,938,'EndTimeInstance'),
(3238.55,-4998.39,194.093,2.35619,939,'WellOfEternityInstance'),
(4927.03,315.03,100.157,4.71239,940,'HourOfTwilightInstance');

-- Cataclysm: raids
INSERT INTO `game_tele` (`position_x`,`position_y`,`position_z`,`orientation`,`map`,`name`) VALUES
(158.236,1337.12,170.192,0,757,'BaradinHoldInstance'),
(-561.351,-531.174,890.593,0,671,'BastionOfTwilightInstance'),
(-345.872,-224.344,193.127,0,669,'BlackwingDescentInstance'),
(-305.42,816.58,199.489,0,754,'ThroneOfTheFourWindsInstance'),
(-547.313,318.42,115.473,5.91667,720,'FirelandsInstance'),
(-2298.73,-2392.64,87.4725,6.26573,967,'DragonSoulInstance');
