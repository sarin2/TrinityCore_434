-- Quest 13133 'Find the Ancient Hero' could not be completed.
-- Iskalder vanished in the moment the amulet summons his subjugated form, so it never appeared.
UPDATE `smart_scripts` SET `action_param1`=5500, `comment`='Iskalder - On Spellhit \'The Bone Witch\'s Amulet\' - Despawn In 5500 ms' WHERE `entryorguid`=30884 AND `source_type`=0 AND `id`=1;
-- The credit spell 25729 targets the master of the caster. The subjugated Iskalder has a summoner, but no master.
UPDATE `smart_scripts` SET `action_type`=33, `action_param1`=30880, `target_type`=23, `comment`='Subjugated Iskalder - On Follow Complete - Quest Credit \'Find the Ancient Hero\'' WHERE `entryorguid`=30886 AND `source_type`=0 AND `id`=2;
