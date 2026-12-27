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
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "pit_of_saron.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace PitOfSaron
{
enum Spells
{
    SPELL_FIREBALL              = 69583, //Ymirjar Flamebearer
    SPELL_HELLFIRE              = 69586,
    SPELL_TACTICAL_BLINK        = 69584,
    SPELL_FROST_BREATH          = 69527, //Iceborn Proto-Drake
    SPELL_LEAPING_FACE_MAUL     = 69504, // Geist Ambusher
    SPELL_SUMMON_UNDEAD         = 69516, // Ymirjar Deathbringer
    SPELL_EMPOWERED_SHADOW_BOLT = 69528,
    SPELL_EMPOWERED_SHADOW_BOLT_H = 70281,

    // Opening
    SPELL_NECROMANTIC_POWER     = 69347,
    SPELL_STRANGULATING         = 69413,
    SPELL_RAISE_DEAD            = 69350,
    SPELL_EMPOWERED_BLIZZARD    = 70132,
    SPELL_ICE_LANCE_VOLLEY      = 70464,
    SPELL_SHRIEK_OF_HIGHBORNE   = 70512,

    // Sindragosa's attack
    SPELL_FROST_BOMB            = 70521,
    SPELL_CALL_OF_JAINA         = 70525,
    SPELL_CALL_OF_SYLVANAS      = 70639,
    SPELL_ARCANE_FORM           = 70573
};

enum Events
{
    // Ymirjar Flamebearer
    EVENT_FIREBALL              = 1,
    EVENT_TACTICAL_BLINK        = 2,
};

bool ScheduledIcicleSummons::Execute(uint64 /*time*/, uint32 /*diff*/)
{
    if (roll_chance_i(12))
    {
        _trigger->CastSpell(_trigger, SPELL_ICICLE_SUMMON, true);
        _trigger->m_Events.AddEvent(new ScheduledIcicleSummons(_trigger), _trigger->m_Events.CalculateTime(urand(20000, 35000)));
    }
    else
        _trigger->m_Events.AddEvent(new ScheduledIcicleSummons(_trigger), _trigger->m_Events.CalculateTime(urand(1000, 20000)));

    return true;
}

class npc_ymirjar_flamebearer : public CreatureScript
{
    public:
        npc_ymirjar_flamebearer() : CreatureScript("npc_ymirjar_flamebearer") { }

        struct npc_ymirjar_flamebearerAI: public ScriptedAI
        {
            npc_ymirjar_flamebearerAI(Creature* creature) : ScriptedAI(creature)
            {
            }

            void Reset() override
            {
                _events.Reset();
            }

            void JustEngagedWith(Unit* /*who*/) override
            {
                _events.ScheduleEvent(EVENT_FIREBALL, 4000);
                _events.ScheduleEvent(EVENT_TACTICAL_BLINK, 15000);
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
                        case EVENT_FIREBALL:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                                DoCast(target, SPELL_FIREBALL);
                            _events.RescheduleEvent(EVENT_FIREBALL, 5000);
                            break;
                        case EVENT_TACTICAL_BLINK:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                                DoCast(target, SPELL_TACTICAL_BLINK);
                            DoCast(me, SPELL_HELLFIRE);
                            _events.RescheduleEvent(EVENT_TACTICAL_BLINK, 12000);
                            break;
                        default:
                            break;
                    }
                }

                DoMeleeAttackIfReady();
            }

        private:
            EventMap _events;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetPitOfSaronAI<npc_ymirjar_flamebearerAI>(creature);
        }
};

// The helpers rise when somebody attacks her
struct npc_ymirjar_deathbringer : public ScriptedAI
{
    npc_ymirjar_deathbringer(Creature* creature) : ScriptedAI(creature), _summons(me) { }

