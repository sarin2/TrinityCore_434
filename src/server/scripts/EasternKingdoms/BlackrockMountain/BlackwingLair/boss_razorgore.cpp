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
#include "blackwing_lair.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"

namespace BlackwingLair::Razorgore
{
enum Say
{
    SAY_EGGS_BROKEN1        = 0,
    SAY_EGGS_BROKEN2        = 1,
    SAY_EGGS_BROKEN3        = 2,
    SAY_DEATH               = 3,
};

enum Spells
{
    SPELL_POSSESS           = 19832,
    SPELL_MIND_EXHAUSTION   = 23958,
    SPELL_EXPLOSION         = 20038,
    SPELL_WARMING_FLAMES    = 23040,

    SPELL_CLEAVE            = 19632,
    SPELL_WARSTOMP          = 24375,
    SPELL_FIREBALLVOLLEY    = 22425,
    SPELL_CONFLAGRATION     = 23023
};

enum Summons
{
    NPC_BLACKWING_LEGIONNAIRE   = 12416,
    NPC_BLACKWING_MAGE          = 12420,
    NPC_DEATH_TALON_DRAGONSPAWN = 12422
};

enum Misc
{
    MAX_ORCS                = 40,
    MAX_DRAGONSPAWN         = 12
};

enum EVENTS
{
    EVENT_CLEAVE            = 1,
    EVENT_STOMP             = 2,
    EVENT_FIREBALL          = 3,
    EVENT_CONFLAGRATION     = 4,
    EVENT_SUMMON            = 5
};

Position const SummonPosition[8] =
{
    {-7661.207520f, -1043.268188f, 407.199554f, 6.280452f},
    {-7644.145020f, -1065.628052f, 407.204956f, 0.501492f},
    {-7624.260742f, -1095.196899f, 407.205017f, 0.544694f},
    {-7608.501953f, -1116.077271f, 407.199921f, 0.816443f},
    {-7531.841797f, -1063.765381f, 407.199615f, 2.874187f},
    {-7547.319336f, -1040.971924f, 407.205078f, 3.789175f},
    {-7568.547852f, -1013.112488f, 407.204926f, 3.773467f},
    {-7584.175781f, -989.6691289f, 407.199585f, 4.527447f},
};

class boss_razorgore : public CreatureScript
{
public:
    boss_razorgore() : CreatureScript("boss_razorgore") { }

    struct boss_razorgoreAI : public BossAI
    {
        boss_razorgoreAI(Creature* creature) : BossAI(creature, DATA_RAZORGORE_THE_UNTAMED)
        {
            Initialize();
        }

        void Initialize()
        {
            secondPhase = false;
            exploding = false;
        }

        void Reset() override
        {
            _Reset();

            Initialize();
            instance->SetData(DATA_EGG_EVENT, NOT_STARTED);
        }

        void JustEngagedWith(Unit* who) override
        {
            BossAI::JustEngagedWith(who);

            instance->SetData(DATA_EGG_EVENT, IN_PROGRESS);
            events.ScheduleEvent(EVENT_SUMMON, 30000); // 45 seconds since patch 6.0.3
        }

        void JustDied(Unit* /*killer*/) override
        {
            _JustDied();
            Talk(SAY_DEATH);
        }

        // The orb does not replace this AI, the eggs and the adds go on while he is controlled
        void OnCharmed(bool /*isNew*/) override
        {
            if (me->IsCharmed() || !me->IsEngaged())
                return;

            DoZoneInCombat();
            if (!me->IsInCombat())
                EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
        }

        void AttackStart(Unit* who) override
        {
            if (me->IsCharmed())
                me->Attack(who, true);
            else
                BossAI::AttackStart(who);
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (!me->IsCharmed())
                BossAI::MoveInLineOfSight(who);
        }

        void JustSummoned(Creature* summon) override
        {
            BossAI::JustSummoned(summon);

            // whoever holds the orb is their first target
            if (Unit* controller = me->GetCharmer())
                AddThreat(controller, 1000.0f, summon);
        }

        void SummonAdds()
        {
            uint32 orcs = 0;
            uint32 dragonspawn = 0;
            for (ObjectGuid const& guid : summons)
                if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                    if (summon->IsAlive())
                        ++(summon->GetEntry() == NPC_DEATH_TALON_DRAGONSPAWN ? dragonspawn : orcs);

            for (uint8 i = urand(2, 5); i > 0; --i)
            {
                uint32 const entry = RAND(NPC_BLACKWING_LEGIONNAIRE, NPC_BLACKWING_MAGE, NPC_DEATH_TALON_DRAGONSPAWN);
                if (entry == NPC_DEATH_TALON_DRAGONSPAWN ? dragonspawn >= MAX_DRAGONSPAWN : orcs >= MAX_ORCS)
                    continue;

                if (me->SummonCreature(entry, SummonPosition[urand(0, 7)], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30000))
                    ++(entry == NPC_DEATH_TALON_DRAGONSPAWN ? dragonspawn : orcs);
            }
        }

        // Dead before the last egg is broken he takes the whole room with him and everything starts again
        void Explode()
        {
            exploding = false;
            me->RemoveCharmAuras();
            Talk(SAY_DEATH);
            DoCastAOE(SPELL_EXPLOSION, true);
            EnterEvadeMode(EVADE_REASON_OTHER);
        }

