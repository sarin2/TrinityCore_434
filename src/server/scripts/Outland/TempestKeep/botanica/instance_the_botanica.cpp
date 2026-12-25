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
#include "Containers.h"
#include "Creature.h"
#include "InstanceScript.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "the_botanica.h"

namespace Botanica
{
enum BotanicaTrash
{
    // Bloodwarder Steward
    SPELL_ARCANE_FLURRY_RANDOM_TARGET   = 34824,

    // Bloodwarder Falconer
    NPC_BLOODFALCON                     = 18155
};

class instance_the_botanica : public InstanceMapScript
{
    public:
        instance_the_botanica() : InstanceMapScript(BotanicaScriptName, 553) { }

        struct instance_the_botanica_InstanceMapScript : public InstanceScript
        {
            instance_the_botanica_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(EncounterCount);
            }

            void OnCreatureCreate(Creature* creature) override
            {
                switch (creature->GetEntry())
                {
                    case NPC_COMMANDER_SARANNIS:
                        CommanderSarannisGUID = creature->GetGUID();
                        break;
                    case NPC_HIGH_BOTANIST_FREYWINN:
                        HighBotanistFreywinnGUID = creature->GetGUID();
                        break;
                    case NPC_THORNGRIN_THE_TENDER:
                        ThorngrinTheTenderGUID = creature->GetGUID();
                        break;
                    case NPC_LAJ:
                        LajGUID = creature->GetGUID();
                        break;
                    case NPC_WARP_SPLINTER:
                        WarpSplinterGUID = creature->GetGUID();
                        break;
                    default:
                        break;
                }
            }

            ObjectGuid GetGuidData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_COMMANDER_SARANNIS:
                        return CommanderSarannisGUID;
                    case DATA_HIGH_BOTANIST_FREYWINN:
                        return HighBotanistFreywinnGUID;
                    case DATA_THORNGRIN_THE_TENDER:
                        return ThorngrinTheTenderGUID;
                    case DATA_LAJ:
                        return LajGUID;
                    case DATA_WARP_SPLINTER:
                        return WarpSplinterGUID;
                    default:
                        break;
                }

                return ObjectGuid::Empty;
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                switch (type)
                {
                    case DATA_COMMANDER_SARANNIS:
                    case DATA_HIGH_BOTANIST_FREYWINN:
                    case DATA_THORNGRIN_THE_TENDER:
                    case DATA_LAJ:
                    case DATA_WARP_SPLINTER:
                        break;
                    default:
                        break;
                }

                return true;
            }

        protected:
            ObjectGuid CommanderSarannisGUID;
            ObjectGuid HighBotanistFreywinnGUID;
            ObjectGuid ThorngrinTheTenderGUID;
            ObjectGuid LajGUID;
            ObjectGuid WarpSplinterGUID;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_the_botanica_InstanceMapScript(map);
        }
};

// 34822 - Arcane Flurry (triggered every second by 34821)
class spell_botanica_arcane_flurry : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_ARCANE_FLURRY_RANDOM_TARGET });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (targets.size() > 1)
            Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), SPELL_ARCANE_FLURRY_RANDOM_TARGET, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_botanica_arcane_flurry::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_botanica_arcane_flurry::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 34852 - Call of the Falcon
class spell_botanica_call_of_the_falcon : public AuraScript
{
    // "Designates the target which nearby birds attack". The search range is an estimate, it keeps birds of other groups out of the fight.
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* caster = GetCaster();
        Unit* target = GetTarget();
        if (!caster)
            return;

        std::vector<Creature*> falcons;
        caster->GetCreatureListWithEntryInGrid(falcons, NPC_BLOODFALCON, 30.0f);
        for (Creature* falcon : falcons)
        {
            if (!falcon->IsAlive() || !falcon->IsAIEnabled() || falcon->IsCharmed())
                continue;

            falcon->EngageWithTarget(target);
            falcon->GetThreatManager().FixateTarget(target);
            _falcons.push_back(falcon->GetGUID());
        }
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        for (ObjectGuid const& guid : _falcons)
            if (Creature* falcon = ObjectAccessor::GetCreature(*target, guid))
                if (falcon->GetThreatManager().GetFixateTarget() == target)
                    falcon->GetThreatManager().ClearFixate();
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_botanica_call_of_the_falcon::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_botanica_call_of_the_falcon::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }

private:
    GuidVector _falcons;
};
}

void AddSC_instance_the_botanica()
{
    using namespace Botanica;
    new instance_the_botanica;
    RegisterSpellScript(spell_botanica_arcane_flurry);
    RegisterSpellScript(spell_botanica_call_of_the_falcon);
}
