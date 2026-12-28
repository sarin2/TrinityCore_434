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
#include "InstanceScript.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "ulduar.h"

namespace Ulduar::Auriaya
{
enum AuriayaSpells
{
    // Auriaya
    SPELL_SENTINEL_BLAST                         = 64389,
    SPELL_SONIC_SCREECH                          = 64422,
    SPELL_TERRIFYING_SCREECH                     = 64386,
    SPELL_SUMMON_SWARMING_GUARDIAN               = 64396,
    SPELL_ACTIVATE_DEFENDER                      = 64449,
    SPELL_DEFENDER_TRIGGER                       = 64448,
    SPELL_SUMMON_DEFENDER                        = 64447,
    SPELL_BERSERK                                = 47008,

    // Feral Defender
    SPELL_FERAL_RUSH                             = 64496,
    SPELL_FERAL_POUNCE                           = 64478,
    SPELL_SEEPING_ESSENCE                        = 64458,
    SPELL_SUMMON_ESSENCE                         = 64457,
    SPELL_FERAL_ESSENCE                          = 64455,

    // Sanctum Sentry
    SPELL_SAVAGE_POUNCE                          = 64666,
    SPELL_RIP_FLESH                              = 64375,
    SPELL_STRENGHT_PACK                          = 64369,

    // Storm Tempered Keeper
    SPELL_FORKED_LIGHTNING                       = 63541,
    SPELL_SUMMON_CHARGED_SPHERE                  = 63527,
    SPELL_SEPARATION_ANXIETY                     = 63539,
    SPELL_VENGEFUL_SURGE                         = 63630,

    // Charged Sphere
    SPELL_CHARGED_SPHERE                         = 63537,
    SPELL_SUPERCHARGED                           = 63528,
};

enum AuriayaNPCs
{
    NPC_SANCTUM_SENTRY                           = 34014,
    NPC_FERAL_DEFENDER                           = 34035,
    NPC_FERAL_DEFENDER_TRIGGER                   = 34096,
    NPC_SEEPING_TRIGGER                          = 34098,
    NPC_STORM_TEMPERED_KEEPER_1                  = 33722,
    NPC_STORM_TEMPERED_KEEPER_2                  = 33699,
};

enum AuriayaEvents
{
    // Auriaya
    EVENT_SCREECH                                = 1,
    EVENT_BLAST                                  = 2,
    EVENT_TERRIFYING                             = 3,
    EVENT_SUMMON                                 = 4,
    EVENT_DEFENDER                               = 5,
    EVENT_ACTIVATE_DEFENDER                      = 6,
    EVENT_RESPAWN_DEFENDER                       = 7,
    EVENT_BERSERK                                = 8,

    // Sanctum Sentry
    EVENT_RIP                                    = 9,
    EVENT_POUNCE                                 = 10,

    // Feral Defender
    EVENT_FERAL_POUNCE                           = 11,
    EVENT_RUSH                                   = 12,

    // Storm Tempered Keeper
    EVENT_FORKED_LIGHTNING                       = 13,
    EVENT_CHARGED_SPHERE                         = 14,
    EVENT_CHECK_COMPANION                        = 15,

    // Charged Sphere
    EVENT_FLOAT                                  = 16,
    EVENT_CHECK_ARRIVAL                          = 17,
};

enum AuriayaYells
{
    SAY_AGGRO                                    = 0,
    SAY_SLAY                                     = 1,
    SAY_DEATH                                    = 2,
    SAY_BERSERK                                  = 3,
    EMOTE_FEAR                                   = 4,
    EMOTE_DEFENDER                               = 5,