    void Reset() override
    {
        _scheduler.CancelAll();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        // the second one on the ramp has her group around her from the start
        bool const isAlone = me->GetHomePosition().GetPositionX() < 900.0f;
        if (isAlone)
            DoCastSelf(SPELL_SUMMON_UNDEAD);

        _scheduler.Schedule(2s, [this, isAlone](TaskContext /*context*/)
        {
            if (!isAlone)
                return;

            for (uint8 i = 0; i < 4; ++i)
            {
                Position pos = me->GetNearPosition(6.0f, float(M_PI) * (0.25f + 0.5f * i));
                if (Creature* helper = me->SummonCreature(i % 2 ? NPC_YMIRJAR_WRATHBRINGER : NPC_YMIRJAR_FLAMEBEARER, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 60000))
                {
                    helper->CastSpell(helper, SPELL_RAISE_DEAD, true);
                    if (Unit* victim = me->GetVictim())
                        helper->AI()->AttackStart(victim);
                }
            }
        }).Schedule(4s, [this](TaskContext context)
        {
            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.0f, true))
                DoCast(target, IsHeroic() ? SPELL_EMPOWERED_SHADOW_BOLT_H : SPELL_EMPOWERED_SHADOW_BOLT);
            context.Repeat(8s);
        });
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        _summons.DespawnAll();
        ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _scheduler.Update(diff);

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
    SummonList _summons;
};

class npc_iceborn_protodrake : public CreatureScript
{
    public:
        npc_iceborn_protodrake() : CreatureScript("npc_iceborn_protodrake") { }

        struct npc_iceborn_protodrakeAI: public ScriptedAI
        {
            npc_iceborn_protodrakeAI(Creature* creature) : ScriptedAI(creature)
            {
                Initialize();
            }

            void Initialize()
            {
                _frostBreathCooldown = 5000;
            }

            void Reset() override
            {
                Initialize();
            }

            void JustEngagedWith(Unit* /*who*/) override
            {
                if (Vehicle* _vehicle = me->GetVehicleKit())
                    _vehicle->RemoveAllPassengers();
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                if (_frostBreathCooldown < diff)
                {
                    DoCastVictim(SPELL_FROST_BREATH);
                    _frostBreathCooldown = 10000;
                }
                else
                    _frostBreathCooldown -= diff;

                DoMeleeAttackIfReady();
            }

        private:
            uint32 _frostBreathCooldown;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetPitOfSaronAI<npc_iceborn_protodrakeAI>(creature);
        }
};

class npc_geist_ambusher : public CreatureScript
{
    public:
        npc_geist_ambusher() : CreatureScript("npc_geist_ambusher") { }

        struct npc_geist_ambusherAI: public ScriptedAI
        {
            npc_geist_ambusherAI(Creature* creature) : ScriptedAI(creature)
            {
                Initialize();
            }

            void Initialize()
            {
                _leapingFaceMaulCooldown = 9000;
            }

            void Reset() override
            {
                Initialize();
            }

            void JustEngagedWith(Unit* who) override
            {
                if (who->GetTypeId() != TYPEID_PLAYER)
                    return;

                // the max range is determined by aggro range
                if (me->GetDistance(who) > 5.0f)
                    DoCast(who, SPELL_LEAPING_FACE_MAUL);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                if (_leapingFaceMaulCooldown < diff)
                {
                    // minimum range, only somebody who is farther away can be a target
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, -5.0f, true))
                        DoCast(target, SPELL_LEAPING_FACE_MAUL);
                    _leapingFaceMaulCooldown = urand(9000, 14000);
                }
                else
                    _leapingFaceMaulCooldown -= diff;

                DoMeleeAttackIfReady();
            }

        private:
            uint32 _leapingFaceMaulCooldown;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetPitOfSaronAI<npc_geist_ambusherAI>(creature);
        }
};

class spell_trash_npc_glacial_strike : public SpellScriptLoader
{
    public:
        spell_trash_npc_glacial_strike() : SpellScriptLoader("spell_trash_npc_glacial_strike") { }

        class spell_trash_npc_glacial_strike_AuraScript : public AuraScript
        {
            void PeriodicTick(AuraEffect const* /*aurEff*/)
            {
                if (GetTarget()->IsFullHealth())
                {
                    GetTarget()->RemoveAura(GetId(), ObjectGuid::Empty, 0, AuraRemoveFlags::ByEnemySpell);
                    PreventDefaultAction();
                }
            }

            void Register() override
            {
                OnEffectPeriodic.Register(&spell_trash_npc_glacial_strike_AuraScript::PeriodicTick, EFFECT_2, SPELL_AURA_PERIODIC_DAMAGE_PERCENT);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_trash_npc_glacial_strike_AuraScript();
        }
};

class npc_pit_of_saron_icicle : public CreatureScript
{
    public:
        npc_pit_of_saron_icicle() : CreatureScript("npc_pit_of_saron_icicle") { }

