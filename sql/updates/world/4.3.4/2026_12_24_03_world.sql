-- Dragon Soul

-- Difficulty versions, they differ from the normal version in health and damage
UPDATE `creature_template` SET `difficulty_entry_1`=55309, `difficulty_entry_2`=55310, `difficulty_entry_3`=55311 WHERE `entry`=55308;
UPDATE `creature_template` SET `difficulty_entry_1`=55313, `difficulty_entry_2`=55314, `difficulty_entry_3`=55315 WHERE `entry`=55312;
UPDATE `creature_template` SET `difficulty_entry_1`=57774, `difficulty_entry_2`=57995, `difficulty_entry_3`=57996 WHERE `entry`=57773;
UPDATE `creature_template` SET `difficulty_entry_1`=56576, `difficulty_entry_2`=56577, `difficulty_entry_3`=56578 WHERE `entry`=55294;
UPDATE `creature_template` SET `difficulty_entry_1`=57699, `difficulty_entry_2`=57847, `difficulty_entry_3`=57848 WHERE `entry`=56427;
UPDATE `creature_template` SET `difficulty_entry_1`=57937, `difficulty_entry_2`=57938, `difficulty_entry_3`=57939 WHERE `entry`=56781;
UPDATE `creature_template` SET `difficulty_entry_1`=57698, `difficulty_entry_2`=57845, `difficulty_entry_3`=57846 WHERE `entry`=56598;
UPDATE `creature_template` SET `difficulty_entry_1`=57700, `difficulty_entry_2`=57837, `difficulty_entry_3`=57838 WHERE `entry`=56587;
UPDATE `creature_template` SET `difficulty_entry_1`=57701, `difficulty_entry_2`=57839, `difficulty_entry_3`=57840 WHERE `entry`=56855;
UPDATE `creature_template` SET `difficulty_entry_1`=57703, `difficulty_entry_2`=57843, `difficulty_entry_3`=57844 WHERE `entry`=56848;
UPDATE `creature_template` SET `difficulty_entry_1`=57702, `difficulty_entry_2`=57841, `difficulty_entry_3`=57842 WHERE `entry`=56854;
UPDATE `creature_template` SET `difficulty_entry_1`=57704, `difficulty_entry_2`=57717, `difficulty_entry_3`=57718 WHERE `entry`=56923;
UPDATE `creature_template` SET `difficulty_entry_1`=55696, `difficulty_entry_2`=55697, `difficulty_entry_3`=55698 WHERE `entry`=55695;
UPDATE `creature_template` SET `DamageModifier`=22, `mechanic_immune_mask`=650854271 WHERE `entry` IN (55265, 57773, 55308, 55312, 55689, 55294, 56427);
UPDATE `creature_template` SET `unit_flags`=64 WHERE `entry` IN (55308, 55312, 55689, 57773);

-- Adds do not have a damage modifier yet, the values follow the other creatures of the raid
UPDATE `creature_template` SET `DamageModifier`=12 WHERE `entry` IN (55417, 55418, 56700);
UPDATE `creature_template` SET `DamageModifier`=6 WHERE `entry` IN (55416, 56265);

-- Morchok
UPDATE `creature_template` SET `ScriptName`='boss_morchok', `AIName`='' WHERE `entry` IN (55265);
UPDATE `creature_template` SET `ScriptName`='npc_morchok_kohcrom', `AIName`='' WHERE `entry` IN (57773);
UPDATE `creature_template` SET `ScriptName`='npc_morchok_resonating_crystal', `AIName`='' WHERE `entry` IN (55346);
UPDATE `creature_template` SET `ScriptName`='npc_morchok_earthen_vortex', `AIName`='' WHERE `entry` IN (55723);
DELETE FROM `creature_text` WHERE `CreatureID`=55265;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55265, 0, 0, 'You seek to halt an avalanche. I will bury you.', 14, 0, 100, 0, 0, 26268, 56456, 0, 'Morchok'),
(55265, 1, 0, 'Impossible. This cannot be. The tower... must... fall...', 14, 0, 100, 0, 0, 26269, 56458, 0, 'Morchok'),
(55265, 2, 0, 'I am unstoppable.', 14, 0, 100, 0, 0, 26285, 56459, 0, 'Morchok'),
(55265, 2, 1, 'It was inevitable.', 14, 0, 100, 0, 0, 26286, 56460, 0, 'Morchok'),
(55265, 2, 2, 'Ground to dust.', 14, 0, 100, 0, 0, 26287, 56461, 0, 'Morchok'),
(55265, 3, 0, 'The stone calls...', 14, 0, 100, 0, 0, 26274, 56462, 0, 'Morchok'),
(55265, 3, 1, 'The ground shakes...', 14, 0, 100, 0, 0, 26275, 56463, 0, 'Morchok'),
(55265, 3, 2, 'The rocks tremble...', 14, 0, 100, 0, 0, 26276, 56465, 0, 'Morchok'),
(55265, 3, 3, 'The surface quakes...', 14, 0, 100, 0, 0, 26277, 56466, 0, 'Morchok'),
(55265, 4, 0, '...and the black blood of the earth consumes you.', 14, 0, 100, 0, 0, 26278, 56467, 0, 'Morchok'),
(55265, 4, 1, '...and there is no escape from the Old Gods.', 14, 0, 100, 0, 0, 26279, 56468, 0, 'Morchok'),
(55265, 4, 2, '...and the rage of the true gods follows.', 14, 0, 100, 0, 0, 26280, 56469, 0, 'Morchok'),
(55265, 4, 3, '...and you drown in the hate of The Master.', 14, 0, 100, 0, 0, 26281, 56470, 0, 'Morchok'),
(55265, 5, 0, 'Flee, and die.', 14, 0, 100, 0, 0, 26283, 56471, 0, 'Morchok'),
(55265, 5, 1, 'Run, and perish.', 14, 0, 100, 0, 0, 26284, 56472, 0, 'Morchok'),
(55265, 6, 0, 'You thought to fight me alone? The earth splits to swallow and crush you.', 14, 0, 100, 0, 0, 26288, 56457, 0, 'Morchok'),
(55265, 7, 0, '%s summons a Resonating Crystal!', 41, 0, 100, 0, 0, 0, 54353, 0, 'Morchok'),
(55265, 8, 0, 'No mortal shall turn me from my task.', 14, 0, 100, 0, 0, 26282, 56455, 0, 'Morchok');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_morchok_stomp', 'spell_morchok_resonating_crystal_targeting', 'spell_morchok_resonating_crystal_explosion', 'spell_morchok_earthen_vortex', 'spell_morchok_falling_fragments', 'spell_morchok_black_blood_of_the_earth');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(103414, 'spell_morchok_stomp'),
(108571, 'spell_morchok_stomp'),
(109033, 'spell_morchok_stomp'),
(109034, 'spell_morchok_stomp'),
(103528, 'spell_morchok_resonating_crystal_targeting'),
(103545, 'spell_morchok_resonating_crystal_explosion'),
(108572, 'spell_morchok_resonating_crystal_explosion'),
(110040, 'spell_morchok_resonating_crystal_explosion'),
(110041, 'spell_morchok_resonating_crystal_explosion'),
(103821, 'spell_morchok_earthen_vortex'),
(110045, 'spell_morchok_earthen_vortex'),
(110046, 'spell_morchok_earthen_vortex'),
(110047, 'spell_morchok_earthen_vortex'),
(103176, 'spell_morchok_falling_fragments'),
(103785, 'spell_morchok_black_blood_of_the_earth'),
(108570, 'spell_morchok_black_blood_of_the_earth'),
(110287, 'spell_morchok_black_blood_of_the_earth'),
(110288, 'spell_morchok_black_blood_of_the_earth');

-- Warlord Zon'ozz
UPDATE `creature_template` SET `ScriptName`='boss_warlord_zonozz', `AIName`='' WHERE `entry` IN (55308);
UPDATE `creature_template` SET `ScriptName`='npc_zonozz_void_of_the_unmaking', `AIName`='' WHERE `entry` IN (55334);
UPDATE `creature_template` SET `ScriptName`='npc_zonozz_tentacle_of_gorath', `AIName`='' WHERE `entry` IN (55416, 55417, 55418);
DELETE FROM `smart_scripts` WHERE `entryorguid`=55418 AND `source_type`=0;
UPDATE `creature_template` SET `unit_flags`=33554432 WHERE `entry`=55334;
DELETE FROM `creature_text` WHERE `CreatureID`=55308;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55308, 0, 0, 'Zzof Shuul\'wah. Thoq fssh N\'Zoth!', 14, 0, 100, 0, 0, 26335, 56756, 0, 'Warlord Zon\'ozz'),
(55308, 1, 0, 'Victory for Deathwing. For the glory of N\'Zoth!', 15, 0, 100, 0, 0, 0, 56757, 0, 'Warlord Zon\'ozz'),
(55308, 2, 0, 'Uovssh thyzz... qwaz...', 14, 0, 100, 0, 0, 26336, 56764, 0, 'Warlord Zon\'ozz'),
(55308, 3, 0, 'To have waited so long... for this...', 15, 0, 100, 0, 0, 0, 56765, 0, 'Warlord Zon\'ozz'),
(55308, 4, 0, 'Gul\'kafh an\'qov N\'Zoth.', 14, 0, 100, 0, 0, 26345, 56785, 0, 'Warlord Zon\'ozz'),
(55308, 5, 0, 'Gaze into the heart of N\'Zoth.', 15, 0, 100, 0, 0, 0, 56786, 0, 'Warlord Zon\'ozz'),
(55308, 6, 0, 'N\'Zoth ga zyqtahg iilth.', 14, 0, 100, 0, 0, 26344, 56787, 0, 'Warlord Zon\'ozz'),
(55308, 7, 0, 'The will of N\'Zoth corrupts you.', 15, 0, 100, 0, 0, 0, 56788, 0, 'Warlord Zon\'ozz'),
(55308, 8, 0, 'Sk\'magg yawifk hoq.', 14, 0, 100, 0, 0, 26340, 56789, 0, 'Warlord Zon\'ozz'),
(55308, 9, 0, 'Your suffering strengthens me.', 15, 0, 100, 0, 0, 0, 56790, 0, 'Warlord Zon\'ozz'),
(55308, 10, 0, 'Sk\'uuyat guulphg hoq.', 14, 0, 100, 0, 0, 26342, 56795, 0, 'Warlord Zon\'ozz'),
(55308, 11, 0, 'Your agony sustains me.', 15, 0, 100, 0, 0, 0, 56798, 0, 'Warlord Zon\'ozz'),
(55308, 12, 0, 'Sk\'shgn eqnizz hoq.', 14, 0, 100, 0, 0, 26343, 56799, 0, 'Warlord Zon\'ozz'),
(55308, 13, 0, 'Your fear drives me.', 15, 0, 100, 0, 0, 0, 56800, 0, 'Warlord Zon\'ozz'),
(55308, 14, 0, 'Sk\'tek agth nuq N\'Zoth yyqzz.', 14, 0, 100, 0, 0, 26338, 56778, 0, 'Warlord Zon\'ozz'),
(55308, 15, 0, 'Your skulls shall adorn N\'Zoth\'s writhing throne.', 15, 0, 100, 0, 0, 0, 56779, 0, 'Warlord Zon\'ozz'),
(55308, 16, 0, 'Sk\'yahf agth huqth N\'Zoth qornaus.', 14, 0, 100, 0, 0, 26339, 56780, 0, 'Warlord Zon\'ozz'),
(55308, 17, 0, 'Your souls shall sate N\'Zoth\'s endless hunger.', 15, 0, 100, 0, 0, 0, 56782, 0, 'Warlord Zon\'ozz'),
(55308, 18, 0, 'Sk\'shuul agth vorzz N\'Zoth naggwa\'fssh.', 14, 0, 100, 0, 0, 26341, 56783, 0, 'Warlord Zon\'ozz'),
(55308, 19, 0, 'Your deaths shall sing of N\'Zoth\'s unending glory.', 15, 0, 100, 0, 0, 0, 56784, 0, 'Warlord Zon\'ozz');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_zonozz_disrupting_shadows', 'spell_zonozz_knock_back', 'spell_zonozz_void_diffusion');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(103434, 'spell_zonozz_disrupting_shadows'),
(104599, 'spell_zonozz_disrupting_shadows'),
(104600, 'spell_zonozz_disrupting_shadows'),
(104601, 'spell_zonozz_disrupting_shadows'),
(103948, 'spell_zonozz_knock_back'),
(108342, 'spell_zonozz_knock_back'),
(108343, 'spell_zonozz_knock_back'),
(108344, 'spell_zonozz_knock_back'),
(108794, 'spell_zonozz_knock_back'),
(110384, 'spell_zonozz_knock_back'),
(110383, 'spell_zonozz_knock_back'),
(110382, 'spell_zonozz_knock_back'),
(103527, 'spell_zonozz_void_diffusion'),
(104605, 'spell_zonozz_void_diffusion'),
(108345, 'spell_zonozz_void_diffusion'),
(108346, 'spell_zonozz_void_diffusion');