    // Storm Tempered Keeper
    EMOTE_VENGEFUL_SURGE                         = 0
};

enum AuriayaActions
{
    ACTION_CRAZY_CAT_LADY                        = 0,
    ACTION_RESPAWN_DEFENDER,
    ACTION_COMPANION_DIED
};

#define SENTRY_NUMBER                            RAID_MODE<uint8>(2, 4)

ObjectGuid::LowType const SanctumSentrySpawnIds[] = { 137490, 137491, 411603, 411604 }; // the last two only with 25 players

enum Mis
{
    DATA_NINE_LIVES                             = 30763077,
    DATA_CRAZY_CAT_LADY                         = 30063007
};

class boss_auriaya : public CreatureScript
{
    public:
        boss_auriaya() : CreatureScript("boss_auriaya") { }

        struct boss_auriayaAI : public BossAI
        {
            boss_auriayaAI(Creature* creature) : BossAI(creature, DATA_AURIAYA)
            {
                Initialize();
            }

            void Initialize()
            {
                DefenderGUID.Clear();
                defenderLives = 9; // the first life and eight stacks of Feral Essence
                crazyCatLady = true;
                nineLives = false;
            }

            void Reset() override
            {
                _Reset();
                Initialize();

                // Her sentries come back with her, they must not be missing in the next attempt
                for (ObjectGuid::LowType spawnId : SanctumSentrySpawnIds)
                    instance->instance->Respawn(SPAWN_TYPE_CREATURE, spawnId);
            }

            void JustEngagedWith(Unit* who) override
            {
                BossAI::JustEngagedWith(who);
                Talk(SAY_AGGRO);

                events.ScheduleEvent(EVENT_SCREECH, 60000);
                events.ScheduleEvent(EVENT_TERRIFYING, 40000);
                events.ScheduleEvent(EVENT_DEFENDER, 60000);
                events.ScheduleEvent(EVENT_SUMMON, 57000);
                events.ScheduleEvent(EVENT_BERSERK, 600000);
            }

            void KilledUnit(Unit* who) override
            {
                if (who->GetTypeId() == TYPEID_PLAYER)
                    Talk(SAY_SLAY);
            }

            void JustSummoned(Creature* summoned) override
            {
                summons.Summon(summoned);

                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                {
                    summoned->AI()->AttackStart(target);
                    AddThreat(target, 250.0f, summoned);
                    DoZoneInCombat(summoned);
                }

                if (summoned->GetEntry() == NPC_FERAL_DEFENDER)
                {
                    if (!summoned->IsInCombat() && me->GetVictim())
                        summoned->AI()->AttackStart(me->GetVictim());
                    summoned->SetAuraStack(SPELL_FERAL_ESSENCE, summoned, defenderLives - 1); // one essence is used up by each return
                    DefenderGUID = summoned->GetGUID();
                    DoZoneInCombat(summoned);
                }
            }

            void DoAction(int32 action) override
            {
                switch (action)
                {
                    case ACTION_CRAZY_CAT_LADY:
                        SetData(DATA_CRAZY_CAT_LADY, 0);
                        break;
                    case ACTION_RESPAWN_DEFENDER:
                        --defenderLives;
                        if (!defenderLives)
                        {
                            SetData(DATA_NINE_LIVES, 1);
                            if (Creature* defender = ObjectAccessor::GetCreature(*me, DefenderGUID))
                                defender->DespawnOrUnsummon(30s); // it used up all lives and must not respawn by itself
                            break;
                        }
                        events.ScheduleEvent(EVENT_RESPAWN_DEFENDER, 35000);
                        break;
                    default:
                        break;
                }
            }

            uint32 GetData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_NINE_LIVES:
                        return nineLives ? 1 : 0;
                    case DATA_CRAZY_CAT_LADY:
                        return crazyCatLady ? 1 : 0;
                }

                return 0;
            }

            void SetData(uint32 id, uint32 data) override
            {
               switch (id)
               {
                   case DATA_NINE_LIVES:
                        nineLives = data ? true : false;
                        break;
                    case DATA_CRAZY_CAT_LADY:
                        crazyCatLady = data ? true : false;
                        break;
               }
            }

