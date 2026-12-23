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

/*
 * Ordered alphabetically using scriptname.
 * Scriptnames of files in this file should be prefixed with "npc_pet_warlock_".
 */

#include "ScriptMgr.h"
#include "CellImpl.h"
#include "EventMap.h"
#include "GridNotifiersImpl.h"
#include "PassiveAI.h"
#include "ScriptedCreature.h"
#include "TemporarySummon.h"
#include "Timer.h"

namespace Pets::Warlock
{
enum Spells
{
    // Hand of Gul'dan
    SPELL_WARLOCK_CURSE_OF_GULDAN           = 86000,
    SPELL_WARLOCK_AURA_OF_FOREBODING_R1     = 89604,
    SPELL_WARLOCK_AURA_OF_FOREBODING_R2     = 89605,
    SPELL_WARLOCK_FOREBODING_ROOT_R1        = 93974,
    SPELL_WARLOCK_FOREBODING_STUN_R1        = 93975,
    SPELL_WARLOCK_FOREBODING_ROOT_R2        = 93987,
    SPELL_WARLOCK_FOREBODING_STUN_R2        = 93986,

    // Guardians
    SPELL_WARLOCK_BANE_OF_AGONY             = 980,
    SPELL_WARLOCK_BANE_OF_DOOM              = 603,
    SPELL_DOOMGUARD_DOOM_BOLT               = 85692,
    SPELL_INFERNAL_IMMOLATION               = 19483
};

enum Events
{
    EVENT_FOREBODING_STUN                   = 1
};

// Doomguard, Infernal and Ebon Imp attack the enemy that suffers from their master's Bane of Doom or Bane of Agony.
// Without such an enemy they help their master like any other guardian
struct npc_pet_warlock_guardian : public ScriptedAI
{
    npc_pet_warlock_guardian(Creature* creature) : ScriptedAI(creature), _baneCheckTimer(0) { }

    void UpdateAI(uint32 diff) override
    {
        if (UpdateBaneVictim(diff))
            DoMeleeAttackIfReady();
    }

protected:
    bool UpdateBaneVictim(uint32 diff)
    {
        _baneCheckTimer.Update(diff);
        if (_baneCheckTimer.Passed())
        {
            _baneCheckTimer.Reset(1 * IN_MILLISECONDS);
            if (Unit* target = SelectBaneTarget())
            {
                me->EngageWithTarget(target);
                AttackStart(target);
            }
        }

        return UpdateVictim();
    }

private:
    // Returns nullptr when there is no reason to change the current victim
    Unit* SelectBaneTarget() const
    {
        static constexpr float BANE_SEARCH_RANGE = 40.0f;

        ObjectGuid const ownerGUID = me->GetOwnerGUID();
        if (ownerGUID.IsEmpty() || (me->GetVictim() && HasBaneOf(me->GetVictim(), ownerGUID)))
            return nullptr;

        std::vector<Unit*> enemies;
        Trinity::AnyUnfriendlyUnitInObjectRangeCheck check(me, me, BANE_SEARCH_RANGE);
        Trinity::UnitListSearcher<Trinity::AnyUnfriendlyUnitInObjectRangeCheck> searcher(me, enemies, check);
        Cell::VisitAllObjects(me, searcher, BANE_SEARCH_RANGE);

        Unit* nearest = nullptr;
        for (Unit* enemy : enemies)
            if (HasBaneOf(enemy, ownerGUID) && me->IsValidAttackTarget(enemy))
                if (!nearest || me->GetDistance(enemy) < me->GetDistance(nearest))
                    nearest = enemy;

        return nearest;
    }

    static bool HasBaneOf(Unit const* target, ObjectGuid const& ownerGUID)
    {
        return target->HasAura(SPELL_WARLOCK_BANE_OF_DOOM, ownerGUID) || target->HasAura(SPELL_WARLOCK_BANE_OF_AGONY, ownerGUID);
    }

    TimeTrackerSmall _baneCheckTimer;
};

struct npc_pet_warlock_doomguard : public npc_pet_warlock_guardian
{
    npc_pet_warlock_doomguard(Creature* creature) : npc_pet_warlock_guardian(creature), _castTimer(0) { }

    void AttackStart(Unit* who) override
    {
        AttackStartCaster(who, 25.0f);
    }

    void UpdateAI(uint32 diff) override
    {
        _castTimer.Update(diff);

        if (!UpdateBaneVictim(diff) || me->HasUnitState(UNIT_STATE_CASTING) || !_castTimer.Passed())
            return;

        // Out of range or line of sight, wait for the movement to catch up
        if (DoCastVictim(SPELL_DOOMGUARD_DOOM_BOLT) != SPELL_CAST_OK)
            _castTimer.Reset(500);
    }

private:
    TimeTrackerSmall _castTimer;
};

// The meteor leaves an invisible summon behind which carries the area aura
struct npc_pet_warlock_hand_of_guldan : public NullCreatureAI
{
    npc_pet_warlock_hand_of_guldan(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        // The area spells are cast by the summon, so it has to share the enemies of the warlock
        me->SetOwnerGUID(summoner->GetGUID());
        if (summoner->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PLAYER_CONTROLLED))
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PLAYER_CONTROLLED);

        // Added directly because a cast in the name of the warlock could miss the summon
        summoner->AddAura(SPELL_WARLOCK_CURSE_OF_GULDAN, me);

        uint32 rootSpellId = 0;
        if (summoner->HasAura(SPELL_WARLOCK_AURA_OF_FOREBODING_R2))
        {
            rootSpellId = SPELL_WARLOCK_FOREBODING_ROOT_R2;
            _stunSpellId = SPELL_WARLOCK_FOREBODING_STUN_R2;
        }
        else if (summoner->HasAura(SPELL_WARLOCK_AURA_OF_FOREBODING_R1))
        {
            rootSpellId = SPELL_WARLOCK_FOREBODING_ROOT_R1;
            _stunSpellId = SPELL_WARLOCK_FOREBODING_STUN_R1;
        }

        if (!rootSpellId)
            return;

        DoCastSelf(rootSpellId, CastSpellExtraArgs(summoner->GetGUID()));
        _events.ScheduleEvent(EVENT_FOREBODING_STUN, 6s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_FOREBODING_STUN)
            DoCastSelf(_stunSpellId, CastSpellExtraArgs(me->GetOwnerGUID()));
    }

private:
    EventMap _events;
    uint32 _stunSpellId = 0;
};

struct npc_pet_warlock_infernal : public npc_pet_warlock_guardian
{
    npc_pet_warlock_infernal(Creature* creature) : npc_pet_warlock_guardian(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        DoCastSelf(SPELL_INFERNAL_IMMOLATION, true);
    }
};
}

void AddSC_warlock_pet_scripts()
{
    using namespace Pets::Warlock;
    RegisterCreatureAI(npc_pet_warlock_doomguard);
    RegisterCreatureAI(npc_pet_warlock_guardian);
    RegisterCreatureAI(npc_pet_warlock_hand_of_guldan);
    RegisterCreatureAI(npc_pet_warlock_infernal);
}