-- Yor'sahj the Unsleeping
UPDATE `creature_template` SET `ScriptName`='boss_yorsahj_the_unsleeping', `AIName`='' WHERE `entry` IN (55312);
UPDATE `creature_template` SET `ScriptName`='npc_yorsahj_globule', `AIName`='' WHERE `entry` IN (55862, 55863, 55864, 55865, 55866, 55867);
UPDATE `creature_template` SET `ScriptName`='npc_yorsahj_mana_void', `AIName`='' WHERE `entry` IN (56231);
UPDATE `creature_template` SET `ScriptName`='npc_yorsahj_forgotten_one', `AIName`='' WHERE `entry` IN (56265);
DELETE FROM `creature_text` WHERE `CreatureID`=55312;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55312, 0, 0, 'Iilth qi\'uothk shn\'ma yeh\'glu Shath\'Yar! H\'IWN IILTH!', 14, 0, 100, 0, 0, 26326, 56804, 0, 'Yor\'sahj the Unsleeping'),
(55312, 1, 0, 'You will drown in the blood of the Old Gods! ALL OF YOU!', 15, 0, 100, 0, 0, 0, 56805, 0, 'Yor\'sahj the Unsleeping'),
(55312, 2, 0, 'Ez, Shuul\'wah! Sk\'woth\'gl yu\'gaz yoh\'ghyl iilth!', 14, 0, 100, 0, 0, 26327, 56806, 0, 'Yor\'sahj the Unsleeping'),
(55312, 3, 0, 'O, Deathwing! Your faithful servant has failed you!', 15, 0, 100, 0, 0, 0, 56808, 0, 'Yor\'sahj the Unsleeping'),
(55312, 4, 0, 'KYTH ag\'xig yyg\'far IIQAATH ONGG!', 14, 0, 100, 0, 0, 26332, 56816, 0, 'Yor\'sahj the Unsleeping'),
(55312, 5, 0, 'SEE how we pour from the CURSED EARTH!', 15, 0, 100, 0, 0, 0, 56817, 0, 'Yor\'sahj the Unsleeping'),
(55312, 6, 0, 'UULL lwhuk H\'IWN!', 14, 0, 100, 0, 0, 26333, 56818, 0, 'Yor\'sahj the Unsleeping'),
(55312, 7, 0, 'The DARKNESS devours ALL!', 15, 0, 100, 0, 0, 0, 56819, 0, 'Yor\'sahj the Unsleeping'),
(55312, 8, 0, 'Awtgsshu LWHUK iilth!', 14, 0, 100, 0, 0, 26334, 56820, 0, 'Yor\'sahj the Unsleeping'),
(55312, 9, 0, 'Corruption CONSUMES you!', 15, 0, 100, 0, 0, 0, 56821, 0, 'Yor\'sahj the Unsleeping'),
(55312, 10, 0, 'Sk\'yahf qi\'plahf PH\'MAGG!', 14, 0, 100, 0, 0, 26329, 56809, 0, 'Yor\'sahj the Unsleeping'),
(55312, 11, 0, 'Your soul will know ENDLESS TORMENT!', 15, 0, 100, 0, 0, 0, 56810, 0, 'Yor\'sahj the Unsleeping'),
(55312, 12, 0, 'H\'iwn zaix Shuul\'wah, PHQUATHI!', 14, 0, 100, 0, 0, 26330, 56811, 0, 'Yor\'sahj the Unsleeping'),
(55312, 13, 0, 'All praise Deathwing, THE DESTROYER!', 15, 0, 100, 0, 0, 0, 56812, 0, 'Yor\'sahj the Unsleeping'),
(55312, 14, 0, 'Shkul an\'zig qvsakf KSSH\'GA, ag\'THYZAK agthu!', 14, 0, 100, 0, 0, 26331, 56814, 0, 'Yor\'sahj the Unsleeping'),
(55312, 15, 0, 'From its BLEAKEST DEPTHS, we RECLAIM this world!', 15, 0, 100, 0, 0, 0, 56815, 0, 'Yor\'sahj the Unsleeping'),
(55312, 16, 0, '%s calls upon the |cFF9932CD|Hspell:104896|h[Purple]|h|r, |cFF088A08|Hspell:104898|h[Green]|h|r, and |cFF0080FF|Hspell:104900|h[Blue]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 54969, 0, 'Yor\'sahj the Unsleeping'),
(55312, 17, 0, '%s calls upon the |cFF9932CD|Hspell:104896|h[Purple]|h|r, |cFF088A08|Hspell:104898|h[Green]|h|r, |cFF424242|Hspell:104894|h[Black]|h|r, and |cFF0080FF|Hspell:104900|h[Blue]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 56561, 0, 'Yor\'sahj the Unsleeping'),
(55312, 18, 0, '%s calls upon the |cFF088A08|Hspell:104898|h[Green]|h|r, |cFFFF0404|Hspell:104897|h[Red]|h|r, and |cFF424242|Hspell:104894|h[Black]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 54978, 0, 'Yor\'sahj the Unsleeping'),
(55312, 19, 0, '%s calls upon the |cFF088A08|Hspell:104898|h[Green]|h|r, |cFFFF0404|Hspell:104897|h[Red]|h|r, |cFF0080FF|Hspell:104900|h[Blue]|h|r, and |cFF424242|Hspell:104894|h[Black]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 56562, 0, 'Yor\'sahj the Unsleeping'),
(55312, 20, 0, '%s calls upon the |cFF088A08|Hspell:104898|h[Green]|h|r, |cFFFFA901|Hspell:104901|h[Yellow]|h|r, and |cFFFF0404|Hspell:104897|h[Red]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 54980, 0, 'Yor\'sahj the Unsleeping'),
(55312, 21, 0, '%s calls upon the |cFF088A08|Hspell:104898|h[Green]|h|r, |cFFFFA901|Hspell:104901|h[Yellow]|h|r, |cFF424242|Hspell:104894|h[Black]|h|r, and |cFFFF0404|Hspell:104897|h[Red]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 56563, 0, 'Yor\'sahj the Unsleeping'),
(55312, 22, 0, '%s calls upon the |cFF9932CD|Hspell:104896|h[Purple]|h|r, |cFF0080FF|Hspell:104900|h[Blue]|h|r, and |cFFFFA901|Hspell:104901|h[Yellow]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 54982, 0, 'Yor\'sahj the Unsleeping'),
(55312, 23, 0, '%s calls upon the |cFF0080FF|Hspell:104900|h[Blue]|h|r, |cFF9932CD|Hspell:104896|h[Purple]|h|r, |cFF088A08|Hspell:104898|h[Green]|h|r, and |cFFFFA901|Hspell:104901|h[Yellow]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 56564, 0, 'Yor\'sahj the Unsleeping'),
(55312, 24, 0, '%s calls upon the |cFF0080FF|Hspell:104900|h[Blue]|h|r, |cFF424242|Hspell:104894|h[Black]|h|r, and |cFFFFA901|Hspell:104901|h[Yellow]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 54983, 0, 'Yor\'sahj the Unsleeping'),
(55312, 25, 0, '%s calls upon the |cFF0080FF|Hspell:104900|h[Blue]|h|r, |cFF424242|Hspell:104894|h[Black]|h|r, |cFF9932CD|Hspell:104896|h[Purple]|h|r, and |cFFFFA901|Hspell:104901|h[Yellow]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 56565, 0, 'Yor\'sahj the Unsleeping'),
(55312, 26, 0, '%s calls upon the |cFF9932CD|Hspell:104896|h[Purple]|h|r, |cFFFF0404|Hspell:104897|h[Red]|h|r, and |cFF424242|Hspell:104894|h[Black]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 54984, 0, 'Yor\'sahj the Unsleeping'),
(55312, 27, 0, '%s calls upon the |cFF9932CD|Hspell:104896|h[Purple]|h|r, |cFFFF0404|Hspell:104897|h[Red]|h|r, |cFFFFA901|Hspell:104901|h[Yellow]|h|r, and |cFF424242|Hspell:104894|h[Black]|h|r Bloods of Shu\'ma!', 41, 0, 100, 0, 0, 0, 56560, 0, 'Yor\'sahj the Unsleeping');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_yorsahj_searing_blood', 'spell_yorsahj_deep_corruption', 'spell_yorsahj_deep_corruption_stack');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(105033, 'spell_yorsahj_searing_blood'),
(108356, 'spell_yorsahj_searing_blood'),
(108357, 'spell_yorsahj_searing_blood'),
(108358, 'spell_yorsahj_searing_blood'),
(105171, 'spell_yorsahj_deep_corruption'),
(103628, 'spell_yorsahj_deep_corruption_stack');