            void JustDied(Unit* /*killer*/) override
            {
                _JustDied();
                Talk(SAY_DEATH);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_SCREECH:
                            // Her spells share a category cooldown, a refused cast must not be lost
                            if (DoCast(SPELL_SONIC_SCREECH) == SPELL_FAILED_NOT_READY)
                            {
                                events.Repeat(500ms);
                                break;
                            }
                            events.ScheduleEvent(EVENT_SCREECH, urand(26000, 29000));
                            break;
                        case EVENT_TERRIFYING:
                            if (DoCast(SPELL_TERRIFYING_SCREECH) == SPELL_FAILED_NOT_READY)
                            {
                                events.Repeat(500ms);
                                break;
                            }
                            Talk(EMOTE_FEAR);
                            events.ScheduleEvent(EVENT_BLAST, urand(3000, 5000)); // while the raid is still running in fear
                            events.ScheduleEvent(EVENT_TERRIFYING, urand(36000, 41000));
                            break;
                        case EVENT_BLAST:
                            if (DoCastAOE(SPELL_SENTINEL_BLAST) == SPELL_FAILED_NOT_READY)
                                events.Repeat(500ms);
                            break;
                        case EVENT_DEFENDER:
                            Talk(EMOTE_DEFENDER);
                            DoCast(SPELL_DEFENDER_TRIGGER);
                            if (Creature* trigger = me->FindNearestCreature(NPC_FERAL_DEFENDER_TRIGGER, 15.0f, true))
                                DoCast(trigger, SPELL_ACTIVATE_DEFENDER, true);
                            break;
                        case EVENT_RESPAWN_DEFENDER:
                            if (Creature* Defender = ObjectAccessor::GetCreature(*me, DefenderGUID))
                            {
                                Defender->Respawn();
                                if (defenderLives > 1)
                                    Defender->SetAuraStack(SPELL_FERAL_ESSENCE, Defender, defenderLives - 1);
                                DoZoneInCombat(Defender);
                                if (!Defender->IsInCombat())
                                    Defender->AI()->AttackStart(me->GetVictim());
                                events.CancelEvent(EVENT_RESPAWN_DEFENDER);
                            }
                            break;
                        case EVENT_SUMMON:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                            {
                                if (DoCast(target, SPELL_SUMMON_SWARMING_GUARDIAN) == SPELL_FAILED_NOT_READY)
                                {
                                    events.Repeat(500ms);
                                    break;
                                }
                            }
                            events.ScheduleEvent(EVENT_SUMMON, urand(30000, 45000));
                            break;
                        case EVENT_BERSERK:
                            DoCast(me, SPELL_BERSERK, true);
                            Talk(SAY_BERSERK);
                            events.CancelEvent(EVENT_BERSERK);
                            break;
                    }

                    if (me->HasUnitState(UNIT_STATE_CASTING))
                        return;
                }

                DoMeleeAttackIfReady();
            }

        private:
            ObjectGuid DefenderGUID;
            uint8 defenderLives;
            bool crazyCatLady;
            bool nineLives;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetUlduarAI<boss_auriayaAI>(creature);
        }
};

class npc_auriaya_seeping_trigger : public CreatureScript
{
    public:
        npc_auriaya_seeping_trigger() : CreatureScript("npc_auriaya_seeping_trigger") { }

        struct npc_auriaya_seeping_triggerAI : public ScriptedAI
        {
            npc_auriaya_seeping_triggerAI(Creature* creature) : ScriptedAI(creature)
            {
                instance = me->GetInstanceScript();
            }

            void Reset() override
            {
                me->DespawnOrUnsummon(600000);
                DoCast(me, SPELL_SEEPING_ESSENCE);
            }

            void UpdateAI(uint32 /*diff*/) override
            {
                if (instance->GetBossState(DATA_AURIAYA) != IN_PROGRESS)
                    me->DespawnOrUnsummon();
            }