        struct npc_pit_of_saron_icicleAI : public PassiveAI
        {
            npc_pit_of_saron_icicleAI(Creature* creature) : PassiveAI(creature)
            {
                me->SetDisplayFromModel(0);
            }

            void IsSummonedBy(Unit* summoner) override
            {
                _summonerGUID = summoner->GetGUID();

                _scheduler.Schedule(Milliseconds(3650), [this](TaskContext /*context*/)
                {
                    DoCastSelf(SPELL_ICICLE_FALL_TRIGGER, true);
                    DoCastSelf(SPELL_ICICLE_FALL_VISUAL);

                    if (Unit* caster = ObjectAccessor::GetUnit(*me, _summonerGUID))
                        caster->RemoveDynObject(SPELL_ICICLE_SUMMON);
                });
            }

            void UpdateAI(uint32 diff) override
            {
                _scheduler.Update(diff);
            }

        private:
            TaskScheduler _scheduler;
            ObjectGuid _summonerGUID;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetPitOfSaronAI<npc_pit_of_saron_icicleAI>(creature);
        }
};


class spell_pos_ice_shards : public SpellScriptLoader
{
    public:
        spell_pos_ice_shards() : SpellScriptLoader("spell_pos_ice_shards") { }

        class spell_pos_ice_shards_SpellScript : public SpellScript
        {
            bool Load() override
            {
                // This script should execute only in Pit of Saron
                return InstanceHasScript(GetCaster(), PoSScriptName);
            }

            void HandleScriptEffect(SpellEffIndex /*effIndex*/)
            {
                if (GetHitPlayer())
                    GetCaster()->GetInstanceScript()->SetData(DATA_ICE_SHARDS_HIT, 1);
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_pos_ice_shards_SpellScript::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_pos_ice_shards_SpellScript();
        }
};

enum OpeningTexts
{
    // Tyrannus
    SAY_OPENING_INTRUDERS       = 4,
    SAY_OPENING_FODDER          = 5,
    SAY_OPENING_LAST_MEMORY     = 6,
    SAY_OPENING_MINIONS         = 7,

    // Jaina
    SAY_JAINA_ATTACK            = 6,
    SAY_JAINA_MONSTER           = 7,
    SAY_JAINA_FORGIVE_ME        = 8,
    SAY_JAINA_ON_YOUR_OWN       = 9,
    SAY_JAINA_FREE_SLAVES       = 10,

    // Sylvanas
    SAY_SYLVANAS_ATTACK         = 5,
    SAY_SYLVANAS_WEAKLINGS      = 6,
    SAY_SYLVANAS_ON_YOUR_OWN    = 7,
    SAY_SYLVANAS_FREE_SLAVES    = 8
};

uint32 constexpr OpeningChampionCount = 12;

Position const OpeningPortalPos = { 434.6f, 212.3f, 528.8f, 6.2f };
Position const OpeningTyrannusLeavePos = { 760.0f, 250.0f, 640.0f };
Position const OpeningNecrolytePos[] = { { 497.3f, 247.9f, 528.8f }, { 496.8f, 198.9f, 528.8f } };
Position const OpeningChampionPos[OpeningChampionCount] =
{
    { 450.5f, 212.3f, 528.8f, 5.96f },
    { 444.0f, 197.7f, 528.8f, 6.23f },
    { 446.7f, 228.6f, 528.8f, 6.18f },
    { 443.3f, 192.3f, 528.8f, 6.26f },
    { 447.4f, 222.8f, 528.8f, 0.32f },
    { 449.8f, 206.7f, 528.8f, 6.03f },
    { 446.3f, 195.0f, 528.8f, 6.24f },
    { 449.2f, 226.2f, 528.8f, 0.11f },
    { 452.9f, 209.1f, 528.8f, 6.16f },
    { 447.3f, 213.9f, 528.8f, 6.19f },  // the last three fight with other weapons
    { 445.8f, 206.1f, 528.8f, 5.86f },
    { 446.5f, 210.0f, 528.8f, 6.10f }
};

// Jaina or Sylvanas at the entrance. Her champions attack, Tyrannus kills and raises them, she has to destroy them.
struct npc_pos_opening_leader : public ScriptedAI
{
    npc_pos_opening_leader(Creature* creature) : ScriptedAI(creature), _summons(me), _started(false) { }

