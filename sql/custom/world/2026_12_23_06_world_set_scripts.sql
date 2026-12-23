-- 세트 효과와 장신구의 C++ 스크립트 연결 (월드 DB)
-- 스크립트가 들어간 worldserver와 함께 적용해야 합니다. 예전 실행 파일에서는 105907이 필사의 일격마다 발동합니다.
-- 여러 번 실행해도 결과가 같습니다. 되돌리는 구문은 파일 맨 아래에 있습니다.
--
-- DB 연결이 필요 없는 수정 (C++에만 있음):
--   37558(신성의 예복 4P): spell_pri_prayer_of_mending_heal, 99209(주술사 T12 고양 2P): spell_sha_lava_lash
--   108006, 109799, 109801(잔혹한 자의 교활함): 착용 시 내부 쿨타임, SpellMgr 보정

-- ---------------------------------------------------------------------------
-- 1. 스크립트 연결
-- ---------------------------------------------------------------------------
DELETE FROM `spell_script_names` WHERE `ScriptName` IN (
    'spell_dru_item_t12_feral_2p_bonus', 'spell_hun_item_t9_4p_bonus', 'spell_sha_item_t9_elemental_4p_bonus',
    'spell_pal_item_t8_holy_2p_bonus', 'spell_pal_item_t13_protection_2p_bonus', 'spell_dk_item_death_knight_t10_melee_4p_bonus',
    'spell_warr_item_t12_dps_2p_bonus', 'spell_warr_item_t13_dps_4p_bonus', 'spell_mage_combustion_periodic',
    'spell_mage_item_t13_stolen_time', 'spell_pri_item_t13_healer_2p_bonus', 'spell_item_living_root_of_the_wildheart',
    'spell_item_warlock_t13_4p_bonus');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(99001, 'spell_dru_item_t12_feral_2p_bonus'),
(67151, 'spell_hun_item_t9_4p_bonus'),
(67228, 'spell_sha_item_t9_elemental_4p_bonus'),
(64890, 'spell_pal_item_t8_holy_2p_bonus'),
(105800, 'spell_pal_item_t13_protection_2p_bonus'),
(70656, 'spell_dk_item_death_knight_t10_melee_4p_bonus'),
(99234, 'spell_warr_item_t12_dps_2p_bonus'),
(105907, 'spell_warr_item_t13_dps_4p_bonus'),
(83853, 'spell_mage_combustion_periodic'),
(105785, 'spell_mage_item_t13_stolen_time'),
(105827, 'spell_pri_item_t13_healer_2p_bonus'),
(37336, 'spell_item_living_root_of_the_wildheart'),
(6353, 'spell_item_warlock_t13_4p_bonus');

-- ---------------------------------------------------------------------------
-- 2. 발동 조건
-- ---------------------------------------------------------------------------
DELETE FROM `spell_proc` WHERE `SpellId` IN (37336, 70656, 99001, 105800, 105907);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(37336, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0), -- Living Root of the Wildheart: any spell or attack
(70656, 0, 15, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0), -- Death Knight T10 Melee 4P: any death knight ability, the script checks the runes
(99001, 0, 7, 0x8800, 0x440, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0), -- Druid T12 Feral 2P: Shred, Maul, Mangle
(105800, 0, 10, 0x800000, 0, 0, 0, 1, 2, 0, 2, 0, 0, 0, 0, 0), -- Paladin T13 Protection 2P: Judgement (the damage is dealt by a triggered spell)
(105907, 0, 4, 0x2000000, 0x400, 0, 0, 1, 2, 0, 0, 0, 0, 100, 0, 0); -- Warrior T13 DPS 4P: Mortal Strike (13%), Bloodthirst (6%), the script rolls the chance

-- ---------------------------------------------------------------------------
-- 되돌리기 (필요할 때만 주석을 풀고 실행)
-- ---------------------------------------------------------------------------
-- DELETE FROM `spell_script_names` WHERE `ScriptName` IN (
--     'spell_dru_item_t12_feral_2p_bonus', 'spell_hun_item_t9_4p_bonus', 'spell_sha_item_t9_elemental_4p_bonus',
--     'spell_pal_item_t8_holy_2p_bonus', 'spell_pal_item_t13_protection_2p_bonus', 'spell_dk_item_death_knight_t10_melee_4p_bonus',
--     'spell_warr_item_t12_dps_2p_bonus', 'spell_warr_item_t13_dps_4p_bonus', 'spell_mage_combustion_periodic',
--     'spell_mage_item_t13_stolen_time', 'spell_pri_item_t13_healer_2p_bonus', 'spell_item_living_root_of_the_wildheart',
--     'spell_item_warlock_t13_4p_bonus');
-- DELETE FROM `spell_proc` WHERE `SpellId` IN (37336, 70656, 99001, 105800, 105907);
-- INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
-- (105907, 0, 4, 0x2000000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0);
