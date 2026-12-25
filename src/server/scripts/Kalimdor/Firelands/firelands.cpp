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

#include "firelands.h"
#include "InstanceScript.h"
#include "Map.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Firelands
{
enum TrashSpells
{
    // Lava Spawn
    SPELL_LAVA_SPAWN_FIREBALL   = 99576,
    SPELL_SPLIT_FRONT           = 101049,
    SPELL_SPLIT_BACK            = 101050
};

enum TrashEvents
{
    EVENT_LAVA_SPAWN_FIREBALL   = 1
};

enum TrashMisc
{
    // Lava Spawns double each time they are killed without a stun, no more of them split when this many are alive
    MAX_LAVA_SPAWNS             = 30
};

class at_fl_ragnaros_spawn : public OnlyOnceAreaTriggerScript
{
public:
    at_fl_ragnaros_spawn() : OnlyOnceAreaTriggerScript("at_fl_ragnaros_spawn") { }

    bool _OnTrigger(Player* player, AreaTriggerEntry const* /*areaTrigger*/) override
    {
        if (InstanceScript* instance = player->GetInstanceScript())
            if (instance->GetBossState(DATA_RAGNAROS) != DONE && instance->GetGuidData(DATA_RAGNAROS).IsEmpty())
                instance->instance->SpawnGroupSpawn(SPAWN_GROUP_ID_RAGNAROS);

        return true;
    }
};

// 53622 - Lava Spawn (Kar the Everburning)
struct npc_firelands_lava_spawn : public ScriptedAI
{
    npc_firelands_lava_spawn(Creature* creature) : ScriptedAI(creature), _diesStunned(false) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        // The spawns stay until they are out of combat for the duration of their summon spell
        if (TempSummon* summon = me->ToTempSummon())
            summon->SetTempSummonType(TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT);

        DoZoneInCombat();
    }

    void Reset() override
    {
        _events.Reset();
        _diesStunned = false;
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_LAVA_SPAWN_FIREBALL, 1s);
    }

    // The stun is already gone when JustDied is called
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (damage >= me->GetHealth())
            _diesStunned = me->HasUnitState(UNIT_STATE_STUNNED);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // Only a stunned spawn does not split when it is killed
        if (_diesStunned)
            return;

        std::list<Creature*> spawns;
        GetCreatureListWithEntryInGrid(spawns, me, me->GetEntry(), 100.0f);
        if (std::count_if(spawns.begin(), spawns.end(), [](Creature const* spawn) { return spawn->IsAlive(); }) >= MAX_LAVA_SPAWNS)
            return;

        DoCastSelf(SPELL_SPLIT_FRONT, true);
        DoCastSelf(SPELL_SPLIT_BACK, true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LAVA_SPAWN_FIREBALL:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.f, true))
                        DoCast(target, SPELL_LAVA_SPAWN_FIREBALL);
                    _events.Repeat(3s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    bool _diesStunned;
};

// 99555 - Summon Lava Jets (Molten Lord)
class spell_firelands_summon_lava_jets : public SpellScript
{
    void HandleDummyEffect(SpellEffIndex /*effIndex*/)
    {
        // The effect value is the spell that lets a lava jet erupt beneath the target
        if (Unit* caster = GetCaster())
            caster->CastSpell(GetHitUnit(), static_cast<uint32>(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_firelands_summon_lava_jets::HandleDummyEffect, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_firelands()
{
    using namespace Firelands;
    new at_fl_ragnaros_spawn();
    RegisterFirelandsCreatureAI(npc_firelands_lava_spawn);
    RegisterSpellScript(spell_firelands_summon_lava_jets);
}
