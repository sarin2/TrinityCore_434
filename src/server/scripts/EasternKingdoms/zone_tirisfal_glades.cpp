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
#include "Creature.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace TirisfalGlades
{
/*######
## Quest 26800: Recruitment
######*/

enum Recruitment
{
    NPC_DARNELL                     = 49337,
    QUEST_RECRUITMENT               = 26800,
    SPELL_REVERSE_CAST_RIDE_VEHICLE = 91945, // Also gives the credit to the summoner of Darnell
    SPELL_YELLOW_ARROW              = 92230
};

// 49340 - Scarlet Corpse
// Darnell is only visible for the player who called him, so a corpse of the world cannot see and enter him.
// He carries a copy that belongs to the same player, the corpse itself comes back after a while.
struct npc_deathknell_scarlet_corpse : public ScriptedAI
{
    npc_deathknell_scarlet_corpse(Creature* creature) : ScriptedAI(creature), _checkTimer(500), _carried(false) { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 500;

        if (me->IsSummon())
        {
            if (!me->GetVehicle())
                me->DespawnOrUnsummon();
            return;
        }

        if (_carried)
            return;

        std::vector<Creature*> porters;
        me->GetCreatureListWithEntryInGrid(porters, NPC_DARNELL, 5.0f);
        for (Creature* darnell : porters)
        {
            Unit* summoner = darnell->IsSummon() ? darnell->ToTempSummon()->GetSummoner() : nullptr;
            Player* player = summoner ? summoner->ToPlayer() : nullptr;
            Vehicle* vehicle = darnell->GetVehicleKit();
            if (!player || !vehicle || !vehicle->GetAvailableSeatCount() || player->GetQuestStatus(QUEST_RECRUITMENT) != QUEST_STATUS_INCOMPLETE)
                continue;

            if (Creature* corpse = me->SummonCreature(me->GetEntry(), me->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID()))
            {
                corpse->RemoveAurasDueToSpell(SPELL_YELLOW_ARROW);
                corpse->EnterVehicle(darnell);
            }

            _carried = true;
            darnell->CastSpell(me, SPELL_REVERSE_CAST_RIDE_VEHICLE, true);
            me->DespawnOrUnsummon(500ms);
            break;
        }
    }

    void JustAppeared() override
    {
        _carried = false;
    }

private:
    uint32 _checkTimer;
    bool _carried;
};

/*######
## Quest 25046: A Daughter's Embrace
######*/

enum DaughtersEmbrace
{
    QUEST_A_DAUGHTERS_EMBRACE       = 25046
};

enum QuestCompanionSpells
{
    SPELL_SUMMON_LILIAN_VOSS        = 73306,
    SPELL_SUMMON_DARNELL            = 91938
};

// 91938 - Summon Darnell, 73306 - Summon Lilian Voss (Guardian)
// The companion belongs to the quest: the spell is cast again when the player comes back to life or logs in, and the companion leaves when the quest is over.
class spell_tirisfal_quest_companion : public AuraScript
{
    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        // Lilian leaves on her own at the end of her scene, only a player who gives up the quest has to be left by her
        uint32 entry = GetSpellInfo()->Effects[EFFECT_0].MiscValue;
        if (entry != NPC_DARNELL && player->GetQuestStatus(QUEST_A_DAUGHTERS_EMBRACE) != QUEST_STATUS_NONE)
        {
            // When she fell she comes back to a player who waits for her, not only to one who goes on to the next area (time is an estimate)
            if (player->GetQuestStatus(QUEST_A_DAUGHTERS_EMBRACE) == QUEST_STATUS_INCOMPLETE)
            {
                player->m_Events.AddEventAtOffset([player]()
                {
                    if (player->IsInWorld() && player->IsAlive() && !player->HasAura(SPELL_SUMMON_LILIAN_VOSS)
                        && player->GetQuestStatus(QUEST_A_DAUGHTERS_EMBRACE) == QUEST_STATUS_INCOMPLETE)
                        player->CastSpell(player, SPELL_SUMMON_LILIAN_VOSS, true);
                }, 15s);
            }
            return;
        }

        std::list<Creature*> companions;
        player->GetAllMinionsByEntry(companions, entry);
        for (Creature* companion : companions)
            companion->DespawnOrUnsummon();
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_tirisfal_quest_companion::HandleRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// The aura is saved with the character, the companion is not
class player_tirisfal_quest_companion : public PlayerScript
{
public:
    player_tirisfal_quest_companion() : PlayerScript("player_tirisfal_quest_companion") { }

    void OnLogin(Player* player, bool /*firstLogin*/) override
    {
        for (uint32 spellId : { SPELL_SUMMON_LILIAN_VOSS, SPELL_SUMMON_DARNELL })
        {
            if (!player->HasAura(spellId))
                continue;

            player->RemoveAurasDueToSpell(spellId);
            if (player->IsAlive())
                player->CastSpell(player, spellId, true);
        }
    }
};
}

void AddSC_tirisfal_glades()
{
    using namespace TirisfalGlades;

    RegisterCreatureAI(npc_deathknell_scarlet_corpse);
    RegisterSpellScript(spell_tirisfal_quest_companion);
    new player_tirisfal_quest_companion();
}