        void DoChangePhase()
        {
            events.CancelEvent(EVENT_SUMMON);

            // the adds run back to their corners and are gone
            for (ObjectGuid const& guid : summons)
                if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                    if (summon->IsAlive())
                    {
                        summon->SetReactState(REACT_PASSIVE);
                        summon->AI()->EnterEvadeMode();
                        summon->DespawnOrUnsummon(10000);
                    }

            events.ScheduleEvent(EVENT_CLEAVE, 15000);
            events.ScheduleEvent(EVENT_STOMP, 35000);
            events.ScheduleEvent(EVENT_FIREBALL, 7000);
            events.ScheduleEvent(EVENT_CONFLAGRATION, 12000);

            secondPhase = true;
            me->RemoveAllAuras();
            DoCastSelf(SPELL_WARMING_FLAMES, true);
        }

        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_EGG_DESTROYED:
                    Talk(RAND(SAY_EGGS_BROKEN1, SAY_EGGS_BROKEN2, SAY_EGGS_BROKEN3));
                    break;
                case ACTION_PHASE_TWO:
                    DoChangePhase();
                    break;
                default:
                    break;
            }
        }

        void DamageTaken(Unit* /*who*/, uint32& damage) override
        {
            if (!secondPhase && damage >= me->GetHealth())
            {
                damage = 0;
                // nothing happens in the moment between the last egg and the second phase
                exploding = instance->GetData(DATA_EGG_EVENT) != DONE;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (exploding)
            {
                Explode();
                return;
            }

            if (me->IsCharmed())
            {
                if (me->GetVictim() && !me->IsValidAttackTarget(me->GetVictim()))
                    me->AttackStop();
            }
            else if (!UpdateVictim())
                return;

            events.Update(diff);

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_CLEAVE:
                        DoCastVictim(SPELL_CLEAVE);
                        events.ScheduleEvent(EVENT_CLEAVE, urand(7000, 10000));
                        break;
                    case EVENT_STOMP:
                        DoCastVictim(SPELL_WARSTOMP);
                        events.ScheduleEvent(EVENT_STOMP, urand(15000, 25000));
                        break;
                    case EVENT_FIREBALL:
                        DoCastVictim(SPELL_FIREBALLVOLLEY);
                        events.ScheduleEvent(EVENT_FIREBALL, urand(12000, 15000));
                        break;
                    case EVENT_CONFLAGRATION:
                        DoCastVictim(SPELL_CONFLAGRATION);
                        events.ScheduleEvent(EVENT_CONFLAGRATION, 30000);
                        break;
                    case EVENT_SUMMON:
                        SummonAdds();
                        events.ScheduleEvent(EVENT_SUMMON, urand(12000, 17000));
                        break;
                }

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;
            }
            DoMeleeAttackIfReady();
        }

    private:
        bool secondPhase;
        bool exploding;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetBlackwingLairAI<boss_razorgoreAI>(creature);
    }
};

class go_orb_of_domination : public GameObjectScript
{
    public:
        go_orb_of_domination() : GameObjectScript("go_orb_of_domination") { }

        struct go_orb_of_dominationAI : public GameObjectAI
        {
            go_orb_of_dominationAI(GameObject* go) : GameObjectAI(go), instance(go->GetInstanceScript()) { }

            InstanceScript* instance;

            bool GossipHello(Player* player) override
            {
                // only while there are eggs left, and never twice in a row for the same player
                if (instance->GetData(DATA_EGG_EVENT) == IN_PROGRESS && !player->HasAura(SPELL_MIND_EXHAUSTION))
                    if (Creature* razorgore = instance->GetCreature(DATA_RAZORGORE_THE_UNTAMED))
                        if (!razorgore->IsCharmed())
                            player->CastSpell(razorgore, SPELL_POSSESS);
                return true;
            }
        };

        GameObjectAI* GetAI(GameObject* go) const override
        {
            return GetBlackwingLairAI<go_orb_of_dominationAI>(go);
        }
};

// 19832 - Possess
class spell_razorgore_possess : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_MIND_EXHAUSTION });
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* caster = GetCaster())
            caster->CastSpell(caster, SPELL_MIND_EXHAUSTION, true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_razorgore_possess::HandleRemove, EFFECT_0, SPELL_AURA_MOD_POSSESS, AURA_EFFECT_HANDLE_REAL);
    }
};

class spell_egg_event : public SpellScriptLoader
{
    public:
        spell_egg_event() : SpellScriptLoader("spell_egg_event") { }

        class spell_egg_eventSpellScript : public SpellScript
        {
            void HandleOnHit()
            {
                if (InstanceScript* instance = GetCaster()->GetInstanceScript())
                    instance->SetData(DATA_EGG_EVENT, SPECIAL);
            }

            void Register() override
            {
                OnHit.Register(&spell_egg_eventSpellScript::HandleOnHit);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_egg_eventSpellScript();
        }
};
}

void AddSC_boss_razorgore()
{
    using namespace BlackwingLair;
    using namespace BlackwingLair::Razorgore;
    new boss_razorgore();
    new go_orb_of_domination();
    RegisterSpellScript(spell_razorgore_possess);
    new spell_egg_event();
}
