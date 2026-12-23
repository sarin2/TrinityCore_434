-- 세트 효과 발동 조건 수정 (월드 DB 전용)
-- 여러 번 실행해도 결과가 같습니다. 되돌리는 구문은 파일 맨 아래에 있습니다.
--
-- C++ 수정이 필요해 여기서 고치지 못한 세트 효과:
--   효과 없음: 37558(신성의 예복 4P), 64890(성기사 T8 신성 2P), 67151(사냥꾼 T9 4P), 67228(주술사 T9 정기 4P),
--             99001(드루이드 T12 야수 2P), 99209(주술사 T12 고양 2P), 105790(마법사 T13 4P), 105800(성기사 T13 보호 2P)
--   조건 무시: 70656(죽음의 기사 T10 공격 4P, 룬이 남아 있어도 발동)
--   일부만 됨: 105907(전사 T13 4P, 피의 갈증 6%), 105787(흑마법사 T13 4P, 영혼의 조각 반환),
--             105788(마법사 T13 2P, 발화가 끝날 때 훔친 시간 제거), 105827과 99234(특성에 따라 달라지는 지속시간)

-- ---------------------------------------------------------------------------
-- 1. spell_proc: 발동시키는 기술이 잘못 지정된 세트 효과 (새 행)
-- ---------------------------------------------------------------------------
DELETE FROM `spell_proc` WHERE `SpellId` IN (
    28761, 37228, 37239, 37306, 37311, 37525, 37611, 37617, 37618, 37619, 98956, 99013,
    99057, 99059, 99067, 99190, 99229, 99234, 99238, 105715, 105743, 105764, 105780, 105787,
    105788, 105797, 105820, 105827, 105907);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