-- Hagara the Stormbinder
UPDATE `creature_template` SET `ScriptName`='boss_hagara_the_stormbinder', `AIName`='' WHERE `entry` IN (55689);
UPDATE `creature_template` SET `ScriptName`='npc_hagara_ice_tomb', `AIName`='' WHERE `entry` IN (55695);
UPDATE `creature_template` SET `ScriptName`='npc_hagara_ice_lance', `AIName`='' WHERE `entry` IN (56108);
UPDATE `creature_template` SET `ScriptName`='npc_hagara_collapsing_icicle', `AIName`='' WHERE `entry` IN (57867);
DELETE FROM `creature_text` WHERE `CreatureID`=55689;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55689, 0, 0, 'Swagger all you like; you pups don\'t stand a chance. Flee now, while you can.', 14, 0, 100, 0, 0, 26251, 55646, 0, 'Hagara the Stormbinder'),
(55689, 1, 0, 'You cross the Stormbinder! I\'ll slaughter you all.', 14, 0, 100, 0, 0, 26227, 55647, 0, 'Hagara the Stormbinder'),
(55689, 2, 0, 'You can\'t outrun the storm.', 14, 0, 100, 0, 0, 26247, 55654, 0, 'Hagara the Stormbinder'),
(55689, 2, 1, 'Die beneath the ice.', 14, 0, 100, 0, 0, 26248, 55655, 0, 'Hagara the Stormbinder'),
(55689, 3, 0, 'Suffer the storm\'s wrath!', 14, 0, 100, 0, 0, 26252, 55656, 0, 'Hagara the Stormbinder'),
(55689, 3, 1, 'Thunder and lightning dance at my call!', 14, 0, 100, 0, 0, 26253, 55657, 0, 'Hagara the Stormbinder'),
(55689, 4, 0, 'Stay, pup.', 14, 0, 100, 0, 0, 26249, 55652, 0, 'Hagara the Stormbinder'),
(55689, 4, 1, 'Hold still.', 14, 0, 100, 0, 0, 26250, 55653, 0, 'Hagara the Stormbinder'),
(55689, 5, 0, 'You face more than my axes, this close.', 14, 0, 100, 0, 0, 26244, 55658, 0, 'Hagara the Stormbinder'),
(55689, 5, 1, 'See what becomes of those who stand before me!', 14, 0, 100, 0, 0, 26245, 55659, 0, 'Hagara the Stormbinder'),
(55689, 5, 2, 'Feel a chill up your spine...?', 14, 0, 100, 0, 0, 26246, 55660, 0, 'Hagara the Stormbinder'),
(55689, 6, 0, 'The time I spent binding that, WASTED!', 14, 0, 100, 0, 0, 26235, 55661, 0, 'Hagara the Stormbinder'),
(55689, 6, 1, 'Enough!', 14, 0, 100, 0, 0, 26237, 55662, 0, 'Hagara the Stormbinder'),
(55689, 6, 2, 'You\'ll PAY for that.', 14, 0, 100, 0, 0, 26236, 55663, 0, 'Hagara the Stormbinder'),
(55689, 6, 3, 'Aughhhh!', 14, 0, 100, 0, 0, 26238, 55664, 0, 'Hagara the Stormbinder'),
(55689, 6, 4, 'Again?!', 14, 0, 100, 0, 0, 26239, 55665, 0, 'Hagara the Stormbinder'),
(55689, 6, 5, 'Impudent pup!', 14, 0, 100, 0, 0, 26240, 55666, 0, 'Hagara the Stormbinder'),
(55689, 7, 0, 'The one remaining is still enough to finish you.', 14, 0, 100, 0, 0, 26241, 55667, 0, 'Hagara the Stormbinder'),
(55689, 8, 0, 'What are you doing?', 14, 0, 100, 0, 0, 26228, 55668, 0, 'Hagara the Stormbinder'),
(55689, 8, 1, 'You\'re toying with death.', 14, 0, 100, 0, 0, 26229, 55669, 0, 'Hagara the Stormbinder'),
(55689, 8, 2, 'You think you can play with my lightning?', 14, 0, 100, 0, 0, 26230, 55670, 0, 'Hagara the Stormbinder'),
(55689, 8, 3, 'Impossible!', 14, 0, 100, 0, 0, 26231, 55671, 0, 'Hagara the Stormbinder'),
(55689, 8, 4, 'No! More... lightning...', 14, 0, 100, 0, 0, 26233, 55672, 0, 'Hagara the Stormbinder'),
(55689, 8, 5, 'Enough of your games! You won\'t live to do it again.', 14, 0, 100, 0, 0, 26232, 55673, 0, 'Hagara the Stormbinder'),
(55689, 9, 0, 'You should have run, dog.', 14, 0, 100, 0, 0, 26255, 55648, 0, 'Hagara the Stormbinder'),
(55689, 9, 1, 'Feh!', 14, 0, 100, 0, 0, 26254, 55649, 0, 'Hagara the Stormbinder'),
(55689, 9, 2, 'Down, pup.', 14, 0, 100, 0, 0, 26256, 55650, 0, 'Hagara the Stormbinder'),
(55689, 9, 3, 'A waste of my time.', 14, 0, 100, 0, 0, 26257, 55651, 0, 'Hagara the Stormbinder'),
(55689, 10, 0, 'Cowards! You pack of weakling... dogs...', 14, 0, 100, 0, 0, 26243, 55715, 0, 'Hagara the Stormbinder'),
(55689, 11, 0, 'A conducting crystal overloads!', 41, 0, 100, 0, 0, 0, 54780, 0, 'Hagara the Stormbinder');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_hagara_focused_assault', 'spell_hagara_ice_tomb', 'spell_hagara_ice_tomb_missile', 'spell_hagara_ice_tomb_stun', 'spell_hagara_ice_lance_targeting', 'spell_hagara_ice_lance_target', 'spell_hagara_icicle', 'spell_hagara_frostflake', 'spell_hagara_storm_pillar');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(107851, 'spell_hagara_focused_assault'),
(110898, 'spell_hagara_focused_assault'),
(110899, 'spell_hagara_focused_assault'),
(110900, 'spell_hagara_focused_assault'),
(104448, 'spell_hagara_ice_tomb'),
(104449, 'spell_hagara_ice_tomb_missile'),
(104451, 'spell_hagara_ice_tomb_stun'),
(105298, 'spell_hagara_ice_lance_targeting'),
(105285, 'spell_hagara_ice_lance_target'),
(109315, 'spell_hagara_icicle'),
(109325, 'spell_hagara_frostflake'),
(109557, 'spell_hagara_storm_pillar');

-- Ultraxion
UPDATE `creature_template` SET `ScriptName`='boss_ultraxion', `AIName`='' WHERE `entry` IN (55294);
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_thrall_summit', `AIName`='' WHERE `entry` IN (56667);
UPDATE `gameobject_template` SET `ScriptName`='go_ultraxion_aspect_gift' WHERE `entry` IN (209873, 209874, 209875);
DELETE FROM `creature_text` WHERE `CreatureID`=55294;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55294, 0, 0, 'I am the beginning of the end...the shadow which blots out the sun...the bell which tolls your doom...', 14, 0, 100, 0, 0, 26317, 55320, 3, 'Ultraxion'),
(55294, 1, 0, 'For this moment ALONE was I made. Look upon your death, mortals, and despair!', 14, 0, 100, 0, 0, 26318, 55323, 3, 'Ultraxion'),
(55294, 2, 0, 'Now is the hour of twilight!', 14, 0, 100, 0, 0, 26314, 55329, 3, 'Ultraxion'),
(55294, 3, 0, 'Fall before Ultraxion!', 14, 0, 100, 0, 0, 26319, 55331, 3, 'Ultraxion'),
(55294, 3, 1, 'You have no hope!', 14, 0, 100, 0, 0, 26320, 55332, 3, 'Ultraxion'),
(55294, 3, 2, 'Hahahahaha!', 14, 0, 100, 0, 0, 26321, 55333, 3, 'Ultraxion'),
(55294, 4, 0, 'Lord Deathwing, your gift...it is too much! I am...rrrraaaaagghhh!!', 14, 0, 100, 0, 0, 26324, 55335, 3, 'Ultraxion'),
(55294, 4, 1, 'Through the pain and fire my hatred burns!', 14, 0, 100, 0, 0, 26325, 55336, 3, 'Ultraxion'),
(55294, 5, 0, 'I WILL DRAG YOU WITH ME INTO FLAME AND DARKNESS!', 14, 0, 100, 0, 0, 26315, 55337, 3, 'Ultraxion'),
(55294, 6, 0, 'But...but...I am...Ul...trax...ionnnnnn...', 14, 0, 100, 0, 0, 26316, 55330, 3, 'Ultraxion'),
(55294, 7, 0, 'Use the Heroic Will ability to avoid Hour of Twilight and Fading Light!', 41, 0, 100, 0, 0, 0, 57115, 3, 'Ultraxion'),
(55294, 8, 0, '|TInterface\\Icons\\spell_shadow_twilight.blp:20|t Ultraxion begins casting |cFF9900CC|Hspell:106371|h[Hour of Twilight]|h|r!', 41, 0, 100, 0, 0, 0, 56545, 3, 'Ultraxion'),
(55294, 9, 0, '|TInterface\\Icons\\spell_fire_twilightimmolation.blp:20|t Ultraxion becomes |cFF9900CC|Hspell:106373|h[More Unstable]|h|r!', 41, 0, 100, 0, 0, 0, 55343, 3, 'Ultraxion'),
(55294, 10, 0, '|TInterface\\Icons\\spell_fire_twilightimmolation.blp:20|t Ultraxion reaches |cFF9900CC|Hspell:106395|h[Maximum Instability]|h|r!', 41, 0, 100, 0, 0, 0, 55345, 3, 'Ultraxion'),
(55294, 11, 0, '|TInterface\\Icons\\spell_fire_twilightcano.blp:20|t Ultraxion\'s instability is causing a massive |cFF9900CC|Hspell:106388|h[Twilight Eruption]|h|r!', 41, 0, 100, 0, 0, 0, 55344, 3, 'Ultraxion'),
(55294, 12, 0, 'The shield surrounding the Aspects is destroyed by Ultraxion\'s attack!', 41, 0, 100, 0, 0, 0, 55406, 3, 'Ultraxion'),
(55294, 13, 0, 'The final shred of light fades, and with it, your pitiful mortal existence!', 14, 0, 100, 0, 0, 26323, 55334, 3, 'Ultraxion');
DELETE FROM `creature_text` WHERE `CreatureID`=56667;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56667, 0, 0, 'Heroes, we must place this burden on your shoulders once again.  You must protect us from Deathwing\'s forces while we imbue the Soul with the powers of the great Aspects of Azeroth.', 12, 0, 100, 0, 0, 0, 56523, 3, 'Thrall'),
(56667, 1, 0, 'Strength of the Earth, hear my call! Shield them in this dark hour, the last defenders of Azeroth!', 14, 0, 100, 0, 0, 25907, 55324, 3, 'Thrall'),
(56667, 2, 0, '|TInterface\\Icons\\inv_misc_head_dragon_black.blp:20|t Thrall imbues the tanks with the strength of the earth! You are the |cFF9900CC|Hspell:106218|h[Last Defender of Azeroth]|h|r!', 41, 0, 100, 0, 0, 0, 55342, 3, 'Thrall'),
(56667, 3, 0, 'Taretha...  Cairne...  Aggra...  I will not fail you.  I will not fail this world!', 14, 0, 100, 0, 0, 25908, 56531, 3, 'Thrall');
DELETE FROM `creature_text` WHERE `CreatureID`=56630;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56630, 0, 0, 'Take heart, heroes, life will always blossom from the darkest soil!', 14, 0, 100, 0, 0, 26506, 55325, 3, 'Alexstrasza'),
(56630, 1, 0, '|TInterface\\Icons\\inv_misc_head_dragon_01.blp:20|t Alexstrasza summons forth the |cFFFF0000|Hspell:105896|h[Gift of Life]|h|r!', 41, 0, 100, 0, 0, 0, 55338, 3, 'Alexstrasza'),
(56630, 2, 0, 'It is done! Our power now resides within the Dragon Soul! Our fate lies with you, Earth-Warder!', 14, 0, 100, 0, 0, 26507, 56530, 3, 'Alexstrasza');
DELETE FROM `creature_text` WHERE `CreatureID`=56665;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56665, 0, 0, 'In dreams, we may overcome any obstacle!', 14, 0, 100, 0, 0, 26149, 55326, 3, 'Ysera'),
(56665, 1, 0, '|TInterface\\Icons\\inv_misc_head_dragon_green.blp:20|t Ysera summons forth the |cFF00CC00|Hspell:105900|h[Essence of Dreams]|h|r!', 41, 0, 100, 0, 0, 0, 55339, 3, 'Ysera'),
(56665, 2, 0, 'I sense a great disturbance in the balance approaching. The chaos of it burns my mind!', 14, 0, 100, 0, 0, 26148, 55321, 3, 'Ysera');
DELETE FROM `creature_text` WHERE `CreatureID`=56664;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56664, 0, 0, 'Winds of the arcane be at their backs, and refresh them in this hour of darkness!', 14, 0, 100, 0, 0, 26267, 55327, 3, 'Kalecgos'),
(56664, 1, 0, '|TInterface\\Icons\\inv_misc_head_dragon_blue.blp:20|t Kalecgos summons forth the |cFF0000FF|Hspell:105903|h[Source of Magic]|h|r!', 41, 0, 100, 0, 0, 0, 55340, 3, 'Kalecgos');
DELETE FROM `creature_text` WHERE `CreatureID`=56666;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56666, 0, 0, 'The cycle of time brings an end to all things.', 14, 0, 100, 0, 0, 25954, 55328, 3, 'Nozdormu'),
(56666, 1, 0, '|TInterface\\Icons\\inv_misc_head_dragon_bronze.blp:20|t Nozdormu imbues you with a |cFFFFFF00|Hspell:105984|h[Timeloop]|h|r!', 41, 0, 100, 0, 0, 0, 55341, 3, 'Nozdormu');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_ultraxion_twilight_shift', 'spell_ultraxion_twilight_instability_targeting', 'spell_ultraxion_twilight_instability', 'spell_ultraxion_hour_of_twilight', 'spell_ultraxion_hour_of_twilight_damage', 'spell_ultraxion_fading_light_targeting', 'spell_ultraxion_fading_light', 'spell_ultraxion_essence_of_dreams', 'spell_ultraxion_essence_of_dreams_heal', 'spell_ultraxion_timeloop');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(106368, 'spell_ultraxion_twilight_shift'),
(109176, 'spell_ultraxion_twilight_instability_targeting'),
(106375, 'spell_ultraxion_twilight_instability'),
(109182, 'spell_ultraxion_twilight_instability'),
(109183, 'spell_ultraxion_twilight_instability'),
(109184, 'spell_ultraxion_twilight_instability'),
(106371, 'spell_ultraxion_hour_of_twilight'),
(109415, 'spell_ultraxion_hour_of_twilight'),
(109416, 'spell_ultraxion_hour_of_twilight'),
(109417, 'spell_ultraxion_hour_of_twilight'),
(103327, 'spell_ultraxion_hour_of_twilight_damage'),
(109075, 'spell_ultraxion_fading_light_targeting'),
(110078, 'spell_ultraxion_fading_light_targeting'),
(110079, 'spell_ultraxion_fading_light_targeting'),
(110080, 'spell_ultraxion_fading_light_targeting'),
(105925, 'spell_ultraxion_fading_light'),
(110068, 'spell_ultraxion_fading_light'),
(110069, 'spell_ultraxion_fading_light'),
(110070, 'spell_ultraxion_fading_light'),
(109075, 'spell_ultraxion_fading_light'),
(110078, 'spell_ultraxion_fading_light'),
(110079, 'spell_ultraxion_fading_light'),
(110080, 'spell_ultraxion_fading_light'),
(105900, 'spell_ultraxion_essence_of_dreams'),
(105996, 'spell_ultraxion_essence_of_dreams_heal'),
(105984, 'spell_ultraxion_timeloop');
DELETE FROM `spell_proc` WHERE `SpellId`=105900;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`) VALUES
(105900, 0, 0, 17408, 2, 2);
DELETE FROM `gossip_menu` WHERE `MenuID`=13322;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES
(13322, 18867);
DELETE FROM `gossip_menu_option` WHERE `MenuID`=13322;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`) VALUES
(13322, 0, 0, 'You may begin your ritual, we will defend you.', 56078, 1, 1),
(13322, 1, 0, 'You may continue your ritual, we will defend you.', 56522, 1, 1);