    void DoAction(int32 action) override
    {
        if (action != ACTION_START_OPENING || _started)
            return;

        _started = true;
        me->SetReactState(REACT_PASSIVE);

        TyrannusTalk(SAY_OPENING_INTRUDERS);
        _scheduler.Schedule(5s, [this](TaskContext /*context*/)
        {
            SummonChampions();
        }).Schedule(6s, [this](TaskContext /*context*/)
        {
            TyrannusTalk(SAY_OPENING_FODDER);
        }).Schedule(20s, [this](TaskContext /*context*/)
        {
            SendChampions();
            if (IsAlliance())
                ScheduleAllianceScene();
            else
                ScheduleHordeScene();
        });
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    bool IsAlliance() const { return me->GetEntry() == NPC_JAINA_PART1; }

    Creature* GetTyrannus() const
    {
        InstanceScript* instance = me->GetInstanceScript();
        return instance ? ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_TYRANNUS_OPENING)) : nullptr;
    }

    void TyrannusTalk(uint8 group) const
    {
        if (Creature* tyrannus = GetTyrannus())
            tyrannus->AI()->Talk(group);
    }

    template <class Function>
    void ForEach(bool raised, Function&& function)
    {
        // the function may remove summons
        GuidList const guids(_summons.begin(), _summons.end());
        for (ObjectGuid const& guid : guids)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if ((summon->GetEntry() == NPC_CORRUPTED_CHAMPION) == raised)
                    function(summon);
    }

    void SummonChampions()
    {
        for (uint32 i = 0; i < OpeningChampionCount; ++i)
        {
            uint32 entry = i < 9 ? (IsAlliance() ? NPC_CHAMPION_1_ALLIANCE : NPC_CHAMPION_1_HORDE) : (IsAlliance() ? NPC_CHAMPION_2_ALLIANCE : NPC_CHAMPION_2_HORDE);
            if (Creature* champion = me->SummonCreature(entry, OpeningPortalPos))
            {
                champion->SetReactState(REACT_PASSIVE);
                champion->SetImmuneToAll(true);
                champion->GetMotionMaster()->MovePoint(0, OpeningChampionPos[i]);
            }
        }
    }

    void SendChampions()
    {
        Talk(IsAlliance() ? SAY_JAINA_ATTACK : SAY_SYLVANAS_ATTACK);

        uint32 count[2] = { };
        ForEach(false, [&count](Creature* champion)
        {
            uint32 const side = champion->GetPositionY() > 211.0f ? 0 : 1;
            // half a circle in front of the necrolyte
            float const angle = float(M_PI) * (0.6f + 0.13f * count[side]++);
            Position pos = OpeningNecrolytePos[side];
            pos.m_positionX += 5.0f * std::cos(angle);
            pos.m_positionY += 5.0f * std::sin(angle);
            champion->GetMotionMaster()->MovePoint(0, pos);
        });
    }

    void LiftChampions(float height)
    {
        ForEach(false, [height](Creature* champion)
        {
            champion->GetMotionMaster()->Clear();
            champion->StopMoving();
            champion->SetDisableGravity(true);
            champion->CastSpell(champion, SPELL_STRANGULATING, true);
            Position pos = champion->GetPosition();
            pos.m_positionZ += height;
            champion->GetMotionMaster()->MoveTakeoff(0, pos, 3.0f);
        });
    }

    void StrikeChampions()
    {
        if (Creature* tyrannus = GetTyrannus())
            tyrannus->CastSpell(tyrannus, SPELL_NECROMANTIC_POWER, true);
    }

    void KillChampions()
    {
        ForEach(false, [](Creature* champion) { champion->KillSelf(); });
    }

    void RaiseChampions()
    {
        ForEach(false, [this](Creature* champion)
        {
            Position pos = champion->GetPosition();
            champion->UpdateGroundPositionZ(pos.GetPositionX(), pos.GetPositionY(), pos.m_positionZ);
            champion->DespawnOrUnsummon();

            if (Creature* undead = me->SummonCreature(NPC_CORRUPTED_CHAMPION, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30000))
            {
                undead->SetReactState(REACT_PASSIVE);
                undead->CastSpell(undead, SPELL_RAISE_DEAD, true);
            }
        });
    }

    void KillUndead()
    {
        ForEach(true, [](Creature* undead)
        {
            if (undead->IsAlive())
                undead->KillSelf();
        });
    }