        private:
            InstanceScript* instance;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetUlduarAI<npc_auriaya_seeping_triggerAI>(creature);
        }
};

// Players between the minimum and the maximum range of a pounce
struct PounceTargetSelector
{
    PounceTargetSelector(Unit* caster, uint32 spellId) : _inRange(caster, spellId) { }

    bool operator()(Unit const* target) const
    {
        return target && target->GetTypeId() == TYPEID_PLAYER && _inRange(target);
    }

private:
    SpellTargetSelector _inRange;
};

class npc_sanctum_sentry : public CreatureScript
{
    public:
        npc_sanctum_sentry() : CreatureScript("npc_sanctum_sentry") { }

        struct npc_sanctum_sentryAI : public ScriptedAI
        {
            npc_sanctum_sentryAI(Creature* creature) : ScriptedAI(creature)
            {
                instance = me->GetInstanceScript();
            }

            void Reset() override
            {
                events.ScheduleEvent(EVENT_RIP, urand(4000, 8000));
                events.ScheduleEvent(EVENT_POUNCE, urand(12000, 15000));
            }

            void JustEngagedWith(Unit* /*who*/) override
            {
                DoCast(me, SPELL_STRENGHT_PACK, true);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_RIP:
                            DoCastVictim(SPELL_RIP_FLESH);
                            events.ScheduleEvent(EVENT_RIP, urand(12000, 15000));
                            break;
                        case EVENT_POUNCE:
                            // cannot be used on targets in melee range
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, PounceTargetSelector(me, SPELL_SAVAGE_POUNCE)))
                            {
                                AddThreat(target, 100.0f);
                                AttackStart(target);
                                DoCast(target, SPELL_SAVAGE_POUNCE);
                            }
                            events.ScheduleEvent(EVENT_POUNCE, urand(12000, 17000));
                            break;
                        default:
                            break;
                    }

                    if (me->HasUnitState(UNIT_STATE_CASTING))
                        return;
                }

                DoMeleeAttackIfReady();
            }

            void JustDied(Unit* /*killer*/) override
            {
                if (Creature* auriaya = instance->GetCreature(DATA_AURIAYA))
                    auriaya->AI()->DoAction(ACTION_CRAZY_CAT_LADY);
            }

        private:
            InstanceScript* instance;
            EventMap events;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetUlduarAI<npc_sanctum_sentryAI>(creature);
        }
};

class npc_feral_defender : public CreatureScript
{
    public:
        npc_feral_defender() : CreatureScript("npc_feral_defender") { }

        struct npc_feral_defenderAI : public ScriptedAI
        {
            npc_feral_defenderAI(Creature* creature) : ScriptedAI(creature)
            {
                instance = me->GetInstanceScript();
            }

            void IsSummonedBy(Unit* summoner) override
            {
                // The summon spell is cast by the stalker next to Auriaya, but the defender belongs to her
                if (Creature* auriaya = instance->GetCreature(DATA_AURIAYA))
                    if (auriaya != summoner && auriaya->IsAIEnabled())
                        auriaya->AI()->JustSummoned(me);
            }

            void Reset() override
            {
                events.ScheduleEvent(EVENT_FERAL_POUNCE, 5000);
                events.ScheduleEvent(EVENT_RUSH, 10000);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_FERAL_POUNCE:
                            // cannot be used on targets in melee range
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, PounceTargetSelector(me, SPELL_FERAL_POUNCE)))
                            {
                                AddThreat(target, 100.0f);
                                AttackStart(target);
                                DoCast(target, SPELL_FERAL_POUNCE);
                            }
                            events.ScheduleEvent(EVENT_FERAL_POUNCE, urand(10000, 12000));
                            break;
                        case EVENT_RUSH:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                            {
                                AddThreat(target, 100.0f);
                                AttackStart(target);
                                DoCast(target, SPELL_FERAL_RUSH);
                            }
                            events.ScheduleEvent(EVENT_RUSH, urand(10000, 12000));
                            break;
                    default:
                        break;
                    }

                    if (me->HasUnitState(UNIT_STATE_CASTING))
                        return;
                }

                DoMeleeAttackIfReady();
            }

            void JustDied(Unit* /*killer*/) override
            {
                DoCast(me, SPELL_SUMMON_ESSENCE);
                if (Creature* auriaya = instance->GetCreature(DATA_AURIAYA))
                    auriaya->AI()->DoAction(ACTION_RESPAWN_DEFENDER);
            }

        private:
            InstanceScript* instance;
            EventMap events;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetUlduarAI<npc_feral_defenderAI>(creature);
        }
};

