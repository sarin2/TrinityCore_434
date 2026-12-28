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

/* ScriptData
SDName: Boss_Ragnaros
SD%Complete: 95
SDComment: some spells doesnt work correctly
SDCategory: Molten Core
EndScriptData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "molten_core.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "TemporarySummon.h"

namespace MoltenCore::Ragnaros
{
enum Texts
{
    SAY_SUMMON_MAJ              = 0,
    SAY_ARRIVAL1_RAG            = 1,
    SAY_ARRIVAL2_MAJ            = 2,
    SAY_ARRIVAL3_RAG            = 3,
    SAY_ARRIVAL5_RAG            = 4,
    SAY_REINFORCEMENTS1         = 5,
    SAY_REINFORCEMENTS2         = 6,
    SAY_MIGHT                   = 7,
    SAY_WRATH                   = 8,
    SAY_KILL                    = 9,
    SAY_MAGMABURST              = 10
};

enum Spells
{
    SPELL_ELEMENTAL_FIRE_KILL   = 19773,                   // kills Majordomo Executus
    SPELL_MIGHT_OF_RAGNAROS     = 21154,                   // summons a Flame of Ragnaros
    SPELL_INTENSE_HEAT          = 21155,                   // of the Flame
    SPELL_WRATH_OF_RAGNAROS     = 20566,
    SPELL_LAVA_BURST            = 21158,
    SPELL_MAGMA_BLAST           = 20565,                   // Ranged attack
    SPELL_SONS_OF_FLAME_DUMMY   = 21108,                   // Server side effect
    SPELL_RAGSUBMERGE           = 21107,                   // Stealth aura
    SPELL_RAGEMERGE             = 20568,
    SPELL_MELT_WEAPON           = 21388,
    SPELL_ELEMENTAL_FIRE        = 20564,
    SPELL_ERRUPTION             = 17731
};

enum Events
{
    EVENT_ERUPTION              = 1,
    EVENT_WRATH_OF_RAGNAROS     = 2,
    EVENT_MIGHT_OF_RAGNAROS     = 3,
    EVENT_LAVA_BURST            = 4,
    EVENT_ELEMENTAL_FIRE        = 5,
    EVENT_MAGMA_BLAST           = 6,
    EVENT_SUBMERGE              = 7,

    EVENT_INTRO_1               = 8,
    EVENT_INTRO_2               = 9,
    EVENT_INTRO_3               = 10,
    EVENT_INTRO_4               = 11,
    EVENT_INTRO_5               = 12
};

enum Creatures
{
    NPC_SON_OF_FLAME            = 12143,
    NPC_FLAME_OF_RAGNAROS       = 13148
};

// on the ring round him, all sides but the south one where the raid stands (the exact places are estimates)
Position const SonsOfFlamePos[8] =
{
    { 833.3f, -849.1f, -229.3f, 1.83f },
    { 843.7f, -849.1f, -229.0f, 1.31f },
    { 852.6f, -843.9f, -228.3f, 0.79f },
    { 857.8f, -835.0f, -228.3f, 0.26f },
    { 857.8f, -824.6f, -228.3f, 6.02f },
    { 852.6f, -815.7f, -228.9f, 5.50f },
    { 843.7f, -810.5f, -229.7f, 4.97f },
    { 833.3f, -810.5f, -228.7f, 4.45f }
};

enum Misc
{
    MELT_WEAPON_CHANCE          = 20                       // estimate, "randomly"
};

class boss_ragnaros : public CreatureScript
{
    public:
        boss_ragnaros() : CreatureScript("boss_ragnaros") { }

        struct boss_ragnarosAI : public BossAI
        {
            boss_ragnarosAI(Creature* creature) : BossAI(creature, BOSS_RAGNAROS)
            {
                Initialize();
                _introState = 0;
                me->SetReactState(REACT_PASSIVE);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                SetCombatMovement(false);
            }

            void Initialize()
            {
                _emergeTimer = 90000;
                _hasYelledMagmaBurst = false;
                _hasSubmergedOnce = false;
                _isBanished = false;
            }

            // he is summoned once, his grid has to stay loaded until he is defeated
            void JustAppeared() override
            {
                BossAI::JustAppeared();
                me->setActive(true);
            }

            void JustReachedHome() override
            {
                BossAI::JustReachedHome();
                me->setActive(true);
            }

            void Reset() override
            {
                BossAI::Reset();
                Initialize();
                me->SetUInt32Value(UNIT_NPC_EMOTESTATE, 0);
            }

            void JustEngagedWith(Unit* victim) override
            {
                BossAI::JustEngagedWith(victim);
                events.ScheduleEvent(EVENT_ERUPTION, 15000);
                events.ScheduleEvent(EVENT_WRATH_OF_RAGNAROS, 30000);
                events.ScheduleEvent(EVENT_MIGHT_OF_RAGNAROS, urand(20000, 30000));
                events.ScheduleEvent(EVENT_LAVA_BURST, 10000);
                events.ScheduleEvent(EVENT_ELEMENTAL_FIRE, 3000);
                events.ScheduleEvent(EVENT_MAGMA_BLAST, 2000);
                events.ScheduleEvent(EVENT_SUBMERGE, 180000);
            }

            void KilledUnit(Unit* victim) override
            {
                if (victim->IsPlayer() && urand(0, 99) < 25)
                    Talk(SAY_KILL);
            }

            void DamageTaken(Unit* attacker, uint32& /*damage*/) override
            {
                if (attacker && attacker->GetTypeId() == TYPEID_PLAYER && attacker->HasUnitState(UNIT_STATE_MELEE_ATTACKING)
                    && attacker->GetVictim() == me && me->IsWithinMeleeRange(attacker) && roll_chance_i(MELT_WEAPON_CHANCE))
                    DoCast(attacker, SPELL_MELT_WEAPON, true);
            }

            void JustSummoned(Creature* summon) override
            {
                BossAI::JustSummoned(summon);

                if (summon->GetEntry() == NPC_FLAME_OF_RAGNAROS)
                {
                    summon->SetReactState(REACT_PASSIVE);
                    summon->CastSpell(summon, SPELL_INTENSE_HEAT, true);
                }
            }

            bool HasPlayerInMeleeRange() const
            {
                for (auto const& pair : me->GetCombatManager().GetPvECombatRefs())
                {
                    Unit* target = pair.second->GetOther(me);
                    if (target->GetTypeId() == TYPEID_PLAYER && target->IsAlive() && me->IsWithinMeleeRange(target))
                        return true;
                }
                return false;
            }

            void SummonSonsOfFlame()
            {
                for (Position const& pos : SonsOfFlamePos)
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                        if (Creature* summoned = me->SummonCreature(NPC_SON_OF_FLAME, pos, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 900000))
                            summoned->AI()->AttackStart(target);
            }

            void UpdateAI(uint32 diff) override
            {
                if (_introState != 2)
                {
                    if (!_introState)
                    {
                        me->HandleEmoteCommand(EMOTE_ONESHOT_EMERGE);
                        // Majordomo dies 45 and the fight starts 55 seconds after he rose
                        events.ScheduleEvent(EVENT_INTRO_1, 5000);
                        events.ScheduleEvent(EVENT_INTRO_2, 26000);
                        events.ScheduleEvent(EVENT_INTRO_3, 44500);
                        events.ScheduleEvent(EVENT_INTRO_4, 50500);
                        events.ScheduleEvent(EVENT_INTRO_5, 55000);
                        _introState = 1;
                    }

                    events.Update(diff);

                    while (uint32 eventId = events.ExecuteEvent())
                    {
                        switch (eventId)
                        {
                        case EVENT_INTRO_1:
                            Talk(SAY_ARRIVAL1_RAG);
                            break;
                        case EVENT_INTRO_2:
                            Talk(SAY_ARRIVAL3_RAG);
                            break;
                        case EVENT_INTRO_3:
                            me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                            DoCastAOE(SPELL_ELEMENTAL_FIRE_KILL);
                            break;
                        case EVENT_INTRO_4:
                            Talk(SAY_ARRIVAL5_RAG);
                            break;
                        case EVENT_INTRO_5:
                            me->SetReactState(REACT_AGGRESSIVE);
                            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                            me->SetImmuneToPC(false);
                            _introState = 2;
                            break;
                        default:
                            break;
                        }
                    }
                }
                else
                {
                    if (_isBanished && ((_emergeTimer <= diff) || (instance->GetData(DATA_RAGNAROS_ADDS) >= 8)))
                    {
                        //Become unbanished again
                        me->SetReactState(REACT_AGGRESSIVE);
                        me->SetFaction(FACTION_MONSTER);
                        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, 0);
                        me->HandleEmoteCommand(EMOTE_ONESHOT_EMERGE);
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                            AttackStart(target);
                        instance->SetData(DATA_RAGNAROS_ADDS, 0);
                        events.RescheduleEvent(EVENT_WRATH_OF_RAGNAROS, urand(26000, 31000));

                        //DoCast(me, SPELL_RAGEMERGE); //"phase spells" didnt worked correctly so Ive commented them and wrote solution witch doesnt need core support
                        _isBanished = false;
                    }
                    else if (_isBanished)
                    {
                        _emergeTimer -= diff;
                        //Do nothing while banished
                        return;
                    }

                    //Return since we have no target
                    if (!UpdateVictim())
                        return;

                    events.Update(diff);

                    while (uint32 eventId = events.ExecuteEvent())
                    {
                        switch (eventId)
                        {
                            case EVENT_ERUPTION:
                                DoCastVictim(SPELL_ERRUPTION);
                                events.ScheduleEvent(EVENT_ERUPTION, urand(20000, 45000));
                                break;
                            case EVENT_WRATH_OF_RAGNAROS:
                                DoCastVictim(SPELL_WRATH_OF_RAGNAROS);
                                Talk(SAY_WRATH);
                                events.ScheduleEvent(EVENT_WRATH_OF_RAGNAROS, 25000);
                                break;
                            case EVENT_MIGHT_OF_RAGNAROS:
                                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* unit)
                                    {
                                        return unit->GetTypeId() == TYPEID_PLAYER && unit->GetPowerType() == POWER_MANA && !me->IsWithinMeleeRange(unit) && me->IsWithinDist(unit, 100.0f);
                                    }))
                                {
                                    DoCast(target, SPELL_MIGHT_OF_RAGNAROS);
                                    Talk(SAY_MIGHT);
                                }
                                events.ScheduleEvent(EVENT_MIGHT_OF_RAGNAROS, urand(20000, 30000));
                                break;
                            case EVENT_LAVA_BURST:
                                DoCastVictim(SPELL_LAVA_BURST);
                                events.ScheduleEvent(EVENT_LAVA_BURST, 10000);
                                break;
                            case EVENT_ELEMENTAL_FIRE:
                                DoCastVictim(SPELL_ELEMENTAL_FIRE);
                                events.ScheduleEvent(EVENT_ELEMENTAL_FIRE, urand(10000, 14000));
                                break;
                            case EVENT_MAGMA_BLAST:
                                if (!me->IsWithinMeleeRange(me->GetVictim()))
                                {
                                    // with nobody in front of him everybody is a target
                                    if (HasPlayerInMeleeRange())
                                        DoCastVictim(SPELL_MAGMA_BLAST);
                                    else if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                                        DoCast(target, SPELL_MAGMA_BLAST);

                                    if (!_hasYelledMagmaBurst)
                                    {
                                        //Say our dialog
                                        Talk(SAY_MAGMABURST);
                                        _hasYelledMagmaBurst = true;
                                    }
                                }
                                events.ScheduleEvent(EVENT_MAGMA_BLAST, 2500);
                                break;
                            case EVENT_SUBMERGE:
                            {
                                if (!_isBanished)
                                {
                                    //Creature spawning and ragnaros becomming unattackable
                                    //is not very well supported in the core //no it really isnt
                                    //so added normaly spawning and banish workaround and attack again after 90 secs.
                                    me->AttackStop();
                                    ResetThreatList();
                                    me->SetReactState(REACT_PASSIVE);
                                    me->InterruptNonMeleeSpells(false);
                                    //Root self
                                    //DoCast(me, 23973);
                                    me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                                    me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_SUBMERGED);
                                    me->HandleEmoteCommand(EMOTE_ONESHOT_SUBMERGE);
                                    instance->SetData(DATA_RAGNAROS_ADDS, 0);

                                    if (!_hasSubmergedOnce)
                                    {
                                        Talk(SAY_REINFORCEMENTS1);

                                        SummonSonsOfFlame();

                                        _hasSubmergedOnce = true;
                                        _isBanished = true;
                                        //DoCast(me, SPELL_RAGSUBMERGE);
                                        _emergeTimer = 90000;

                                    }
                                    else
                                    {
                                        Talk(SAY_REINFORCEMENTS2);

                                        SummonSonsOfFlame();

                                        _isBanished = true;
                                        //DoCast(me, SPELL_RAGSUBMERGE);
                                        _emergeTimer = 90000;
                                    }

                                    // a friendly creature has no valid targets, so the sons have to be summoned before
                                    me->SetFaction(FACTION_FRIENDLY);
                                }
                                events.ScheduleEvent(EVENT_SUBMERGE, 180000);
                                break;
                            }
                            default:
                                break;
                        }

                        if (_isBanished)
                            return;
                    }

                    DoMeleeAttackIfReady();
                }
            }

        private:
            uint32 _emergeTimer;
            uint8 _introState;
            bool _hasYelledMagmaBurst;
            bool _hasSubmergedOnce;
            bool _isBanished;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetMoltenCoreAI<boss_ragnarosAI>(creature);
        }
};

class npc_son_of_flame : public CreatureScript
{
    public:
        npc_son_of_flame() : CreatureScript("npc_SonOfFlame") { }

        struct npc_son_of_flameAI : public ScriptedAI //didnt work correctly in EAI for me...
        {
            npc_son_of_flameAI(Creature* creature) : ScriptedAI(creature)
            {
                instance = me->GetInstanceScript();
            }

            void JustDied(Unit* /*killer*/) override
            {
                instance->SetData(DATA_RAGNAROS_ADDS, 1);
            }

            void UpdateAI(uint32 /*diff*/) override
            {
                if (!UpdateVictim())
                    return;

                DoMeleeAttackIfReady();
            }

        private:
            InstanceScript* instance;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetMoltenCoreAI<npc_son_of_flameAI>(creature);
        }
};
}

void AddSC_boss_ragnaros()
{
    using namespace MoltenCore;
    using namespace MoltenCore::Ragnaros;
    new boss_ragnaros();
    new npc_son_of_flame();
}
