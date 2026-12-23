-- 발동하지 않거나 잘못된 조건으로 발동하는 장신구 수정 (2026-12-23, rev b061f46ef8 기준)
-- 여러 번 실행해도 결과가 같습니다. 원래 값으로 되돌리는 SQL은 파일 맨 아래 주석에 있습니다.

-- ---------------------------------------------------------------------------
-- 1. 스크립트 연결
-- ---------------------------------------------------------------------------
-- 67771: 죽음의 선고 영웅 (얼라이언스 47131, 호드 47464) - 일반판 67702에만 연결되어 있었음
-- 91836: 앵거포지의 격노 (59461) - 원초적 격노 5중첩 확인과 소모가 빠져 있었음
-- 92328: 이그나시우스의 심장 (영웅, 65110) - 91836의 스크립트가 잘못 붙어 항상 사용이 거부됨
DELETE FROM `spell_script_names` WHERE `spell_id` = 67771 AND `ScriptName` = 'spell_item_death_choice';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (91836, 92328) AND `ScriptName` = 'spell_item_forged_fury';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(67771, 'spell_item_death_choice'),
(91836, 'spell_item_forged_fury');

-- ---------------------------------------------------------------------------
-- 2. 분당 발동 횟수(PPM)를 쓸 수 없는 주문
--    PPM은 피해 정보가 있는 이벤트에서만 계산되므로 시전 단계와 치유에서는 확률이 0이 됨.
--    일반판 90897, 91142처럼 클라이언트 기본 확률(10%)을 쓰도록 변경
-- ---------------------------------------------------------------------------
-- 90899: 파고드는 어둠의 덩굴 (영웅, 56339)
-- 91144: 비의 노래 (영웅, 56377)
UPDATE `spell_proc` SET `ProcsPerMinute` = 0, `Chance` = 0 WHERE `SpellId` IN (90899, 91144);

-- ---------------------------------------------------------------------------
-- 3. 피해/치유 구분이 반대로 된 조건 (SpellTypeMask: 1 = 피해, 2 = 치유)
-- ---------------------------------------------------------------------------
-- 102658: 시간의 화살 (72897) - 근접 및 원거리 공격
-- 102661: 빛의 묵주 (72901), 102665: 바로덴의 브로치 (72899), 102666: 거짓의 장막 (72900), 109996: 사투장 싸움대장 (74035) - 근접 공격
--         평타에만 반응하고 공격 기술에는 반응하지 않았음
UPDATE `spell_proc` SET `SpellTypeMask` = 1 WHERE `SpellId` IN (102658, 102661, 102665, 102666, 109996);
-- 102663: 악마 군주의 악독한 선물 (72898) - 공격 주문과 치유 주문 모두
UPDATE `spell_proc` SET `SpellTypeMask` = 1 | 2 WHERE `SpellId` = 102663;

-- 바람봉쇄 심장: 공격 시 플래그(0x154) 대신 클라이언트 기본값인 치유 플래그(0x44000) 사용
-- 109823: 공격대 찾기 (77981), 108002: 일반 (77209), 109826: 영웅 (78001)
UPDATE `spell_proc` SET `ProcFlags` = 0x4000 | 0x40000 WHERE `SpellId` IN (108002, 109823, 109826);

-- ---------------------------------------------------------------------------
-- 4. spell_proc 행이 없어 자동 생성된 조건이 맞지 않던 주문
-- ---------------------------------------------------------------------------
-- 37705: 그룰의 눈 (28823) - 치유 주문, 2%
-- 60510: 영혼이 담긴 구슬 (37111) - 치유 주문, 2%
-- 90855: 뜯어진 환영의 촉수 (59630) - 주문을 시전할 때마다
-- 39440: 다크문 카드: 성전 (31856) 주문 쪽 - 해로운 주문이 적중할 때마다
DELETE FROM `spell_proc` WHERE `SpellId` IN (37705, 39440, 60510, 90855);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(37705, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0),
(39440, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0),
(60510, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0),
(90855, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0);

-- ---------------------------------------------------------------------------
-- 되돌리기 (필요할 때만 주석을 풀고 직접 실행)
-- ---------------------------------------------------------------------------
-- DELETE FROM `spell_script_names` WHERE `spell_id` = 67771 AND `ScriptName` = 'spell_item_death_choice';
-- DELETE FROM `spell_script_names` WHERE `spell_id` = 91836 AND `ScriptName` = 'spell_item_forged_fury';
-- INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (92328, 'spell_item_forged_fury');
-- UPDATE `spell_proc` SET `ProcsPerMinute` = 0.85 WHERE `SpellId` = 90899;
-- UPDATE `spell_proc` SET `ProcsPerMinute` = 0.92 WHERE `SpellId` = 91144;
-- UPDATE `spell_proc` SET `SpellTypeMask` = 2 WHERE `SpellId` IN (102658, 102661, 102663, 102665, 102666, 109996);
-- UPDATE `spell_proc` SET `ProcFlags` = 0x154 WHERE `SpellId` IN (108002, 109823, 109826);
-- DELETE FROM `spell_proc` WHERE `SpellId` IN (37705, 39440, 60510, 90855);
