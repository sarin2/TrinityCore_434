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
#include "Battlefield/BattlefieldTB.h"
#include "Containers.h"
#include "DBCStores.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace TolBarad
{
using namespace Battlefields::TB;

enum TBSpiritGuide
{
    SPELL_CHANNEL_SPIRIT_HEAL = 22011,

    GOSSIP_OPTION_ID_SLAGWORKS = 0,
    GOSSIP_OPTION_ID_IRONCLAD_GARRISON = 1,
    GOSSIP_OPTION_ID_WARDENS_VIGIL = 2,
    GOSSIP_OPTION_ID_EAST_SPIRE = 3,
    GOSSIP_OPTION_ID_WEST_SPIRE = 4,
    GOSSIP_OPTION_ID_SOUTH_SPIRE = 5,
};

class npc_tb_spirit_guide : public CreatureScript
{
    public:
        npc_tb_spirit_guide() : CreatureScript("npc_tb_spirit_guide") { }

        struct npc_tb_spirit_guideAI : public ScriptedAI
        {
            npc_tb_spirit_guideAI(Creature* creature) : ScriptedAI(creature) { }

            void UpdateAI(uint32 /*diff*/) override
            {
                if (!me->HasUnitState(UNIT_STATE_CASTING))
                    DoCast(me, SPELL_CHANNEL_SPIRIT_HEAL);
            }

            bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
            {
                CloseGossipMenuFor(player);

                uint32 areaId = 0;
                switch (gossipListId)
                {
                    case GOSSIP_OPTION_ID_SLAGWORKS:
                        areaId = TB_GY_SLAGWORKS;
                        break;
                    case GOSSIP_OPTION_ID_IRONCLAD_GARRISON:
                        areaId = TB_GY_IRONCLAD_GARRISON;
                        break;
                    case GOSSIP_OPTION_ID_WARDENS_VIGIL:
                        areaId = TB_GY_WARDENS_VIGIL;
                        break;
                    case GOSSIP_OPTION_ID_EAST_SPIRE:
                        areaId = TB_GY_EAST_SPIRE;
                        break;
                    case GOSSIP_OPTION_ID_WEST_SPIRE:
                        areaId = TB_GY_WEST_SPIRE;
                        break;
                    case GOSSIP_OPTION_ID_SOUTH_SPIRE:
                        areaId = TB_GY_SOUTH_SPIRE;
                        break;
                    default:
                        return true;
                }

                if (WorldSafeLocsEntry const* safeLoc = sWorldSafeLocsStore.LookupEntry(areaId))
                    player->TeleportTo(safeLoc->Continent, safeLoc->Loc.X, safeLoc->Loc.Y, safeLoc->Loc.Z, 0);
                return true;
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_tb_spirit_guideAI(creature);
        }
};

// Siege mode needs a spire within 60 yards, the targets on it are up to 100 yards above the vehicle
constexpr float SiegeCannonRange = 150.0f;

// 85122 - Siege Cannon
class spell_tb_siege_cannon : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_DEPLOY_SIEGE_MODE, SPELL_SIEGE_CANNON_MISSILE });
    }

    // The spell itself has no usable destination, the missile has to be sent to one of the targets on the nearby spire
    void HandleLaunch(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Creature* turret = GetCaster() ? GetCaster()->ToCreature() : nullptr;
        if (!turret)
            return;

        // The turret is a wild summon, so it does not vanish on its own when the siege engine is destroyed or leaves siege mode
        Unit* siegeEngine = turret->IsSummon() ? turret->ToTempSummon()->GetSummoner() : nullptr;
        if (!siegeEngine || !siegeEngine->IsAlive() || !siegeEngine->HasAura(SPELL_DEPLOY_SIEGE_MODE))
        {
            turret->DespawnOrUnsummon(1ms);
            return;
        }

        std::vector<Creature*> targets;
        turret->GetCreatureListWithEntryInGrid(targets, NPC_TOWER_CANNON_TARGET, SiegeCannonRange);
        if (targets.empty())
            return;

        turret->CastSpell(Trinity::Containers::SelectRandomContainerElement(targets)->GetPosition(), SPELL_SIEGE_CANNON_MISSILE, true);
    }

    void Register() override
    {
        OnEffectLaunch.Register(&spell_tb_siege_cannon::HandleLaunch, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// 85125 - Siege Cannon
class spell_tb_siege_cannon_damage : public SpellScript
{
    // Only the map cells around the impact are searched, the origin of the spire can be in another one although the spire was hit
    void AddSpire(std::list<WorldObject*>& targets)
    {
        for (uint32 entry : { GO_WEST_SPIRE, GO_EAST_SPIRE, GO_SOUTH_SPIRE })
            if (GameObject* spire = GetCaster()->FindNearestGameObject(entry, SiegeCannonRange))
                if (std::find(targets.begin(), targets.end(), spire) == targets.end())
                    targets.push_back(spire);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_tb_siege_cannon_damage::AddSpire, EFFECT_0, TARGET_GAMEOBJECT_DEST_AREA);
    }
};

enum MagnestsHowDoTheyWork
{
    SPELL_SCRAPS = 88440
};

// 88443 - Scrap Master Summon
class spell_tb_scrap_master_summon : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SCRAPS });
    }

    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(nullptr, SPELL_SCRAPS);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_tb_scrap_master_summon::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};
}

void AddSC_tol_barad()
{
    using namespace TolBarad;
    new npc_tb_spirit_guide();
    RegisterSpellScript(spell_tb_siege_cannon);
    RegisterSpellScript(spell_tb_siege_cannon_damage);
    RegisterSpellScript(spell_tb_scrap_master_summon);
}