    void TyrannusLeaves()
    {
        if (Creature* tyrannus = GetTyrannus())
        {
            tyrannus->GetMotionMaster()->MovePoint(0, OpeningTyrannusLeavePos, false);
            tyrannus->DespawnOrUnsummon(15s);
        }
    }

    void ScheduleAllianceScene()
    {
        _scheduler.Schedule(5s, [this](TaskContext /*context*/)
        {
            TyrannusTalk(SAY_OPENING_LAST_MEMORY);
        }).Schedule(8s, [this](TaskContext /*context*/)
        {
            LiftChampions(5.0f);
        }).Schedule(15s, [this](TaskContext /*context*/)
        {
            StrikeChampions();
        }).Schedule(16s, [this](TaskContext /*context*/)
        {
            KillChampions();
        }).Schedule(17s, [this](TaskContext /*context*/)
        {
            Talk(SAY_JAINA_MONSTER);
        }).Schedule(20s, [this](TaskContext /*context*/)
        {
            RaiseChampions();
        }).Schedule(21s, [this](TaskContext /*context*/)
        {
            TyrannusTalk(SAY_OPENING_MINIONS);
        }).Schedule(26s, [this](TaskContext /*context*/)
        {
            DoCastSelf(SPELL_EMPOWERED_BLIZZARD);
            TyrannusLeaves();
        }).Schedule(28s, [this](TaskContext /*context*/)
        {
            Talk(SAY_JAINA_FORGIVE_ME);
        }).Schedule(Milliseconds(30500), [this](TaskContext context)
        {
            // one volley for each of the two groups
            me->CastStop();
            DoCastAOE(SPELL_ICE_LANCE_VOLLEY, true);
            if (!context.GetRepeatCounter())
                context.Repeat(1s);
        }).Schedule(Milliseconds(33500), [this](TaskContext /*context*/)
        {
            KillUndead();
        }).Schedule(34s, [this](TaskContext /*context*/)
        {
            Talk(SAY_JAINA_ON_YOUR_OWN);
        }).Schedule(40s, [this](TaskContext /*context*/)
        {
            Talk(SAY_JAINA_FREE_SLAVES);
        });
    }

    void ScheduleHordeScene()
    {
        _scheduler.Schedule(Milliseconds(500), [this](TaskContext /*context*/)
        {
            TyrannusTalk(SAY_OPENING_LAST_MEMORY);
        }).Schedule(Milliseconds(4500), [this](TaskContext /*context*/)
        {
            LiftChampions(3.0f);
        }).Schedule(Milliseconds(11500), [this](TaskContext /*context*/)
        {
            StrikeChampions();
        }).Schedule(13s, [this](TaskContext /*context*/)
        {
            KillChampions();
        }).Schedule(Milliseconds(14300), [this](TaskContext /*context*/)
        {
            Talk(SAY_SYLVANAS_WEAKLINGS);
        }).Schedule(Milliseconds(16500), [this](TaskContext /*context*/)
        {
            RaiseChampions();
        }).Schedule(Milliseconds(18300), [this](TaskContext /*context*/)
        {
            TyrannusTalk(SAY_OPENING_MINIONS);
        }).Schedule(22s, [this](TaskContext /*context*/)
        {
            // cast time and flight take about three seconds
            DoCastAOE(SPELL_SHRIEK_OF_HIGHBORNE);
        }).Schedule(23s, [this](TaskContext /*context*/)
        {
            TyrannusLeaves();
        }).Schedule(26s, [this](TaskContext /*context*/)
        {
            KillUndead();
        }).Schedule(30s, [this](TaskContext /*context*/)
        {
            Talk(SAY_SYLVANAS_ON_YOUR_OWN);
        }).Schedule(34s, [this](TaskContext /*context*/)
        {
            Talk(SAY_SYLVANAS_FREE_SLAVES);
        });
    }

    TaskScheduler _scheduler;
    SummonList _summons;
    bool _started;
};

enum OutroTexts
{
    // Gorkun Ironskull and Martin Victus
    SAY_SLAVES_OWE_YOU          = 1,
    SAY_SLAVES_TESTAMENT        = 2,

