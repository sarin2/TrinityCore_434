-- Phantasm (47569, 47570): a chance of 0 never let it trigger on Fade, its script already rolls the chance of the rank
UPDATE `spell_proc` SET `Chance`=100 WHERE `SpellId`=-47569;