-- Warmaster Blackhorn
UPDATE `creature_template` SET `ScriptName`='boss_warmaster_blackhorn', `AIName`='' WHERE `entry` IN (56427);
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_goriona', `AIName`='' WHERE `entry` IN (56781);
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_twilight_assault_drake', `AIName`='' WHERE `entry` IN (56587, 56855);
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_twilight_elite', `AIName`='' WHERE `entry` IN (56848, 56854);
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_twilight_infiltrator', `AIName`='' WHERE `entry` IN (56922);
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_twilight_sapper', `AIName`='' WHERE `entry` IN (56923);
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_skyfire_harpoon_gun', `AIName`='' WHERE `entry` IN (56681);
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_the_skyfire', `AIName`='' WHERE `entry` IN (56598);
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_twilight_flames', `AIName`='' WHERE `entry` IN (57268);
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_deck_fire', `AIName`='' WHERE `entry` IN (57920);
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_sky_captain_swayze', `AIName`='' WHERE `entry` IN (55870);
UPDATE `creature_template` SET `DamageModifier`=12 WHERE `entry` IN (56781, 56848, 56854);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (57238, 57268);
DELETE FROM `creature_text` WHERE `CreatureID`=56427;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56427, 0, 0, 'Hah! I was hoping you\'d make it this far. You\'d best be ready for a real fight.', 14, 0, 100, 0, 0, 26214, 55442, 3, 'Warmaster Blackhorn'),
(56427, 1, 0, 'You won\'t get near the Master. Dragonriders, attack!', 14, 0, 100, 0, 0, 26210, 55443, 3, 'Warmaster Blackhorn'),
(56427, 2, 0, 'Looks like I\'m doing this myself. Good!', 14, 0, 100, 0, 0, 26212, 55456, 3, 'Warmaster Blackhorn'),
(56427, 3, 0, 'Goriona! Give them hell!', 14, 0, 100, 0, 0, 26219, 55453, 3, 'Warmaster Blackhorn'),
(56427, 4, 0, 'How\'s THIS?', 14, 0, 100, 0, 0, 26221, 55454, 3, 'Warmaster Blackhorn'),
(56427, 4, 1, 'COME ON!', 14, 0, 100, 0, 0, 26222, 55455, 3, 'Warmaster Blackhorn'),
(56427, 5, 0, 'Mess with the bull....', 14, 0, 100, 0, 0, 26215, 55446, 3, 'Warmaster Blackhorn'),
(56427, 5, 1, 'Down you go!', 14, 0, 100, 0, 0, 26217, 55447, 3, 'Warmaster Blackhorn'),
(56427, 5, 2, 'Get up! Oh... weakling!', 14, 0, 100, 0, 0, 26218, 55449, 3, 'Warmaster Blackhorn'),
(56427, 6, 0, 'We\'re flying a little too close. It\'s been a good fight, but I\'m ending it, now.', 14, 0, 100, 0, 0, 26213, 55457, 3, 'Warmaster Blackhorn'),
(56427, 7, 0, 'Well... done, heh. But I wonder if you\'re good enough... to best him.', 14, 0, 100, 0, 0, 26211, 55444, 3, 'Warmaster Blackhorn'),
(56427, 8, 0, '%s siphons vitality from Goriona and attacks with renewed vigor!', 41, 0, 100, 0, 0, 0, 57062, 3, 'Warmaster Blackhorn');
DELETE FROM `creature_text` WHERE `CreatureID`=56781;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56781, 0, 0, '%s screeches in pain and retreats into the swirling clouds.', 41, 0, 100, 0, 0, 0, 56156, 3, 'Goriona'),
(56781, 1, 0, '|Tinterface\\icons\\spell_fire_twilightrainoffire.blp:0|t%s fires a |cFF9900CC|Hspell:110153|h[Broadside]|h|r at the Skyfire!', 41, 0, 100, 0, 0, 0, 57050, 3, 'Goriona');
DELETE FROM `creature_text` WHERE `CreatureID`=56587;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56587, 0, 0, 'Intercept |cFF9900CC|Hspell:107439|h[Twilight Barrage]|h|r to prevent damage to the Skyfire!', 41, 0, 100, 0, 0, 0, 57107, 3, 'Twilight Assault Drake');
DELETE FROM `creature_text` WHERE `CreatureID`=56855;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56855, 0, 0, 'Intercept |cFF9900CC|Hspell:107439|h[Twilight Barrage]|h|r to prevent damage to the Skyfire!', 41, 0, 100, 0, 0, 0, 57107, 3, 'Twilight Assault Drake');
DELETE FROM `creature_text` WHERE `CreatureID`=56922;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56922, 0, 0, 'A drake swoops down to drop a Twilight Sapper onto the deck!', 41, 0, 100, 0, 0, 0, 56264, 3, 'Twilight Infiltrator');
DELETE FROM `creature_text` WHERE `CreatureID`=56598;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(56598, 0, 0, '|Tinterface\\icons\\spell_fire_ragnaros_lavabolt.blp:0|tStructural damage to the Skyfire triggers a sudden |cFFFF0000|Hspell:110095|h[Deck Fire]|h|r!', 41, 0, 100, 0, 0, 0, 57030, 3, 'The Skyfire');
DELETE FROM `creature_text` WHERE `CreatureID`=55870;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(55870, 0, 0, 'All ahead full. Everything depends on our speed! We can\'t let the Destroyer get away.', 14, 0, 100, 0, 0, 26292, 55430, 3, 'Sky Captain Swayze'),
(55870, 1, 0, 'All hands to battle stations; get those monsters away from the ship!', 14, 0, 100, 0, 0, 26294, 55431, 3, 'Sky Captain Swayze'),
(55870, 2, 0, 'Concentrate everything on the armored drake!', 14, 0, 100, 0, 0, 26295, 55433, 3, 'Sky Captain Swayze'),
(55870, 3, 0, 'An enemy sapper\'s breached the engine room!', 14, 0, 100, 0, 0, 26296, 55434, 3, 'Sky Captain Swayze'),
(55870, 4, 0, 'The Skyfire can\'t take much more of this!', 14, 0, 100, 0, 0, 26297, 55435, 3, 'Sky Captain Swayze'),
(55870, 5, 0, 'We\'re going down. Abandon the ship!', 14, 0, 100, 0, 0, 26298, 55436, 3, 'Sky Captain Swayze'),
(55870, 6, 0, 'Our engines are damaged!  We\'re sitting ducks up here!', 14, 0, 100, 0, 0, 26303, 56079, 3, 'Sky Captain Swayze'),
(55870, 7, 0, 'The engines are back online! Full speed ahead! We can\'t let Deathwing escape!', 14, 0, 100, 0, 0, 26304, 55441, 3, 'Sky Captain Swayze'),
(55870, 8, 0, 'The plates! He\'s coming apart! Tear up the plates and we\'ve got a shot at bringing him down!', 14, 0, 100, 0, 0, 26290, 56618, 3, 'Sky Captain Swayze');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_blackhorn_twilight_onslaught', 'spell_blackhorn_twilight_barrage', 'spell_blackhorn_blade_rush', 'spell_blackhorn_vengeance', 'spell_blackhorn_consuming_shroud');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(106401, 'spell_blackhorn_twilight_onslaught'),
(108862, 'spell_blackhorn_twilight_onslaught'),
(109226, 'spell_blackhorn_twilight_onslaught'),
(109227, 'spell_blackhorn_twilight_onslaught'),
(107439, 'spell_blackhorn_twilight_barrage'),
(109203, 'spell_blackhorn_twilight_barrage'),
(109204, 'spell_blackhorn_twilight_barrage'),
(109205, 'spell_blackhorn_twilight_barrage'),
(107595, 'spell_blackhorn_blade_rush'),
(109013, 'spell_blackhorn_blade_rush'),
(109014, 'spell_blackhorn_blade_rush'),
(109015, 'spell_blackhorn_blade_rush'),
(108045, 'spell_blackhorn_vengeance'),
(110214, 'spell_blackhorn_consuming_shroud'),
(110598, 'spell_blackhorn_consuming_shroud');
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (13252, 13341);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`) VALUES
(13252, 0, 0, 'We are the Alliance. We are always ready.', 56305, 1, 1),
(13252, 1, 0, 'We are the Horde. We are always ready.', 56311, 1, 1),
(13341, 0, 0, 'We are the Alliance. We are always ready.', 56305, 1, 1),
(13341, 1, 0, 'We are the Horde. We are always ready.', 56311, 1, 1);

-- Travel between the encounters
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_travel', `AIName`='' WHERE `entry` IN (57287, 57288, 57289, 57377, 57378, 57379, 57443, 57882);
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_tyrygosa', `AIName`='' WHERE `entry` IN (57682);
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_lord_afrasastrasz', `AIName`='' WHERE `entry` IN (55476);
UPDATE `creature_template_addon` SET `auras`=NULL WHERE `entry`=57882;
DELETE FROM `creature_text` WHERE `CreatureID`=57682;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(57682, 0, 0, 'Thank you, sisters, I am renewed.', 14, 0, 100, 0, 0, 26307, 56741, 0, 'Tyrygosa'),
(57682, 1, 0, 'The Old Gods have shown themselves - a tide of darkness sweeps from their gaping maws towards the temple. We MUST buy the aspects more time.', 14, 0, 100, 0, 0, 26308, 56742, 0, 'Tyrygosa'),
(57682, 2, 0, 'The faceless generals, Zon\'ozz and Yor\'sahj, command the enemy legions from within the monstrosities you see on the horizon.', 14, 0, 100, 0, 0, 26309, 56743, 0, 'Tyrygosa'),
(57682, 3, 0, 'You must strike them down if we are to survive long enough to end this. Take flight on the wings of my sisters, they will transport you as close as they dare!', 14, 0, 100, 0, 0, 26310, 56744, 0, 'Tyrygosa'),
(57682, 4, 0, 'A single general remains. You must make haste!', 14, 0, 100, 0, 0, 26311, 56745, 0, 'Tyrygosa'),
(57682, 5, 0, 'The flow of darkness abates. It seems you truly are the heroes of legend.', 14, 0, 100, 0, 0, 26312, 56746, 0, 'Tyrygosa'),
(57682, 6, 0, 'The Aspects have already gathered and await your arrival. Go now!', 14, 0, 100, 0, 0, 26313, 56747, 0, 'Tyrygosa');
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (57287, 57378, 57443, 57882);
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(57287, 109835, 1, 0),
(57378, 108263, 1, 0),
(57443, 108449, 1, 0),
(57882, 108202, 1, 0);
DELETE FROM `gossip_menu_option` WHERE `MenuID`=13411 AND `OptionID` BETWEEN 1 AND 4;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`) VALUES
(13411, 1, 0, 'Take me to the base of Wyrmrest Temple to fight Yor\'sahj and Zon\'ozz.', 56261, 1, 1),
(13411, 2, 0, 'Take me to the summit of Wyrmrest Temple to fight Hagara.', 56260, 1, 1),
(13411, 3, 0, 'Take me to the summit of Wyrmrest Temple to fight Ultraxion.', 56528, 1, 1),
(13411, 4, 0, 'Take me to the deck of The Skyfire to fight Blackhorn.', 56259, 1, 1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=13411 AND `SourceEntry` BETWEEN 1 AND 4;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 13411, 1, 0, 0, 13, 0, 0, 3, 2, 0, 0, 0, '', 'Lord Afrasastrasz - Show gossip option 1 if boss 0 is defeated'),
(15, 13411, 2, 0, 0, 13, 0, 1, 3, 2, 0, 0, 0, '', 'Lord Afrasastrasz - Show gossip option 2 if boss 1 is defeated'),
(15, 13411, 2, 0, 0, 13, 0, 2, 3, 2, 0, 0, 0, '', 'Lord Afrasastrasz - Show gossip option 2 if boss 2 is defeated'),
(15, 13411, 2, 0, 0, 13, 0, 3, 3, 2, 1, 0, 0, '', 'Lord Afrasastrasz - Show gossip option 2 if boss 3 is not defeated'),
(15, 13411, 3, 0, 0, 13, 0, 3, 3, 2, 0, 0, 0, '', 'Lord Afrasastrasz - Show gossip option 3 if boss 3 is defeated'),
(15, 13411, 3, 0, 0, 13, 0, 4, 3, 2, 1, 0, 0, '', 'Lord Afrasastrasz - Show gossip option 3 if boss 4 is not defeated'),
(15, 13411, 4, 0, 0, 13, 0, 4, 3, 2, 0, 0, 0, '', 'Lord Afrasastrasz - Show gossip option 4 if boss 4 is defeated');