    // Jaina and Sylvanas
    SAY_OUTRO_TAKE_COVER        = 0,
    SAY_OUTRO_FROST_QUEEN_GONE  = 1,
    SAY_OUTRO_COULD_NOT_SAVE    = 2
};

Position const SlaveLeaderSpeechPos = { 1035.0f, 150.0f, 628.2f };
Position const ShelterPos           = { 1062.0f, 93.0f, 631.1f, 1.9f };
Position const BarrierLineStart     = { 1050.1f, 101.3f, 627.7f, 0.43f };
Position const SindragosaRisePos    = { 900.0f, 180.0f, 560.0f, 0.0f };
Position const SindragosaHoverPos   = { 984.0f, 165.0f, 665.0f, 0.0f };
Position const SindragosaLeavePos   = { 860.0f, 330.0f, 720.0f, 0.0f };
Position const HallsDoorPos         = { 1095.0f, 243.0f, 629.7f };
Position const FrostBombPos[] =
{
    { 1093.3f, 160.9f, 628.2f },
    { 1056.5f, 171.0f, 628.2f },
    { 1022.8f, 158.3f, 628.2f },
    { 1003.8f, 140.4f, 628.2f },
    { 1010.3f, 179.5f, 628.2f },
    { 976.3f, 132.3f, 628.2f },
    { 985.2f, 163.1f, 628.2f },
    { 1042.3f, 198.7f, 628.2f }
};

// Jaina or Sylvanas after the death of Tyrannus. She saves the group from Sindragosa, the freed slaves die.
struct npc_pos_outro_leader : public ScriptedAI
{
    npc_pos_outro_leader(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetVisible(false);

        _scheduler.Schedule(15s, [this](TaskContext /*context*/)
        {
            if (Creature* slaveLeader = GetSlaveLeader())
            {
                slaveLeader->SetFacingToObject(me);
                slaveLeader->SetWalk(false);
                slaveLeader->GetMotionMaster()->MovePoint(0, SlaveLeaderSpeechPos);
                slaveLeader->AI()->Talk(SAY_SLAVES_OWE_YOU);
            }
        }).Schedule(32s, [this](TaskContext /*context*/)
        {
            if (Creature* slaveLeader = GetSlaveLeader())
                slaveLeader->AI()->Talk(SAY_SLAVES_TESTAMENT);
        }).Schedule(37s, [this](TaskContext /*context*/)
        {
            if (Creature* sindragosa = me->SummonCreature(NPC_SINDRAGOSA, SindragosaRisePos, TEMPSUMMON_TIMED_DESPAWN, 45000))
            {
                _sindragosaGUID = sindragosa->GetGUID();
                sindragosa->SetReactState(REACT_PASSIVE);
                sindragosa->SetDisableGravity(true);
                sindragosa->SetCanFly(true);
                sindragosa->GetMotionMaster()->MovePoint(0, SindragosaHoverPos, false, 25.0f);
            }
        }).Schedule(43s, [this](TaskContext /*context*/)
        {
            me->SetFacingTo(ShelterPos.GetOrientation());
            me->SetVisible(true);
            Talk(SAY_OUTRO_TAKE_COVER);
        }).Schedule(Milliseconds(44500), [this](TaskContext /*context*/)
        {
            uint32 const spellId = me->GetEntry() == NPC_JAINA_PART2 ? SPELL_CALL_OF_JAINA : SPELL_CALL_OF_SYLVANAS;
            for (MapReference const& ref : me->GetMap()->GetPlayers())
                if (Player* player = ref.GetSource())
                    if (player->IsAlive() && !player->IsGameMaster())
                        me->CastSpell(player, spellId, true);

            SetBarrier(true);
        }).Schedule(47s, [this](TaskContext context)
        {
            Creature* sindragosa = ObjectAccessor::GetCreature(*me, _sindragosaGUID);
            if (!sindragosa)
                return;

            sindragosa->CastSpell(sindragosa, SPELL_FROST_BOMB, true);
            if (context.GetRepeatCounter() < 5)
                context.Repeat(1s);
            else
                sindragosa->GetMotionMaster()->MovePoint(0, SindragosaLeavePos, false, 25.0f);
        }).Schedule(Milliseconds(55500), [this](TaskContext /*context*/)
        {
            SetBarrier(false);
        }).Schedule(58s, [this](TaskContext /*context*/)
        {
            Talk(SAY_OUTRO_FROST_QUEEN_GONE);
        }).Schedule(67s, [this](TaskContext /*context*/)
        {
            if (me->GetEntry() == NPC_JAINA_PART2)
                Talk(SAY_OUTRO_COULD_NOT_SAVE);
        }).Schedule(75s, [this](TaskContext /*context*/)
        {
            me->SetWalk(false);
            me->SetHomePosition(HallsDoorPos);
            me->GetMotionMaster()->MovePoint(0, HallsDoorPos);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    // a wall of arcane flames in the mouth of the tunnel, carried by the row of bunnies that stands there
    void SetBarrier(bool apply)
    {
        std::vector<Creature*> bunnies;
        GetCreatureListWithEntryInGrid(bunnies, me, NPC_ELM_BUNNY, 40.0f);
        for (Creature* bunny : bunnies)
        {
            float const offset = (bunny->GetPositionY() - BarrierLineStart.GetPositionY()) * std::cos(BarrierLineStart.GetOrientation())
                - (bunny->GetPositionX() - BarrierLineStart.GetPositionX()) * std::sin(BarrierLineStart.GetOrientation());
            if (std::fabs(offset) > 2.0f)
                continue;

            if (apply)
                bunny->CastSpell(bunny, SPELL_ARCANE_FORM, true);
            else
                bunny->RemoveAurasDueToSpell(SPELL_ARCANE_FORM);
        }
    }

    Creature* GetSlaveLeader() const
    {
        InstanceScript* instance = me->GetInstanceScript();
        return instance ? ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_SLAVE_LEADER)) : nullptr;
    }

    TaskScheduler _scheduler;
    ObjectGuid _sindragosaGUID;
};

// 70521 - Frost Bomb
class spell_pos_frost_bomb : public SpellScript
{
    void SetDest(SpellDestination& dest)
    {
        dest.Relocate(Trinity::Containers::SelectRandomContainerElement(FrostBombPos));
    }