-- T13
(105715, 0, 7, 0, 0x1000, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0), -- Druid T13 Restoration 2P: Innervate
(105743, 0, 10, 0, 0x100, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0), -- Paladin T13 Holy 2P: Divine Favor
(105764, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0), -- Shaman T13 Restoration 2P: proc disabled, Mana Tide Totem shares its mask with every totem (see spell_linked_spell below)
(105780, 0, 11, 0, 0x4000, 0, 0x4400, 0, 2, 0, 0, 0, 0, 0, 0, 0), -- Shaman T13 Elemental 2P: Elemental Mastery
(105787, 0, 5, 0, 0, 0x2000000, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0), -- Warlock T13 4P: Soulburn
(105788, 0, 3, 0x400021, 0x1000, 0, 0, 0, 1, 0, 0, 0, 0, 50, 0, 0), -- Mage T13 2P: Fireball, Pyroblast, Frostfire Bolt, Frostbolt (50%); Arcane Blast (100%) see spell_linked_spell below
(105797, 0, 4, 0, 0, 0x20000000, 0x4400, 0, 2, 0, 0, 0, 0, 0, 0, 0), -- Warrior T13 DPS 2P: Inner Rage
(105820, 0, 10, 0, 0, 0x200000, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0), -- Paladin T13 Retribution 4P: Zealotry
(105827, 0, 6, 0, 0x20400000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0), -- Priest T13 Healer 2P: Power Infusion, Divine Hymn
(105907, 0, 4, 0x2000000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Warrior T13 DPS 4P: Mortal Strike (13%); Bloodthirst needs its own 6% chance, not possible here
-- T12
(99013, 0, 7, 0, 0x10, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0), -- Druid T12 Restoration 2P: Lifebloom ticks
(99057, 0, 9, 0, 1, 0x400000, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Hunter T12 2P: Steady Shot, Cobra Shot
(99059, 0, 9, 1, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Hunter T12 4P: Auto Shot
(99067, 0, 10, 0, 0x10000, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0), -- Paladin T12 Holy 2P: Holy Shock heal
(99190, 0, 11, 0, 0, 0x10, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0), -- Shaman T12 Restoration 2P: Riptide ticks
(99229, 0, 5, 0x4001, 0xC0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0), -- Warlock T12 4P: Shadow Bolt, Incinerate, Soul Fire, Drain Soul
(99234, 0, 4, 0x10000, 0x80, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0), -- Warrior T12 DPS 2P: Battle Shout, Commanding Shout
(99238, 0, 4, 0x2000000, 0x2000, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Warrior T12 DPS 4P: Mortal Strike, Raging Blow (main hand and off hand hits)
-- DBC family mask belongs to another spell, the bonus itself is not limited to certain spells
(28761, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Frostfire Regalia 8P: harmful spells
(37228, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Cataclysm Regalia 2P: harmful spells
(37239, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Cataclysm Harness 2P: melee attacks
(37306, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Malorne Harness 2P: melee attacks (Bear Form)
(37311, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Malorne Harness 2P: melee attacks (Cat Form)
(37525, 0, 0, 0, 0, 0, 0, 1, 0, 0, 2, 0, 0, 0, 0, 0), -- Destroyer Armor 4P: melee attacks taken
(37611, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Doomplate Battlegear 4P: melee attacks
(37617, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Desolation Battlegear 4P: melee and ranged attacks
(37618, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Wastewalker Armor 4P: melee attacks
(37619, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Mana-Etched Regalia 4P: harmful spells
(98956, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0); -- Death Knight T12 Tank 2P: melee attacks

-- ---------------------------------------------------------------------------
-- 2. spell_proc: 이미 있지만 값이 틀린 행
-- ---------------------------------------------------------------------------
-- 환영 복제, 신성한 기도는 마법(0x4000)으로 분류되므로 DBC 기본값을 사용
UPDATE `spell_proc` SET `ProcFlags` = 0 WHERE `SpellId` IN (70748, 70761);
-- 폭풍소환사의 의복 3P: 성기사(10)가 아니라 주술사(11) 주문
UPDATE `spell_proc` SET `SpellFamilyName` = 11 WHERE `SpellId` = 26119;
-- 죽음의 기사 T13 혈기 2P: 피해를 입을 때만 (치유를 받을 때 제외)
UPDATE `spell_proc` SET `SpellTypeMask` = 1 WHERE `SpellId` = 105552;
-- 아무 기술에나 발동하던 효과를 툴팁의 기술로 제한
UPDATE `spell_proc` SET `SpellFamilyName` = 7, `SpellFamilyMask0` = 0x5 WHERE `SpellId` = 99019; -- Druid T12 Balance 2P: Wrath, Starfire
UPDATE `spell_proc` SET `SpellFamilyName` = 3, `SpellFamilyMask0` = 0x20000021, `SpellFamilyMask1` = 0x1000, `SpellTypeMask` = 1 WHERE `SpellId` = 99061; -- Mage T12 2P: Frostbolt, Fireball, Frostfire Bolt, Arcane Blast (damage only, Arcane Blast also hits the caster)
UPDATE `spell_proc` SET `SpellFamilyName` = 6, `SpellFamilyMask0` = 0x1C00, `SpellFamilyMask1` = 0x20 WHERE `SpellId` = 99134; -- Priest T12 Healer 2P: Flash Heal, Heal, Greater Heal, Prayer of Mending
UPDATE `spell_proc` SET `SpellFamilyName` = 11, `SpellFamilyMask0` = 0x1 WHERE `SpellId` = 99204; -- Shaman T12 Elemental 2P: Lightning Bolt
UPDATE `spell_proc` SET `SpellFamilyName` = 9, `SpellFamilyMask0` = 0x800 WHERE `SpellId` = 105921; -- Hunter T13 4P: Arcane Shot

-- ---------------------------------------------------------------------------
-- 3. spell_linked_spell: spell_proc만으로 구분할 수 없는 기술 (4번의 조건으로 세트 착용자만 적용)
-- ---------------------------------------------------------------------------
DELETE FROM `spell_linked_spell` WHERE (`spell_trigger`, `spell_effect`) IN ((16190, 105763), (30451, 105785), (17364, 99212), (-12042, -105785), (-12472, -105785));
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(16190, 105763, 0, 'Mana Tide Totem - Shaman T13 Restoration 2P'),
(30451, 105785, 0, 'Arcane Blast - Mage T13 2P Stolen Time'),
(17364, 99212, 0, 'Stormstrike - Shaman T12 Enhancement 4P'),
(-12042, -105785, 0, 'Arcane Power fades - remove Stolen Time'),
(-12472, -105785, 0, 'Icy Veins fades - remove Stolen Time');

-- ---------------------------------------------------------------------------
-- 4. conditions
-- ---------------------------------------------------------------------------
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 17 AND `SourceEntry` IN (99212, 105763, 105785)) OR (`SourceTypeOrReferenceId` = 24 AND `SourceEntry` IN (28845, 105552));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 99212, 0, 0, 1, 0, 99213, 0, 0, 0, 0, 0, '', 'Firestorm - caster must have Shaman T12 Enhancement 4P bonus'),
(17, 0, 105763, 0, 0, 1, 0, 105764, 0, 0, 0, 0, 0, '', 'Spiritual Stimulus - caster must have Shaman T13 Restoration 2P bonus'),
(17, 0, 105785, 0, 0, 1, 0, 105788, 0, 0, 0, 0, 0, '', 'Stolen Time - caster must have Mage T13 2P bonus'),
(24, 0, 28845, 0, 0, 38, 1, 20, 2, 0, 0, 0, 0, '', 'Dreadnaught Battlegear 8P - victim below 20% health'),
(24, 0, 105552, 0, 0, 38, 1, 35, 4, 0, 0, 0, 0, '', 'Death Knight T13 Blood 2P - victim at or below 35% health');

-- ---------------------------------------------------------------------------
-- 되돌리기: 아래 블록의 주석을 풀어 직접 실행한 뒤 worldserver를 재시작
-- ---------------------------------------------------------------------------
/*
DELETE FROM `spell_proc` WHERE `SpellId` IN (
    28761, 37228, 37239, 37306, 37311, 37525, 37611, 37617, 37618, 37619, 98956, 99013,
    99057, 99059, 99067, 99190, 99229, 99234, 99238, 105715, 105743, 105764, 105780, 105787,
    105788, 105797, 105820, 105827, 105907);
UPDATE `spell_proc` SET `ProcFlags` = 0x400 WHERE `SpellId` IN (70748, 70761);
UPDATE `spell_proc` SET `SpellFamilyName` = 10 WHERE `SpellId` = 26119;
UPDATE `spell_proc` SET `SpellTypeMask` = 0 WHERE `SpellId` IN (99061, 105552);
UPDATE `spell_proc` SET `SpellFamilyName` = 0, `SpellFamilyMask0` = 0, `SpellFamilyMask1` = 0 WHERE `SpellId` IN (99019, 99061, 99134, 99204, 105921);
DELETE FROM `spell_linked_spell` WHERE (`spell_trigger`, `spell_effect`) IN ((16190, 105763), (30451, 105785), (17364, 99212), (-12042, -105785), (-12472, -105785));
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 17 AND `SourceEntry` IN (99212, 105763, 105785)) OR (`SourceTypeOrReferenceId` = 24 AND `SourceEntry` IN (28845, 105552));
*/