-- Spine of Deathwing
UPDATE `creature_template` SET `ScriptName`='boss_spine_of_deathwing', `AIName`='' WHERE `entry` IN (53879);
UPDATE `creature_template` SET `ScriptName`='npc_spine_corruption', `AIName`='' WHERE `entry` IN (53891, 56161, 56162);
UPDATE `creature_template` SET `ScriptName`='npc_spine_spawner', `AIName`='' WHERE `entry` IN (53888);
UPDATE `creature_template` SET `ScriptName`='npc_spine_corrupted_blood', `AIName`='' WHERE `entry` IN (53889);
UPDATE `creature_template` SET `ScriptName`='npc_spine_hideous_amalgamation', `AIName`='' WHERE `entry` IN (53890);
UPDATE `creature_template` SET `ScriptName`='npc_spine_burning_tendons', `AIName`='' WHERE `entry` IN (56341, 56575);
UPDATE `creature_template` SET `mechanic_immune_mask`=650854271 WHERE `entry` IN (53879, 53890, 53891, 56161, 56162, 56341, 56575);
UPDATE `creature_template` SET `DamageModifier`=12 WHERE `entry`=53890;
UPDATE `creature_template` SET `DamageModifier`=4 WHERE `entry`=53889;
DELETE FROM `creature_text` WHERE `CreatureID`=53879;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(53879, 0, 0, 'Ha! I had not realized you fools were still there.', 14, 0, 100, 0, 0, 26351, 56623, 3, 'Deathwing'),
(53879, 1, 0, 'Your efforts are insignificant. I carry you to your deaths.', 14, 0, 100, 0, 0, 26352, 56624, 3, 'Deathwing'),
(53879, 1, 1, 'Cling while you can, "heroes." You and your world are doomed.', 14, 0, 100, 0, 0, 26515, 56625, 3, 'Deathwing'),
(53879, 1, 2, 'Your tenacity is admirable, but pointless. You ride into the jaws of the apocalypse.', 14, 0, 100, 0, 0, 26346, 56626, 3, 'Deathwing'),
(53879, 2, 0, 'You are less than dust, fit only to be brushed from my back.', 14, 0, 100, 0, 0, 26350, 55279, 3, 'Deathwing'),
(53879, 3, 0, '%s feels players on his left side. He\'s about to roll left!', 41, 0, 100, 0, 0, 0, 54875, 3, 'Deathwing'),
(53879, 4, 0, '%s feels players on his right side. He\'s about to roll right!', 41, 0, 100, 0, 0, 0, 54878, 3, 'Deathwing'),
(53879, 5, 0, '%s rolls left!', 41, 0, 100, 0, 0, 0, 54879, 3, 'Deathwing'),
(53879, 6, 0, '%s rolls right!', 41, 0, 100, 0, 0, 0, 54880, 3, 'Deathwing'),
(53879, 7, 0, '%s levels out.', 41, 0, 100, 0, 0, 0, 54894, 3, 'Deathwing'),
(53879, 8, 0, '|c0087CEFA|Hspell:105845|h[Nuclear Blast]|h|r wasn\'t close enough to pry up the plate!', 41, 0, 100, 0, 0, 0, 57109, 3, 'Deathwing');
DELETE FROM `creature_text` WHERE `CreatureID`=53890;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(53890, 0, 0, '|TInterface\\Icons\\inv_gizmo_supersappercharge.blp:20|t%s is casting |c0087CEFA|Hspell:105845|h[Nuclear Blast]|h|r!', 41, 0, 100, 0, 0, 0, 54955, 3, 'Hideous Amalgamation');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_spine_play_movie', 'spell_spine_searing_plasma', 'spell_spine_fiery_grip', 'spell_spine_blood_corruption', 'spell_spine_blood_of_deathwing');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(104574, 'spell_spine_play_movie'),
(109379, 'spell_spine_searing_plasma'),
(105490, 'spell_spine_fiery_grip'),
(109457, 'spell_spine_fiery_grip'),
(109458, 'spell_spine_fiery_grip'),
(109459, 'spell_spine_fiery_grip'),
(106199, 'spell_spine_blood_corruption'),
(106200, 'spell_spine_blood_corruption'),
(106201, 'spell_spine_blood_of_deathwing');

-- Madness of Deathwing
UPDATE `creature_template` SET `ScriptName`='npc_madness_of_deathwing_corrupting_parasite', `AIName`='' WHERE `entry` IN (57479);
UPDATE `creature_template` SET `ScriptName`='npc_madness_of_deathwing_congealing_blood', `AIName`='' WHERE `entry` IN (57798);
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_madness_of_deathwing_corrupting_parasite_targeting', 'spell_madness_of_deathwing_corrupting_parasite', 'spell_madness_of_deathwing_corrupting_parasite_damage', 'spell_madness_of_deathwing_parasitic_backlash', 'spell_madness_of_deathwing_unstable_corruption');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(108597, 'spell_madness_of_deathwing_corrupting_parasite_targeting'),
(108649, 'spell_madness_of_deathwing_corrupting_parasite'),
(108601, 'spell_madness_of_deathwing_corrupting_parasite_damage'),
(108787, 'spell_madness_of_deathwing_parasitic_backlash'),
(108813, 'spell_madness_of_deathwing_unstable_corruption');
-- The second phase and the blistering tentacles existed on 10 player normal only
DELETE FROM `vehicle_template_accessory` WHERE `entry` IN (57969, 58000, 58001);
INSERT INTO `vehicle_template_accessory` (`entry`, `accessory_entry`, `seat_id`, `minion`, `description`, `summontype`, `summontimer`) VALUES
(57969, 57686, 0, 1, 'Deathwing (1) - Deathwing Arm R', 8, 0),
(57969, 57694, 1, 1, 'Deathwing (1) - Deathwing Arm L', 8, 0),
(57969, 57695, 3, 1, 'Deathwing (1) - Deathwing Wing R', 8, 0),
(57969, 57696, 4, 1, 'Deathwing (1) - Deathwing Wing L', 8, 0),
(57969, 57962, 5, 1, 'Deathwing (1) - Deathwing', 8, 0),
(58000, 57686, 0, 1, 'Deathwing (2) - Deathwing Arm R', 8, 0),
(58000, 57694, 1, 1, 'Deathwing (2) - Deathwing Arm L', 8, 0),
(58000, 57695, 3, 1, 'Deathwing (2) - Deathwing Wing R', 8, 0),
(58000, 57696, 4, 1, 'Deathwing (2) - Deathwing Wing L', 8, 0),
(58000, 57962, 5, 1, 'Deathwing (2) - Deathwing', 8, 0),
(58001, 57686, 0, 1, 'Deathwing (3) - Deathwing Arm R', 8, 0),
(58001, 57694, 1, 1, 'Deathwing (3) - Deathwing Arm L', 8, 0),
(58001, 57695, 3, 1, 'Deathwing (3) - Deathwing Wing R', 8, 0),
(58001, 57696, 4, 1, 'Deathwing (3) - Deathwing Wing L', 8, 0),
(58001, 57962, 5, 1, 'Deathwing (3) - Deathwing', 8, 0);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (57969, 58000, 58001);
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(57969, 46598, 1, 0),
(58000, 46598, 1, 0),
(58001, 46598, 1, 0);
UPDATE `creature_template` SET `DamageModifier`=12 WHERE `entry` IN (56471, 56710);
UPDATE `creature_template` SET `DamageModifier`=4 WHERE `entry`=56263;