    // nothing else can kill the freed slaves
    void MakeKillable()
    {
        if (Creature* slave = GetHitCreature())
        {
            slave->SetUnkillable(false);
            slave->ResetNoNpcDamageBelowPctHealthValue();
        }
    }

    void Register() override
    {
        BeforeHit.Register(&spell_pos_frost_bomb::MakeKillable);
        OnDestinationTargetSelect.Register(&spell_pos_frost_bomb::SetDest, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};

// 70525 - Call of Jaina
// 70639 - Call of Sylvanas
class spell_pos_call_of_the_leader : public SpellScript
{
    void SetDest(SpellDestination& dest)
    {
        dest.Relocate(ShelterPos);
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_pos_call_of_the_leader::SetDest, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};

class at_pos_opening : public OnlyOnceAreaTriggerScript
{
    public:
        at_pos_opening() : OnlyOnceAreaTriggerScript("at_pos_opening") { }

        bool _OnTrigger(Player* player, AreaTriggerEntry const* /*areaTrigger*/) override
        {
            InstanceScript* instance = player->GetInstanceScript();
            // not again when a saved instance is entered
            if (instance && instance->GetBossState(DATA_GARFROST) != DONE && instance->GetBossState(DATA_ICK) != DONE)
                if (Creature* leader = ObjectAccessor::GetCreature(*player, instance->GetGuidData(DATA_JAINA_SYLVANAS_1)))
                    leader->AI()->DoAction(ACTION_START_OPENING);
            return true;
        }
};

enum AmbushTexts
{
    SAY_TYRANNUS_AMBUSH_1       = 3,
    SAY_TYRANNUS_AMBUSH_2       = 4,
    SAY_RESCUED_SLAVE           = 0
};

class at_pos_ambush : public OnlyOnceAreaTriggerScript
{
    public:
        at_pos_ambush(char const* name, bool second) : OnlyOnceAreaTriggerScript(name), _second(second) { }

        bool _OnTrigger(Player* player, AreaTriggerEntry const* /*areaTrigger*/) override
        {
            InstanceScript* instance = player->GetInstanceScript();
            if (!instance || instance->GetBossState(DATA_TYRANNUS) == DONE)
                return true;

            if (Creature* tyrannus = ObjectAccessor::GetCreature(*player, instance->GetGuidData(DATA_TYRANNUS)))
                tyrannus->AI()->Talk(_second ? SAY_TYRANNUS_AMBUSH_2 : SAY_TYRANNUS_AMBUSH_1);

            if (_second)
                SendTroop(player->GetMap());
            return true;
        }

    private:
        // three rows march from the ice wall down the ramp
        static void SendTroop(Map* map)
        {
            for (uint8 row = 0; row < 3; ++row)
                for (uint8 column = 0; column < 4; ++column)
                {
                    Position const start(922.0f + 4.0f * column, -48.0f - 4.0f * row, 592.0f, 1.5f);
                    Position const end(928.0f + 4.0f * column, 22.0f - 4.0f * row, 575.5f, 1.5f);
                    if (Creature* soldier = map->SummonCreature(row < 2 ? NPC_FALLEN_WARRIOR : NPC_WRATHBONE_COLDWRAITH, start))
                    {
                        soldier->SetHomePosition(end);
                        soldier->GetMotionMaster()->MovePoint(0, end, true, 5.0f);
                    }
                }
        }

        bool const _second;
};

class at_pos_rescued_slave : public OnlyOnceAreaTriggerScript
{
    public:
        at_pos_rescued_slave() : OnlyOnceAreaTriggerScript("at_pos_rescued_slave") { }

        bool _OnTrigger(Player* player, AreaTriggerEntry const* areaTrigger) override
        {
            InstanceScript* instance = player->GetInstanceScript();
            if (!instance)
                return true;

            if (instance->GetBossState(DATA_GARFROST) != DONE)
            {
                // somebody came along too early
                ResetAreaTriggerDone(player, areaTrigger);
                return true;
            }

            if (instance->GetBossState(DATA_ICK) == DONE)
                return true;

            // the original sends the slave of the Alliance to the Horde as well
            if (Creature* slave = player->GetMap()->SummonCreature(NPC_RESCUED_SLAVE_ALLIANCE, { 742.0f, -72.0f, 511.3f, 0.7f }))
            {
                slave->SetReactState(REACT_PASSIVE);
                slave->SetImmuneToAll(true);
                slave->AI()->Talk(SAY_RESCUED_SLAVE);
                slave->GetMotionMaster()->MovePoint(0, 800.0f, -14.0f, 509.0f);
                slave->DespawnOrUnsummon(20s);
            }
            return true;
        }
};

enum TyrannusEventCavernEmote
{
    SAY_TYRANNUS_CAVERN_ENTRANCE = 3
};

class at_pit_cavern_entrance : public AreaTriggerScript
{
    public:
        at_pit_cavern_entrance() : AreaTriggerScript("at_pit_cavern_entrance") { }

        bool OnTrigger(Player* player, AreaTriggerEntry const* /*areaTrigger*/) override
        {
            if (InstanceScript* instance = player->GetInstanceScript())
            {
                if (instance->GetData(DATA_CAVERN_ACTIVE))
                    return true;

                instance->SetData(DATA_CAVERN_ACTIVE, 1);

                if (Creature* tyrannus = ObjectAccessor::GetCreature(*player, instance->GetGuidData(DATA_TYRANNUS_EVENT)))
                    tyrannus->AI()->Talk(SAY_TYRANNUS_CAVERN_ENTRANCE);
            }
            return true;
        }
};

class at_pit_cavern_end : public AreaTriggerScript
{
public:
    at_pit_cavern_end() : AreaTriggerScript("at_pit_cavern_end") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*areaTrigger*/) override
    {
        // The instance gives the credit of achievement 4525 as soon as the guards are dead as well
        if (InstanceScript* instance = player->GetInstanceScript())
            instance->SetData(DATA_CAVERN_END_REACHED, 1);

        return true;
    }
};
}

void AddSC_pit_of_saron()
{
    using namespace PitOfSaron;
    new npc_ymirjar_flamebearer();
    RegisterCreatureAIWithFactory(npc_ymirjar_deathbringer, GetPitOfSaronAI);
    new npc_iceborn_protodrake();
    new npc_geist_ambusher();
    new npc_pit_of_saron_icicle();
    new spell_trash_npc_glacial_strike();
    new spell_pos_ice_shards();
    new at_pit_cavern_entrance();
    new at_pit_cavern_end();
    RegisterCreatureAIWithFactory(npc_pos_opening_leader, GetPitOfSaronAI);
    RegisterCreatureAIWithFactory(npc_pos_outro_leader, GetPitOfSaronAI);
    RegisterSpellScript(spell_pos_frost_bomb);
    RegisterSpellScript(spell_pos_call_of_the_leader);
    new at_pos_opening();
    new at_pos_ambush("at_pos_ambush_1", false);
    new at_pos_ambush("at_pos_ambush_2", true);
    new at_pos_rescued_slave();
}
