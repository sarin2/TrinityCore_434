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
#include "CreatureAIImpl.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Durotar
{
enum VoodooSpells
{
    SPELL_BREW      = 16712, // Special Brew
    SPELL_GHOSTLY   = 16713, // Ghostly
    SPELL_HEX1      = 16707, // Hex
    SPELL_HEX2      = 16708, // Hex
    SPELL_HEX3      = 16709, // Hex
    SPELL_GROW      = 16711, // Grow
    SPELL_LAUNCH    = 16716, // Launch (Whee!)
};

// 17009
class spell_voodoo : public SpellScriptLoader
{
    public:
        spell_voodoo() : SpellScriptLoader("spell_voodoo") { }

        class spell_voodoo_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_BREW, SPELL_GHOSTLY, SPELL_HEX1, SPELL_HEX2, SPELL_HEX3, SPELL_GROW, SPELL_LAUNCH });
            }

            void HandleDummy(SpellEffIndex /*effIndex*/)
            {
                uint32 spellid = RAND(SPELL_BREW, SPELL_GHOSTLY, RAND(SPELL_HEX1, SPELL_HEX2, SPELL_HEX3), SPELL_GROW, SPELL_LAUNCH);
                if (Unit* target = GetHitUnit())
                    GetCaster()->CastSpell(target, spellid, false);
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_voodoo_SpellScript::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_voodoo_SpellScript();
        }
};

class spell_zuni_lvl_1_trigger_aura : public SpellScript
{
    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetCaster(), GetSpellInfo()->Effects[EFFECT_0].BasePoints, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_zuni_lvl_1_trigger_aura::HandleDummy, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }
};

/*######
## Quest 25187: Lost in the Floods
######*/

enum LostInTheFloods
{
    QUEST_LOST_IN_THE_FLOODS    = 25187,
    NPC_THONK                   = 39323,

    EVENT_SPYGLASS_FLY          = 1,
    EVENT_SPYGLASS_END          = 2
};

struct SpyglassView
{
    uint32 Telescope;   // invisible creature through whose eyes the player looks
    uint32 Credit;
    Position Target;    // the person who waits there
};

SpyglassView const SpyglassViews[] =
{
    { 39320, 39357, {  49.2f, -4220.3f, 35.4f } },  // Raggaran
    { 39345, 39358, { 562.0f, -4103.4f, 16.8f } },  // the flooded hut of Grandmatron Tekla
    { 39346, 39359, { 728.6f, -4256.4f, 20.0f } },  // Misha Tor'kren
    { 39347, 39360, { 349.9f, -3857.9f, 21.2f } }   // Zen'Taji
};

float constexpr SPYGLASS_TOWER_RADIUS   = 30.0f;    // the spyglass only works on the watchtower of Razor Hill, where Thonk stands
float constexpr SPYGLASS_MOVE_LIMIT     = 5.0f;     // who walks away puts the spyglass down
float constexpr SPYGLASS_VIEW_DISTANCE  = 35.0f;
float constexpr SPYGLASS_VIEW_HEIGHT    = 14.0f;

struct npc_durotar_watershed_telescope : public ScriptedAI
{
    npc_durotar_watershed_telescope(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player || player->GetViewpoint())
        {
            me->DespawnOrUnsummon();
            return;
        }

        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        me->setActive(true);

        _playerGUID = player->GetGUID();
        _playerPosition = player->GetPosition();
        player->SetViewpoint(me, true);
        _watching = true;

        _events.ScheduleEvent(EVENT_SPYGLASS_FLY, 1s);
        _events.ScheduleEvent(EVENT_SPYGLASS_END, 8s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_watching)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsAlive() || player->IsInCombat() || player->GetExactDist(_playerPosition) > SPYGLASS_MOVE_LIMIT)
        {
            PutDown(false);
            me->DespawnOrUnsummon();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SPYGLASS_FLY:
                    // the view closes in on the place
                    me->GetMotionMaster()->MovePoint(0, me->GetFirstCollisionPosition(SPYGLASS_VIEW_DISTANCE - 15.0f, 0.0f), false);
                    break;
                case EVENT_SPYGLASS_END:
                    PutDown(true);
                    me->DespawnOrUnsummon();
                    return;
                default:
                    break;
            }
        }
    }

private:
    void PutDown(bool complete)
    {
        if (!_watching)
            return;

        _watching = false;

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        {
            if (player->GetViewpoint() == me)
                player->SetViewpoint(me, false);

            if (complete)
                for (SpyglassView const& view : SpyglassViews)
                    if (view.Telescope == me->GetEntry())
                        player->KilledMonsterCredit(view.Credit);
        }
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    Position _playerPosition;
    bool _watching = false;
};

// 73817 - Thonk's Spyglass
class spell_durotar_thonks_spyglass : public SpellScript
{
    bool Load() override
    {
        return GetCaster()->GetTypeId() == TYPEID_PLAYER;
    }

    static SpyglassView const* GetNextView(Player const* player)
    {
        if (Quest const* quest = sObjectMgr->GetQuestTemplate(QUEST_LOST_IN_THE_FLOODS))
            for (SpyglassView const& view : SpyglassViews)
                for (uint8 i = 0; i < QUEST_OBJECTIVES_COUNT; ++i)
                    if (quest->RequiredNpcOrGo[i] == int32(view.Credit) && player->GetReqKillOrCastCurrentCount(QUEST_LOST_IN_THE_FLOODS, view.Credit) < quest->RequiredNpcOrGoCount[i])
                        return &view;

        return nullptr;
    }

    SpellCastResult CheckTower()
    {
        Player* player = GetCaster()->ToPlayer();
        if (player->GetViewpoint())
            return SPELL_FAILED_NOT_READY;

        if (player->GetQuestStatus(QUEST_LOST_IN_THE_FLOODS) != QUEST_STATUS_INCOMPLETE || !player->FindNearestCreature(NPC_THONK, SPYGLASS_TOWER_RADIUS))
            return SPELL_FAILED_INCORRECT_AREA;

        return SPELL_CAST_OK;
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        SpyglassView const* view = GetNextView(player);
        if (!view)
            return;

        // seen from the direction of the tower
        Position pos = view->Target;
        float angle = std::atan2(player->GetPositionY() - view->Target.GetPositionY(), player->GetPositionX() - view->Target.GetPositionX());
        pos.m_positionX += std::cos(angle) * SPYGLASS_VIEW_DISTANCE;
        pos.m_positionY += std::sin(angle) * SPYGLASS_VIEW_DISTANCE;
        pos.m_positionZ += SPYGLASS_VIEW_HEIGHT;
        pos.SetOrientation(Position::NormalizeOrientation(angle + float(M_PI)));
        player->SummonCreature(view->Telescope, pos, TEMPSUMMON_TIMED_DESPAWN, 12s, 0, player->GetGUID());
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_durotar_thonks_spyglass::CheckTower);
        OnEffectHitTarget.Register(&spell_durotar_thonks_spyglass::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};
}

void AddSC_durotar()
{
    using namespace Durotar;
    new spell_voodoo();
    RegisterSpellScript(spell_zuni_lvl_1_trigger_aura);
    RegisterCreatureAI(npc_durotar_watershed_telescope);
    RegisterSpellScript(spell_durotar_thonks_spyglass);
}