// 33722, 33699 - Storm Tempered Keeper
struct npc_storm_tempered_keeper : public ScriptedAI
{
    npc_storm_tempered_keeper(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void Reset() override
    {
        _events.Reset();
        _summons.DespawnAll();
    }

    void JustEngagedWith(Unit* who) override
    {
        // The keepers stand and fight in pairs
        if (Creature* companion = me->FindNearestCreature(me->GetEntry() == NPC_STORM_TEMPERED_KEEPER_1 ? NPC_STORM_TEMPERED_KEEPER_2 : NPC_STORM_TEMPERED_KEEPER_1, 40.0f))
        {
            _companionGUID = companion->GetGUID();
            if (!companion->IsEngaged())
            {
                companion->AI()->AttackStart(who);
                _events.ScheduleEvent(EVENT_CHARGED_SPHERE, 10s, 12s);
            }
            else
                _events.ScheduleEvent(EVENT_CHARGED_SPHERE, 23s, 25s); // they summon their spheres in turns

            _events.ScheduleEvent(EVENT_CHECK_COMPANION, 5s);
        }

        _events.ScheduleEvent(EVENT_FORKED_LIGHTNING, 5s, 8s);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        summon->AI()->SetGUID(_companionGUID);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _summons.DespawnAll();

        if (Creature* companion = ObjectAccessor::GetCreature(*me, _companionGUID))
            if (companion->IsAlive() && companion->IsEngaged())
                companion->AI()->DoAction(ACTION_COMPANION_DIED);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_COMPANION_DIED)
            return;

        _events.CancelEvent(EVENT_CHARGED_SPHERE);
        _events.CancelEvent(EVENT_CHECK_COMPANION);
        _summons.DespawnAll();
        Talk(EMOTE_VENGEFUL_SURGE);
        DoCastSelf(SPELL_VENGEFUL_SURGE, true);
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
                case EVENT_FORKED_LIGHTNING:
                    DoCastVictim(SPELL_FORKED_LIGHTNING);
                    _events.Repeat(10s, 14s);
                    break;
                case EVENT_CHARGED_SPHERE:
                    if (_summons.empty())
                        DoCastSelf(SPELL_SUMMON_CHARGED_SPHERE);
                    _events.Repeat(32s, 35s);
                    break;
                case EVENT_CHECK_COMPANION:
                    if (Creature* companion = ObjectAccessor::GetCreature(*me, _companionGUID))
                        if (!me->IsWithinDistInMap(companion, 40.0f) && !me->HasAura(SPELL_SEPARATION_ANXIETY))
                            DoCastSelf(SPELL_SEPARATION_ANXIETY);
                    _events.Repeat(1s);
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
    SummonList _summons;
    ObjectGuid _companionGUID;
};

// 33715 - Charged Sphere
struct npc_charged_sphere : public ScriptedAI
{
    npc_charged_sphere(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    // The sphere floats to the companion of its keeper and is used up there
    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _targetGUID = guid;
        DoCastSelf(SPELL_CHARGED_SPHERE, true);
        _events.ScheduleEvent(EVENT_FLOAT, 3s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset(); // The AI of a corpse is still updated while the creature is engaged
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Creature* target = ObjectAccessor::GetCreature(*me, _targetGUID);
            if (!target)
                return;

            switch (eventId)
            {
                case EVENT_FLOAT:
                    me->SetWalk(true);
                    me->GetMotionMaster()->MoveFollow(target, 0.0f, 0.0f);
                    _events.ScheduleEvent(EVENT_CHECK_ARRIVAL, 500ms);
                    break;
                case EVENT_CHECK_ARRIVAL:
                    if (me->IsWithinDistInMap(target, 3.0f))
                    {
                        DoCast(target, SPELL_SUPERCHARGED, true);
                        me->DespawnOrUnsummon(500ms);
                    }
                    else
                        _events.Repeat(500ms);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _targetGUID;
};

class SanctumSentryCheck
{
    public:
        bool operator()(WorldObject* object) const
        {
            if (object->GetEntry() == NPC_SANCTUM_SENTRY)
                return false;

            return true;
        }
};

class spell_auriaya_strenght_of_the_pack : public SpellScriptLoader
{
    public:
        spell_auriaya_strenght_of_the_pack() : SpellScriptLoader("spell_auriaya_strenght_of_the_pack") { }

        class spell_auriaya_strenght_of_the_pack_SpellScript : public SpellScript
        {
            void FilterTargets(std::list<WorldObject*>& unitList)
            {
                unitList.remove_if(SanctumSentryCheck());
            }

            void Register() override
            {
                OnObjectAreaTargetSelect.Register(&spell_auriaya_strenght_of_the_pack_SpellScript::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ALLY);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_auriaya_strenght_of_the_pack_SpellScript();
        }
};

class spell_auriaya_sentinel_blast : public SpellScriptLoader
{
    public:
        spell_auriaya_sentinel_blast() : SpellScriptLoader("spell_auriaya_sentinel_blast") { }

        class spell_auriaya_sentinel_blast_SpellScript : public SpellScript
        {
            void FilterTargets(std::list<WorldObject*>& unitList)
            {
                unitList.remove_if(PlayerOrPetCheck());
            }

            void Register() override
            {
                OnObjectAreaTargetSelect.Register(&spell_auriaya_sentinel_blast_SpellScript::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
                OnObjectAreaTargetSelect.Register(&spell_auriaya_sentinel_blast_SpellScript::FilterTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_auriaya_sentinel_blast_SpellScript();
        }
};

class achievement_nine_lives : public AchievementCriteriaScript
{
    public:
        achievement_nine_lives() : AchievementCriteriaScript("achievement_nine_lives")
        {
        }

        bool OnCheck(Player* /*player*/, Unit* target) override
        {
            if (!target)
                return false;

            if (Creature* Auriaya = target->ToCreature())
                if (Auriaya->AI()->GetData(DATA_NINE_LIVES))
                    return true;

            return false;
        }
};

class achievement_crazy_cat_lady : public AchievementCriteriaScript
{
    public:
        achievement_crazy_cat_lady() : AchievementCriteriaScript("achievement_crazy_cat_lady")
        {
        }

        bool OnCheck(Player* /*player*/, Unit* target) override
        {
            if (!target)
                return false;

            if (Creature* Auriaya = target->ToCreature())
                if (Auriaya->AI()->GetData(DATA_CRAZY_CAT_LADY))
                    return true;

            return false;
        }
};
}

void AddSC_boss_auriaya()
{
    using namespace Ulduar;
    using namespace Ulduar::Auriaya;
    new boss_auriaya();
    new npc_auriaya_seeping_trigger();
    new npc_feral_defender();
    new npc_sanctum_sentry();
    RegisterUlduarCreatureAI(npc_storm_tempered_keeper);
    RegisterUlduarCreatureAI(npc_charged_sphere);
    new spell_auriaya_strenght_of_the_pack();
    new spell_auriaya_sentinel_blast();
    new achievement_nine_lives();
    new achievement_crazy_cat_lady();
}