-- Loot of every difficulty, taken from the items of the dungeon journal
DELETE FROM `reference_loot_template` WHERE `Entry` IN (538790, 538791, 552940, 552941, 552942, 552943, 553080, 553081, 553082, 553083, 553120, 553121, 553122, 553123, 556890, 556891, 556892, 556893, 564270, 564271, 564272, 564273);
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(553080, 77204, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77207, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77208, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77209, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77210, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77211, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77215, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77216, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77228, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77229, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77230, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77231, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77232, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77255, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77257, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77258, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77259, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553080, 77260, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal)'),
(553082, 78173, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal armor token)'),
(553082, 78178, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal armor token)'),
(553082, 78183, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (normal armor token)'),
(553081, 77989, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 77999, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78000, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78001, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78002, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78003, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78387, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78388, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78389, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78390, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78391, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78392, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78393, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78489, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78490, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78491, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78492, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553081, 78493, 0, 0.8, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic)'),
(553083, 78853, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic armor token)'),
(553083, 78854, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic armor token)'),
(553083, 78855, 0, 0, 0, 1, 1, 1, 1, 'Warlord Zon\'ozz (heroic armor token)'),
(553120, 77203, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77206, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77207, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77208, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77209, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77210, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77211, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77217, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77218, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77219, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77228, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77229, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77230, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77231, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77232, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77252, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77253, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553120, 77254, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal)'),
(553122, 78171, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal armor token)'),
(553122, 78176, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal armor token)'),
(553122, 78181, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (normal armor token)'),
(553121, 77990, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 77991, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 77999, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78000, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78001, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78002, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78003, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78401, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78402, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78403, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78404, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78405, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78406, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78489, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78490, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78491, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78492, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553121, 78493, 0, 0.8, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic)'),
(553123, 78856, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic armor token)'),
(553123, 78857, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic armor token)'),
(553123, 78858, 0, 0, 0, 1, 1, 1, 1, 'Yor\'sahj the Unsleeping (heroic armor token)'),
(556890, 77207, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77208, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77209, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77210, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77211, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77220, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77221, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77228, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77229, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77230, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77231, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77232, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77248, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77249, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77250, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 77251, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 78011, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556890, 78012, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal)'),
(556892, 78170, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal armor token)'),
(556892, 78175, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal armor token)'),
(556892, 78180, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (normal armor token)'),
(556891, 77999, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78000, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78001, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78002, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78003, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78413, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78414, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78415, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78416, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78417, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78418, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78419, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78420, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78489, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78490, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78491, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78492, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556891, 78493, 0, 0.8, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic)'),
(556893, 78859, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic armor token)'),
(556893, 78860, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic armor token)'),
(556893, 78861, 0, 0, 0, 1, 1, 1, 1, 'Hagara the Stormbinder (heroic armor token)'),
(564270, 77202, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77207, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77208, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77209, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77210, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77211, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77224, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77225, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77226, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77227, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77228, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77229, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77230, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77231, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77232, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77234, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77239, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77240, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564270, 77241, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal)'),
(564272, 78172, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal armor token)'),
(564272, 78177, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal armor token)'),
(564272, 78182, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (normal armor token)'),
(564271, 77993, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 77999, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78000, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78001, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78002, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78003, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78445, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78446, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78447, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78448, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78449, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78450, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78451, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78452, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78489, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78490, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78491, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78492, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564271, 78493, 0, 0.8, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic)'),
(564273, 78850, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic armor token)'),
(564273, 78851, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic armor token)'),
(564273, 78852, 0, 0, 0, 1, 1, 1, 1, 'Warmaster Blackhorn (heroic armor token)'),
(552940, 77205, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77207, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77208, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77209, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77210, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77211, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77223, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77228, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77229, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77230, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77231, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77232, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77242, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77243, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77244, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77245, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77246, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 77247, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552940, 78013, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal)'),
(552942, 78174, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal armor token)'),
(552942, 78179, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal armor token)'),
(552942, 78184, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (normal armor token)'),
(552941, 77992, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 77999, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78000, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78001, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78002, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78003, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78429, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78430, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78431, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78432, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78433, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78434, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78435, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78436, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78489, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78490, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78491, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78492, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552941, 78493, 0, 0.8, 0, 1, 1, 1, 1, 'Ultraxion (heroic)'),
(552943, 78847, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic armor token)'),
(552943, 78848, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic armor token)'),
(552943, 78849, 0, 0, 0, 1, 1, 1, 1, 'Ultraxion (heroic armor token)'),
(538790, 77197, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538790, 77198, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538790, 77199, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538790, 77200, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538790, 77201, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538790, 77235, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538790, 77236, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538790, 77237, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538790, 77238, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538790, 78357, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (normal)'),
(538791, 77994, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)'),
(538791, 77995, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)'),
(538791, 77996, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)'),
(538791, 77997, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)'),
(538791, 77998, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)'),
(538791, 78461, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)'),
(538791, 78462, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)'),
(538791, 78463, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)'),
(538791, 78464, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)'),
(538791, 78465, 0, 0, 0, 1, 1, 1, 1, 'Spine of Deathwing (heroic)');
DELETE FROM `creature_loot_template` WHERE `Entry` IN (53879, 55294, 55308, 55309, 55310, 55311, 55312, 55313, 55314, 55315, 55689, 56427, 57462, 57699, 57847, 57848, 57955, 57956);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(55308, 553082, 553082, 100, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (10 normal)'),
(55308, 553080, 553080, 100, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (10 normal)'),
(55308, 71998, 0, 78, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (10 normal)'),
(55308, 77952, 0, 89, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (10 normal)'),
(55309, 553082, 553082, 100, 0, 1, 0, 2, 2, 'Warlord Zon\'ozz (25 normal)'),
(55309, 553080, 553080, 100, 0, 1, 0, 3, 3, 'Warlord Zon\'ozz (25 normal)'),
(55309, 71998, 0, 78, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (25 normal)'),
(55309, 77952, 0, 89, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (25 normal)'),
(55310, 553083, 553083, 100, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (10 heroic)'),
(55310, 553081, 553081, 100, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (10 heroic)'),
(55310, 71998, 0, 78, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (10 heroic)'),
(55310, 77952, 0, 89, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (10 heroic)'),
(55311, 553083, 553083, 100, 0, 1, 0, 2, 2, 'Warlord Zon\'ozz (25 heroic)'),
(55311, 553081, 553081, 100, 0, 1, 0, 3, 3, 'Warlord Zon\'ozz (25 heroic)'),
(55311, 71998, 0, 78, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (25 heroic)'),
(55311, 77952, 0, 89, 0, 1, 0, 1, 1, 'Warlord Zon\'ozz (25 heroic)'),
(55312, 553122, 553122, 100, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (10 normal)'),
(55312, 553120, 553120, 100, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (10 normal)'),
(55312, 71998, 0, 73, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (10 normal)'),
(55312, 77952, 0, 83, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (10 normal)'),
(55313, 553122, 553122, 100, 0, 1, 0, 2, 2, 'Yor\'sahj the Unsleeping (25 normal)'),
(55313, 553120, 553120, 100, 0, 1, 0, 3, 3, 'Yor\'sahj the Unsleeping (25 normal)'),
(55313, 71998, 0, 73, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (25 normal)'),
(55313, 77952, 0, 83, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (25 normal)'),
(55314, 553123, 553123, 100, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (10 heroic)'),
(55314, 553121, 553121, 100, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (10 heroic)'),
(55314, 71998, 0, 73, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (10 heroic)'),
(55314, 77952, 0, 83, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (10 heroic)'),
(55315, 553123, 553123, 100, 0, 1, 0, 2, 2, 'Yor\'sahj the Unsleeping (25 heroic)'),
(55315, 553121, 553121, 100, 0, 1, 0, 3, 3, 'Yor\'sahj the Unsleeping (25 heroic)'),
(55315, 71998, 0, 73, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (25 heroic)'),
(55315, 77952, 0, 83, 0, 1, 0, 1, 1, 'Yor\'sahj the Unsleeping (25 heroic)'),
(55689, 556892, 556892, 100, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (10 normal)'),
(55689, 556890, 556890, 100, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (10 normal)'),
(55689, 71998, 0, 94, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (10 normal)'),
(55689, 77952, 0, 100, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (10 normal)'),
(57462, 556892, 556892, 100, 0, 1, 0, 2, 2, 'Hagara the Stormbinder (25 normal)'),
(57462, 556890, 556890, 100, 0, 1, 0, 3, 3, 'Hagara the Stormbinder (25 normal)'),
(57462, 71998, 0, 94, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (25 normal)'),
(57462, 77952, 0, 100, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (25 normal)'),
(57955, 556893, 556893, 100, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (10 heroic)'),
(57955, 556891, 556891, 100, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (10 heroic)'),
(57955, 71998, 0, 94, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (10 heroic)'),
(57955, 77952, 0, 100, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (10 heroic)'),
(57956, 556893, 556893, 100, 0, 1, 0, 2, 2, 'Hagara the Stormbinder (25 heroic)'),
(57956, 556891, 556891, 100, 0, 1, 0, 3, 3, 'Hagara the Stormbinder (25 heroic)'),
(57956, 71998, 0, 94, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (25 heroic)'),
(57956, 77952, 0, 100, 0, 1, 0, 1, 1, 'Hagara the Stormbinder (25 heroic)'),
(56427, 564272, 564272, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (10 normal)'),
(56427, 564270, 564270, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (10 normal)'),
(56427, 71998, 0, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (10 normal)'),
(56427, 77952, 0, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (10 normal)'),
(57699, 564272, 564272, 100, 0, 1, 0, 2, 2, 'Warmaster Blackhorn (25 normal)'),
(57699, 564270, 564270, 100, 0, 1, 0, 3, 3, 'Warmaster Blackhorn (25 normal)'),
(57699, 71998, 0, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (25 normal)'),
(57699, 77952, 0, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (25 normal)'),
(57847, 564273, 564273, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (10 heroic)'),
(57847, 564271, 564271, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (10 heroic)'),
(57847, 71998, 0, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (10 heroic)'),
(57847, 77952, 0, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (10 heroic)'),
(57848, 564273, 564273, 100, 0, 1, 0, 2, 2, 'Warmaster Blackhorn (25 heroic)'),
(57848, 564271, 564271, 100, 0, 1, 0, 3, 3, 'Warmaster Blackhorn (25 heroic)'),
(57848, 71998, 0, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (25 heroic)'),
(57848, 77952, 0, 100, 0, 1, 0, 1, 1, 'Warmaster Blackhorn (25 heroic)');
UPDATE `creature_template` SET `lootid`=`entry` WHERE `entry` IN (55308, 55309, 55310, 55311, 55312, 55313, 55314, 55315, 55689, 56427, 57462, 57699, 57847, 57848, 57955, 57956);
-- Ultraxion and the Spine of Deathwing leave a cache instead of a corpse with loot
UPDATE `creature_template` SET `lootid`=0 WHERE `entry` IN (55294, 53879);
DELETE FROM `gameobject_loot_template` WHERE `Entry` IN (41156, 41159, 41171, 41176, 41191, 41193, 41204, 41206);
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(41156, 552942, 552942, 100, 0, 1, 0, 1, 1, 'Ultraxion (10 normal)'),
(41156, 552940, 552940, 100, 0, 1, 0, 1, 1, 'Ultraxion (10 normal)'),
(41156, 71998, 0, 50, 0, 1, 0, 1, 1, 'Ultraxion (10 normal)'),
(41156, 77952, 0, 15, 0, 1, 0, 1, 1, 'Ultraxion (10 normal)'),
(41171, 552942, 552942, 100, 0, 1, 0, 2, 2, 'Ultraxion (25 normal)'),
(41171, 552940, 552940, 100, 0, 1, 0, 3, 3, 'Ultraxion (25 normal)'),
(41171, 71998, 0, 50, 0, 1, 0, 1, 1, 'Ultraxion (25 normal)'),
(41171, 77952, 0, 15, 0, 1, 0, 1, 1, 'Ultraxion (25 normal)'),
(41191, 552943, 552943, 100, 0, 1, 0, 1, 1, 'Ultraxion (10 heroic)'),
(41191, 552941, 552941, 100, 0, 1, 0, 1, 1, 'Ultraxion (10 heroic)'),
(41191, 71998, 0, 50, 0, 1, 0, 1, 1, 'Ultraxion (10 heroic)'),
(41191, 77952, 0, 15, 0, 1, 0, 1, 1, 'Ultraxion (10 heroic)'),
(41204, 552943, 552943, 100, 0, 1, 0, 2, 2, 'Ultraxion (25 heroic)'),
(41204, 552941, 552941, 100, 0, 1, 0, 3, 3, 'Ultraxion (25 heroic)'),
(41204, 71998, 0, 50, 0, 1, 0, 1, 1, 'Ultraxion (25 heroic)'),
(41204, 77952, 0, 15, 0, 1, 0, 1, 1, 'Ultraxion (25 heroic)'),
(41159, 538790, 538790, 100, 0, 1, 0, 2, 2, 'Spine of Deathwing (10 normal)'),
(41159, 71998, 0, 50, 0, 1, 0, 1, 3, 'Spine of Deathwing (10 normal)'),
(41159, 77952, 0, 15, 0, 1, 0, 1, 3, 'Spine of Deathwing (10 normal)'),
(41176, 538790, 538790, 100, 0, 1, 0, 5, 5, 'Spine of Deathwing (25 normal)'),
(41176, 71998, 0, 50, 0, 1, 0, 1, 3, 'Spine of Deathwing (25 normal)'),
(41176, 77952, 0, 15, 0, 1, 0, 1, 3, 'Spine of Deathwing (25 normal)'),
(41193, 538791, 538791, 100, 0, 1, 0, 2, 2, 'Spine of Deathwing (10 heroic)'),
(41193, 71998, 0, 50, 0, 1, 0, 1, 3, 'Spine of Deathwing (10 heroic)'),
(41193, 77952, 0, 15, 0, 1, 0, 1, 3, 'Spine of Deathwing (10 heroic)'),
(41206, 538791, 538791, 100, 0, 1, 0, 5, 5, 'Spine of Deathwing (25 heroic)'),
(41206, 71998, 0, 50, 0, 1, 0, 1, 3, 'Spine of Deathwing (25 heroic)'),
(41206, 77952, 0, 15, 0, 1, 0, 1, 3, 'Spine of Deathwing (25 heroic)');
-- Morchok: two items were missing and the shared items were as common as his own
DELETE FROM `reference_loot_template` WHERE (`Entry`=552650 AND `Item`=77213) OR (`Entry`=552651 AND `Item`=78369);
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(552650, 77213, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552651, 78369, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)');
UPDATE `reference_loot_template` SET `Chance`=0.8 WHERE `Entry` IN (552650, 552651) AND `Item` IN (77207, 77208, 77209, 77210, 77211, 77228, 77229, 77230, 77231, 77232, 77999, 78000, 78001, 78002, 78003, 78489, 78490, 78491, 78492, 78493);

-- Spawns
SET @CGUID := 396674;
DELETE FROM `creature` WHERE `guid` BETWEEN @CGUID+0 AND @CGUID+16;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `PhaseGroup`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(@CGUID+0, 55308, 967, 5892, 0, 15, 169, 0, -1766, -3034, -182.4, 3.55, 604800, 0, 0),
(@CGUID+1, 55312, 967, 5892, 0, 15, 169, 0, -1769, -1919, -226.3, 1.26, 604800, 0, 0),
(@CGUID+2, 57289, 967, 5892, 0, 15, 169, 0, -1749, -2414, 47.4, 2.62, 300, 0, 0),
(@CGUID+3, 57288, 967, 5892, 0, 15, 169, 0, -1749, -2372, 47.4, 3.66, 300, 0, 0),
(@CGUID+4, 57287, 967, 5892, 0, 15, 169, 0, -1750, -2393, 47.4, 3.14, 300, 0, 0),
(@CGUID+5, 57377, 967, 5892, 0, 15, 169, 0, -1816, -2396.5, 343.6, 0.05, 300, 0, 0),
(@CGUID+6, 57378, 967, 5892, 0, 15, 169, 0, -1786, -2363.5, 343.5, 4.71, 300, 0, 0),
(@CGUID+7, 57882, 967, 5892, 0, 15, 169, 0, -1741, -2999, -180.4, 4.09, 300, 0, 0),
(@CGUID+8, 57882, 967, 5892, 0, 15, 169, 0, -1739, -1889, -226.1, 3.93, 300, 0, 0),
(@CGUID+9, 57379, 967, 5892, 0, 15, 169, 0, 13628, 13603, 123.5, 2.5, 300, 0, 0),
(@CGUID+10, 55689, 967, 5892, 0, 15, 169, 0, 13587.5, 13612, 122.42, 0, 604800, 0, 0),
(@CGUID+11, 56598, 967, 5892, 0, 15, 169, 0, 13437, -12133, 151.2, 3.141593, 300, 0, 0),
(@CGUID+12, 55870, 967, 5892, 0, 15, 169, 0, 13463, -12140, 151.2, 2.9, 300, 0, 0),
(@CGUID+13, 55891, 967, 5892, 0, 15, 169, 0, 13463, -12126, 151.2, 3.4, 300, 0, 0),
(@CGUID+14, 56681, 967, 5892, 0, 15, 169, 0, 13437.5, -12152, 151.6, 4.712389, 300, 0, 0),
(@CGUID+15, 56681, 967, 5892, 0, 15, 169, 0, 13437.5, -12114, 151.6, 1.570796, 300, 0, 0),
(@CGUID+16, 53879, 967, 5892, 0, 15, 169, 0, -13854, -13575, 297, 4.712389, 604800, 0, 0);

-- Difficulty versions take over everything but health and damage from the normal version
UPDATE `creature_template` `d` JOIN `creature_template` `b` ON `b`.`difficulty_entry_1`=`d`.`entry`
SET `d`.`minlevel`=`b`.`minlevel`, `d`.`maxlevel`=`b`.`maxlevel`, `d`.`HealthScalingExpansion`=`b`.`HealthScalingExpansion`, `d`.`faction`=`b`.`faction`, `d`.`npcflag`=`b`.`npcflag`, `d`.`speed_walk`=`b`.`speed_walk`, `d`.`speed_run`=`b`.`speed_run`, `d`.`rank`=`b`.`rank`, `d`.`dmgschool`=`b`.`dmgschool`, `d`.`BaseAttackTime`=`b`.`BaseAttackTime`, `d`.`RangeAttackTime`=`b`.`RangeAttackTime`, `d`.`unit_class`=`b`.`unit_class`, `d`.`unit_flags`=`b`.`unit_flags`, `d`.`unit_flags2`=`b`.`unit_flags2`, `d`.`family`=`b`.`family`, `d`.`type`=`b`.`type`, `d`.`type_flags`=`b`.`type_flags`, `d`.`type_flags2`=`b`.`type_flags2`, `d`.`VehicleId`=`b`.`VehicleId`, `d`.`movementId`=`b`.`movementId`, `d`.`RegenHealth`=`b`.`RegenHealth`, `d`.`mechanic_immune_mask`=`b`.`mechanic_immune_mask`, `d`.`flags_extra`=`b`.`flags_extra`&~1, `d`.`DamageModifier`=`b`.`DamageModifier`*1
WHERE `b`.`entry` IN (53879, 53889, 53890, 53891, 55265, 55294, 55308, 55312, 55416, 55417, 55418, 55689, 55695, 55862, 55863, 55864, 55865, 55866, 55867, 56136, 56161, 56162, 56167, 56168, 56231, 56263, 56265, 56341, 56427, 56471, 56575, 56587, 56598, 56700, 56710, 56781, 56846, 56848, 56854, 56855, 56923, 57773);
UPDATE `creature_template` `d` JOIN `creature_template` `b` ON `b`.`difficulty_entry_2`=`d`.`entry`
SET `d`.`minlevel`=`b`.`minlevel`, `d`.`maxlevel`=`b`.`maxlevel`, `d`.`HealthScalingExpansion`=`b`.`HealthScalingExpansion`, `d`.`faction`=`b`.`faction`, `d`.`npcflag`=`b`.`npcflag`, `d`.`speed_walk`=`b`.`speed_walk`, `d`.`speed_run`=`b`.`speed_run`, `d`.`rank`=`b`.`rank`, `d`.`dmgschool`=`b`.`dmgschool`, `d`.`BaseAttackTime`=`b`.`BaseAttackTime`, `d`.`RangeAttackTime`=`b`.`RangeAttackTime`, `d`.`unit_class`=`b`.`unit_class`, `d`.`unit_flags`=`b`.`unit_flags`, `d`.`unit_flags2`=`b`.`unit_flags2`, `d`.`family`=`b`.`family`, `d`.`type`=`b`.`type`, `d`.`type_flags`=`b`.`type_flags`, `d`.`type_flags2`=`b`.`type_flags2`, `d`.`VehicleId`=`b`.`VehicleId`, `d`.`movementId`=`b`.`movementId`, `d`.`RegenHealth`=`b`.`RegenHealth`, `d`.`mechanic_immune_mask`=`b`.`mechanic_immune_mask`, `d`.`flags_extra`=`b`.`flags_extra`&~1, `d`.`DamageModifier`=`b`.`DamageModifier`*1.2727
WHERE `b`.`entry` IN (53879, 53889, 53890, 53891, 55265, 55294, 55308, 55312, 55416, 55417, 55418, 55689, 55695, 55862, 55863, 55864, 55865, 55866, 55867, 56136, 56161, 56162, 56167, 56168, 56231, 56263, 56265, 56341, 56427, 56471, 56575, 56587, 56598, 56700, 56710, 56781, 56846, 56848, 56854, 56855, 56923, 57773);
UPDATE `creature_template` `d` JOIN `creature_template` `b` ON `b`.`difficulty_entry_3`=`d`.`entry`
SET `d`.`minlevel`=`b`.`minlevel`, `d`.`maxlevel`=`b`.`maxlevel`, `d`.`HealthScalingExpansion`=`b`.`HealthScalingExpansion`, `d`.`faction`=`b`.`faction`, `d`.`npcflag`=`b`.`npcflag`, `d`.`speed_walk`=`b`.`speed_walk`, `d`.`speed_run`=`b`.`speed_run`, `d`.`rank`=`b`.`rank`, `d`.`dmgschool`=`b`.`dmgschool`, `d`.`BaseAttackTime`=`b`.`BaseAttackTime`, `d`.`RangeAttackTime`=`b`.`RangeAttackTime`, `d`.`unit_class`=`b`.`unit_class`, `d`.`unit_flags`=`b`.`unit_flags`, `d`.`unit_flags2`=`b`.`unit_flags2`, `d`.`family`=`b`.`family`, `d`.`type`=`b`.`type`, `d`.`type_flags`=`b`.`type_flags`, `d`.`type_flags2`=`b`.`type_flags2`, `d`.`VehicleId`=`b`.`VehicleId`, `d`.`movementId`=`b`.`movementId`, `d`.`RegenHealth`=`b`.`RegenHealth`, `d`.`mechanic_immune_mask`=`b`.`mechanic_immune_mask`, `d`.`flags_extra`=`b`.`flags_extra`&~1, `d`.`DamageModifier`=`b`.`DamageModifier`*1.2727
WHERE `b`.`entry` IN (53879, 53889, 53890, 53891, 55265, 55294, 55308, 55312, 55416, 55417, 55418, 55689, 55695, 55862, 55863, 55864, 55865, 55866, 55867, 56136, 56161, 56162, 56167, 56168, 56231, 56263, 56265, 56341, 56427, 56471, 56575, 56587, 56598, 56700, 56710, 56781, 56846, 56848, 56854, 56855, 56923, 57773);

-- Targets of area spells
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (103327, 103635, 104574, 105241, 105363, 105366, 105384, 105385, 105554, 105847, 105848, 105904, 105984, 105996, 106042, 106044, 106047, 106048, 106049, 106050, 106369, 107501, 107518, 107588, 107589, 108038, 108040, 108041, 109045, 109075, 109102, 109213, 109340, 109342, 109344, 109345, 109346, 109347, 109349, 109350, 109351, 109353, 109354, 109355, 109356, 109357, 109358, 110078, 110079, 110080, 110153, 110157, 110312);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 103635, 0, 0, 31, 0, 3, 55862, 0, 0, 0, 0, '', 'Dragon Soul - Spell 103635 targets creature 55862'),
(13, 1, 103635, 0, 1, 31, 0, 3, 55863, 0, 0, 0, 0, '', 'Dragon Soul - Spell 103635 targets creature 55863'),
(13, 1, 103635, 0, 2, 31, 0, 3, 55864, 0, 0, 0, 0, '', 'Dragon Soul - Spell 103635 targets creature 55864'),
(13, 1, 103635, 0, 3, 31, 0, 3, 55865, 0, 0, 0, 0, '', 'Dragon Soul - Spell 103635 targets creature 55865'),
(13, 1, 103635, 0, 4, 31, 0, 3, 55866, 0, 0, 0, 0, '', 'Dragon Soul - Spell 103635 targets creature 55866'),
(13, 1, 103635, 0, 5, 31, 0, 3, 55867, 0, 0, 0, 0, '', 'Dragon Soul - Spell 103635 targets creature 55867'),
(13, 3, 105904, 0, 0, 31, 0, 3, 55862, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105904 targets creature 55862'),
(13, 3, 105904, 0, 1, 31, 0, 3, 55863, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105904 targets creature 55863'),
(13, 3, 105904, 0, 2, 31, 0, 3, 55864, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105904 targets creature 55864'),
(13, 3, 105904, 0, 3, 31, 0, 3, 55865, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105904 targets creature 55865'),
(13, 3, 105904, 0, 4, 31, 0, 3, 55866, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105904 targets creature 55866'),
(13, 3, 105904, 0, 5, 31, 0, 3, 55867, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105904 targets creature 55867'),
(13, 1, 106369, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 106369 targets players'),
(13, 1, 105554, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105554 targets players'),
(13, 1, 109075, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109075 targets players'),
(13, 1, 110078, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 110078 targets players'),
(13, 1, 110079, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 110079 targets players'),
(13, 1, 110080, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 110080 targets players'),
(13, 1, 105996, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105996 targets players'),
(13, 3, 105984, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105984 targets players'),
(13, 7, 103327, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 103327 targets players'),
(13, 1, 106042, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 106042 targets creature 53488'),
(13, 1, 109349, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109349 targets creature 53488'),
(13, 1, 109350, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109350 targets creature 53488'),
(13, 1, 109351, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109351 targets creature 53488'),
(13, 1, 106044, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 106044 targets creature 53488'),
(13, 1, 106049, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 106049 targets creature 53488'),
(13, 1, 109356, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109356 targets creature 53488'),
(13, 1, 109357, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109357 targets creature 53488'),
(13, 1, 109358, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109358 targets creature 53488'),
(13, 1, 106047, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 106047 targets creature 53488'),
(13, 1, 106050, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 106050 targets creature 53488'),
(13, 1, 109353, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109353 targets creature 53488'),
(13, 1, 109354, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109354 targets creature 53488'),
(13, 1, 109355, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109355 targets creature 53488'),
(13, 1, 106048, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 106048 targets creature 53488'),
(13, 1, 109345, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109345 targets creature 53488'),
(13, 1, 109344, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109344 targets creature 53488'),
(13, 1, 109347, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109347 targets creature 53488'),
(13, 1, 109340, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109340 targets creature 53488'),
(13, 1, 109342, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109342 targets creature 53488'),
(13, 1, 109346, 0, 0, 31, 0, 3, 53488, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109346 targets creature 53488'),
(13, 1, 107501, 0, 0, 31, 0, 3, 56598, 0, 0, 0, 0, '', 'Dragon Soul - Spell 107501 targets creature 56598'),
(13, 1, 107589, 0, 0, 31, 0, 3, 56598, 0, 0, 0, 0, '', 'Dragon Soul - Spell 107589 targets creature 56598'),
(13, 1, 110153, 0, 0, 31, 0, 3, 56598, 0, 0, 0, 0, '', 'Dragon Soul - Spell 110153 targets creature 56598'),
(13, 1, 110157, 0, 0, 31, 0, 3, 56598, 0, 0, 0, 0, '', 'Dragon Soul - Spell 110157 targets creature 56598'),
(13, 2, 107518, 0, 0, 31, 0, 3, 56598, 0, 0, 0, 0, '', 'Dragon Soul - Spell 107518 targets creature 56598'),
(13, 1, 107588, 0, 0, 31, 0, 3, 57238, 0, 0, 0, 0, '', 'Dragon Soul - Spell 107588 targets creature 57238'),
(13, 1, 108038, 0, 0, 31, 0, 3, 56587, 0, 0, 0, 0, '', 'Dragon Soul - Spell 108038 targets creature 56587'),
(13, 1, 108038, 0, 1, 31, 0, 3, 56855, 0, 0, 0, 0, '', 'Dragon Soul - Spell 108038 targets creature 56855'),
(13, 1, 108040, 0, 0, 31, 0, 3, 56781, 0, 0, 0, 0, '', 'Dragon Soul - Spell 108040 targets creature 56781'),
(13, 1, 108041, 0, 0, 31, 0, 3, 56781, 0, 0, 0, 0, '', 'Dragon Soul - Spell 108041 targets creature 56781'),
(13, 1, 109213, 0, 0, 31, 0, 3, 56781, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109213 targets creature 56781'),
(13, 1, 110312, 0, 0, 31, 0, 3, 56781, 0, 0, 0, 0, '', 'Dragon Soul - Spell 110312 targets creature 56781'),
(13, 1, 105363, 0, 0, 31, 0, 5, 209623, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105363 targets gameobject 209623'),
(13, 1, 105363, 0, 1, 31, 0, 5, 209631, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105363 targets gameobject 209631'),
(13, 1, 105363, 0, 2, 31, 0, 5, 209632, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105363 targets gameobject 209632'),
(13, 1, 105385, 0, 0, 31, 0, 5, 209623, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105385 targets gameobject 209623'),
(13, 1, 105385, 0, 1, 31, 0, 5, 209631, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105385 targets gameobject 209631'),
(13, 1, 105385, 0, 2, 31, 0, 5, 209632, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105385 targets gameobject 209632'),
(13, 1, 105366, 0, 0, 31, 0, 5, 209623, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105366 targets gameobject 209623'),
(13, 1, 105366, 0, 1, 31, 0, 5, 209631, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105366 targets gameobject 209631'),
(13, 1, 105366, 0, 2, 31, 0, 5, 209632, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105366 targets gameobject 209632'),
(13, 1, 105384, 0, 0, 31, 0, 5, 209623, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105384 targets gameobject 209623'),
(13, 1, 105384, 0, 1, 31, 0, 5, 209631, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105384 targets gameobject 209631'),
(13, 1, 105384, 0, 2, 31, 0, 5, 209632, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105384 targets gameobject 209632'),
(13, 1, 105847, 0, 0, 31, 0, 5, 209623, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105847 targets gameobject 209623'),
(13, 1, 105847, 0, 1, 31, 0, 5, 209631, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105847 targets gameobject 209631'),
(13, 1, 105847, 0, 2, 31, 0, 5, 209632, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105847 targets gameobject 209632'),
(13, 1, 105848, 0, 0, 31, 0, 5, 209623, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105848 targets gameobject 209623'),
(13, 1, 105848, 0, 1, 31, 0, 5, 209631, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105848 targets gameobject 209631'),
(13, 1, 105848, 0, 2, 31, 0, 5, 209632, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105848 targets gameobject 209632'),
(13, 2, 105366, 0, 0, 31, 0, 3, 53879, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105366 targets creature 53879'),
(13, 2, 105384, 0, 0, 31, 0, 3, 53879, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105384 targets creature 53879'),
(13, 2, 105847, 0, 0, 31, 0, 3, 53879, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105847 targets creature 53879'),
(13, 2, 105848, 0, 0, 31, 0, 3, 53879, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105848 targets creature 53879'),
(13, 1, 105241, 0, 0, 31, 0, 3, 53889, 0, 0, 0, 0, '', 'Dragon Soul - Spell 105241 targets creature 53889'),
(13, 1, 104574, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Dragon Soul - Spell 104574 targets players'),
(13, 1, 109045, 0, 0, 31, 0, 3, 57479, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109045 targets creature 57479'),
(13, 1, 109102, 0, 0, 31, 0, 3, 57962, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109102 targets creature 57962'),
(13, 2, 109102, 0, 0, 31, 0, 3, 56173, 0, 0, 0, 0, '', 'Dragon Soul - Spell 109102 targets creature 56173');
