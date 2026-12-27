-- Shadowthread Cave: the server froze when a player with the quests of Tarindrella left the map
-- The aura that calls Tarindrella (92237) was linked to its own removal. A player with one of the quests 28725 to 28728 who logged out or left the map
-- inside the cave lost the aura, got it back at once, lost it again and so on in Player::UpdateAreaDependentAuras, so the whole server stood still.
-- The area gives the aura anyway (spell_area).
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=-92237 AND `spell_effect`=92237;
