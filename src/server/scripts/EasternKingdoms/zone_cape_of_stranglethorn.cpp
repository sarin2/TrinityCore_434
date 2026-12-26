/*
 * This file is part of the TrinityCore Project. See AUTHORS file for Copyright information
 *
 * This program is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the
 * Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
 * FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
 * more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program. If not, see <http://www.gnu.org/licenses/>.
 */


#include "ScriptMgr.h"
#include "DBCStores.h"
#include "Player.h"
#include "QuestDef.h"
#include "ReputationMgr.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellScript.h"

enum BloodsailBuccaneers
{
    FACTION_BLOODSAIL_BUCCANEERS    = 87,

    QUEST_CALL_OF_BOOTY             = 26665
};

/*
    81310 - Getting In With the Bloodsail
    Reward of quest 26624: the player joins the Bloodsail Buccaneers, their officers would not talk to an enemy.
    The dummy effects hold the faction (87) and the standing (6000).
*/
class spell_cape_of_stranglethorn_getting_in_with_the_bloodsail : public SpellScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return spellInfo->Effects[EFFECT_0].Effect == SPELL_EFFECT_DUMMY && sFactionStore.LookupEntry(spellInfo->Effects[EFFECT_0].BasePoints) != nullptr;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetHitPlayer();
        FactionEntry const* faction = sFactionStore.LookupEntry(GetSpellInfo()->Effects[EFFECT_0].BasePoints);
        if (!player || !faction)
            return;

        int32 const standing = GetSpellInfo()->Effects[EFFECT_1].BasePoints;
        if (player->GetReputationMgr().GetReputation(faction) < standing)
            player->GetReputationMgr().SetReputation(faction, standing);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_cape_of_stranglethorn_getting_in_with_the_bloodsail::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 2496 - Baron Revilgaz
// The cover is blown when the player reports back with quest 26665, the pirates who attack Booty Bay are enemies again.
struct npc_cape_of_stranglethorn_baron_revilgaz : public ScriptedAI
{
    npc_cape_of_stranglethorn_baron_revilgaz(Creature* creature) : ScriptedAI(creature) { }

    void QuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() != QUEST_CALL_OF_BOOTY)
            return;

        FactionEntry const* faction = sFactionStore.LookupEntry(FACTION_BLOODSAIL_BUCCANEERS);
        if (!faction)
            return;

        // Players who have earned more than the disguise gave them keep their standing
        ReputationMgr& reputation = player->GetReputationMgr();
        if (reputation.GetReputation(faction) <= StandingOfTheDisguise)
            reputation.SetReputation(faction, reputation.GetBaseReputation(faction));
    }

private:
    static constexpr int32 StandingOfTheDisguise = 6000;
};

void AddSC_cape_of_stranglethorn()
{
    RegisterSpellScript(spell_cape_of_stranglethorn_getting_in_with_the_bloodsail);
    RegisterCreatureAI(npc_cape_of_stranglethorn_baron_revilgaz);
}
