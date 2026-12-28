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
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace BlackwingLair::Nefarian
{
enum Events
{
    // Victor Nefarius
    EVENT_SPAWN_ADD            = 1,
    EVENT_SHADOW_BOLT          = 2,
    EVENT_FEAR                 = 3,
    EVENT_MIND_CONTROL         = 4,
    EVENT_NEFARIAN             = 17,
    // Nefarian
    EVENT_SHADOWFLAME          = 5,
    EVENT_VEILOFSHADOW         = 6,
    EVENT_CLEAVE               = 7,
    EVENT_TAILLASH             = 8,
    EVENT_CLASSCALL            = 9,
    // UBRS
    EVENT_CHAOS_1              = 10,
    EVENT_CHAOS_2              = 11,
    EVENT_PATH_2               = 12,
    EVENT_PATH_3               = 13,
    EVENT_SUCCESS_1            = 14,
    EVENT_SUCCESS_2            = 15,
    EVENT_SUCCESS_3            = 16,
};

enum Says
{
    // Nefarius
    // UBRS
    SAY_CHAOS_SPELL            = 9,
    SAY_SUCCESS                = 10,
    SAY_FAILURE                = 11,
    // BWL
    SAY_GAMESBEGIN_1           = 12,
    SAY_GAMESBEGIN_2           = 13,
 // 14 and 15 are said beside Vaelastrasz

    // Nefarian
    SAY_LANDING                = 0,
    SAY_RAISE_SKELETONS        = 1,
    SAY_SLAY                   = 2,
    SAY_DEATH                  = 3,

    SAY_MAGE                   = 4,
    SAY_WARRIOR                = 5,
    SAY_DRUID                  = 6,
    SAY_PRIEST                 = 7,
    SAY_PALADIN                = 8,
    SAY_SHAMAN                 = 9,
    SAY_WARLOCK                = 10,
    SAY_HUNTER                 = 11,
    SAY_ROGUE                  = 12,
    SAY_DEATH_KNIGHT           = 13,
    SAY_SHADOWFLAME            = 14,
    SAY_5_PERCENT              = 15
};

enum Gossip
{
   GOSSIP_ID                   = 21332,
   GOSSIP_OPTION_ID            = 0
};

enum Paths
{
    NEFARIUS_PATH_2            = 1379671,
    NEFARIUS_PATH_3            = 1379672
};

enum GameObjects
{
    GO_PORTCULLIS_ACTIVE       = 164726,
    GO_PORTCULLIS_TOBOSSROOMS  = 175186
};

enum Creatures
{
    NPC_CHROMATIC_DRAKANOID    = 14302,
    NPC_BONE_CONSTRUCT         = 14605,
    // UBRS
    NPC_GYTH                   = 10339
};

enum Spells
{
    // Victor Nefarius
    // UBRS Spells
    SPELL_CHROMATIC_CHAOS       = 16337, // Self Cast hits 10339
    SPELL_VAELASTRASZZ_SPAWN    = 16354, // Self Cast Depawn one sec after
    // BWL Spells
    SPELL_SHADOWBOLT            = 22677,
    SPELL_SHADOWBOLT_VOLLEY     = 22665,
    SPELL_SHADOW_COMMAND        = 22667,
    SPELL_FEAR                  = 22678,

    SPELL_NEFARIANS_BARRIER     = 22663,

    // Nefarian
    SPELL_SHADOWFLAME_INITIAL   = 22992,
    SPELL_SHADOWFLAME           = 22539,
    SPELL_BELLOWINGROAR         = 22686,
    SPELL_VEILOFSHADOW          = 22687,
    SPELL_CLEAVE                = 20691,
    SPELL_TAILLASH              = 23364,

    SPELL_MAGE                  = 23410,     // wild magic
    SPELL_WARRIOR               = 23397,     // beserk
    SPELL_DRUID                 = 23398,     // cat form
    SPELL_PRIEST                = 23401,     // corrupted healing
    SPELL_PALADIN               = 23418,     // syphon blessing
    SPELL_SHAMAN                = 23425,     // totems
    SPELL_WARLOCK               = 23427,     // infernals
    SPELL_HUNTER                = 23436,     // bow broke
    SPELL_ROGUE                 = 23414,     // Paralise
    SPELL_DEATH_KNIGHT          = 49560,     // Death Grip

    SPELL_CORRUPTED_HEALING_DOT = 23402,
    SPELL_WILD_POLYMORPH        = 23603,
    SPELL_SUMMON_INFERNALS      = 23426,
    SPELL_TOTEM_FIRE_NOVA       = 23419,
    SPELL_TOTEM_STONESKIN       = 23420,
    SPELL_TOTEM_HEALING_STREAM  = 23422,
    SPELL_TOTEM_WINDFURY        = 23423

// 19484
// 22664
// 22674
// 22666
};

Position const DrakeSpawnLoc[2] = // drakonid
{
    {-7591.151855f, -1204.051880f, 476.800476f, 3.0f},
    {-7514.598633f, -1150.448853f, 476.796570f, 3.0f}
};

Position const NefarianLoc[2] =
{
    {-7449.763672f, -1387.816040f, 526.783691f, 3.0f}, // nefarian spawn
    {-7535.456543f, -1279.562500f, 476.798706f, 3.0f}  // nefarian move
};

enum Misc
{
    DRAKONIDS_TO_KILL           = 42,
    MAX_LIVING_DRAKONIDS        = 40
};

class boss_victor_nefarius : public CreatureScript
{
public:
    boss_victor_nefarius() : CreatureScript("boss_victor_nefarius") { }

    struct boss_victor_nefariusAI : public BossAI
    {
        boss_victor_nefariusAI(Creature* creature) : BossAI(creature, DATA_NEFARIAN)
        {
            Initialize();
        }

        void Initialize()
        {
            KilledAdds = 0;
            NefarianCame = false;
        }

        void Reset() override
        {
            Initialize();

            if (me->GetMapId() == 469)
            {
                if (!me->FindNearestCreature(NPC_NEFARIAN, 1000.0f, true))
                    _Reset();

                // after a wipe he stays away for a while
                bool const away = instance->GetData(DATA_NEFARIUS_AWAY) != 0;
                me->SetVisible(!away);
                me->SetUInt32Value(UNIT_NPC_FLAGS, away ? UNIT_NPC_FLAG_NONE : UNIT_NPC_FLAG_GOSSIP);
                me->SetReactState(REACT_AGGRESSIVE);
                me->SetFaction(FACTION_FRIENDLY);
                me->SetStandState(UNIT_STAND_STATE_SIT_HIGH_CHAIR);
                me->RemoveAura(SPELL_NEFARIANS_BARRIER);
            }
        }

        void JustReachedHome() override
        {
            _JustReachedHome();
            Reset();
        }

        void EnterEvadeMode(EvadeReason why) override
        {
            bool const failed = me->GetMapId() == 469 && instance->GetBossState(DATA_NEFARIAN) == IN_PROGRESS;
            BossAI::EnterEvadeMode(why);
            if (failed)
                instance->SetBossState(DATA_NEFARIAN, FAIL);
        }

        void DoAction(int32 action) override
        {
            if (action == ACTION_NEFARIAN_DEAD)
            {
                summons.DespawnAll();
                me->DespawnOrUnsummon();
            }
        }

        // Dragon form: the Victor himself hides until the fight is over
        void SummonNefarian()
        {
            NefarianCame = true;
            events.Reset();
            if (Creature* nefarian = me->SummonCreature(NPC_NEFARIAN, NefarianLoc[0]))
            {
                nefarian->setActive(true);
                nefarian->SetFarVisible(true);
                nefarian->SetCanFly(true);
                nefarian->SetDisableGravity(true);
                nefarian->SetReactState(REACT_PASSIVE);
                nefarian->CastSpell((Unit*)nullptr, SPELL_SHADOWFLAME_INITIAL);
                // he lands about 14 seconds after the last drakonid, after his flames
                nefarian->m_Events.AddEventAtOffset([nefarian] { nefarian->GetMotionMaster()->MovePoint(1, NefarianLoc[1]); }, 4500ms);
            }

            me->SetVisible(false);
            me->SetReactState(REACT_PASSIVE);
            me->CombatStop(true);
            if (IsEngaged())
                EngagementOver();
            me->NearTeleportTo(me->GetHomePosition());
        }

        uint32 GetLivingDrakonids() const
        {
            uint32 count = 0;
            for (ObjectGuid const& guid : summons)
                if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                    if (summon->IsAlive())
                        ++count;
            return count;
        }

        void BeginEvent(Player* target)
        {
            _JustEngagedWith(target);

            Talk(SAY_GAMESBEGIN_2);

            me->SetFaction(FACTION_DRAGONFLIGHT_BLACK);
            me->SetUInt32Value(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
            DoCast(me, SPELL_NEFARIANS_BARRIER);
            me->SetStandState(UNIT_STAND_STATE_STAND);
            me->SetImmuneToPC(false);
            AttackStart(target);
            events.ScheduleEvent(EVENT_SHADOW_BOLT, urand(3000, 10000));
            events.ScheduleEvent(EVENT_FEAR, urand(10000, 20000));
            events.ScheduleEvent(EVENT_MIND_CONTROL, urand(30000, 35000));
            events.ScheduleEvent(EVENT_SPAWN_ADD, 10000);
        }

        void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
        {
            if (summon->GetEntry() != NPC_NEFARIAN)
            {
                summon->UpdateEntry(NPC_BONE_CONSTRUCT);
                summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                summon->SetReactState(REACT_PASSIVE);
                summon->SetStandState(UNIT_STAND_STATE_DEAD);

                if (++KilledAdds == DRAKONIDS_TO_KILL)
                {
                    events.Reset();
                    events.ScheduleEvent(EVENT_NEFARIAN, 1);
                }
            }
        }

        void JustSummoned(Creature* summon) override
        {
            // Nefarian and his corpse must survive the reset of the Victor
            if (summon->GetEntry() != NPC_NEFARIAN)
                summons.Summon(summon);
        }

        void SetData(uint32 type, uint32 data) override
        {
            if ( type == 1 && data == 1)
            {
                me->StopMoving();
                events.ScheduleEvent(EVENT_PATH_2, 9000);
            }

            if (type == 1 && data == 2)
                events.ScheduleEvent(EVENT_SUCCESS_1, 5000);
        }

        void UpdateAI(uint32 diff) override
        {
            if (NefarianCame)
                return;

            if (!UpdateVictim())
            {
                events.Update(diff);

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_PATH_2:
                            me->GetMotionMaster()->MovePath(NEFARIUS_PATH_2, false);
                            events.ScheduleEvent(EVENT_CHAOS_1, 7000);
                            break;
                        case EVENT_CHAOS_1:
                            if (Creature* gyth = me->FindNearestCreature(NPC_GYTH, 75.0f, true))
                            {
                                me->SetFacingToObject(gyth);
                                Talk(SAY_CHAOS_SPELL);
                            }
                            events.ScheduleEvent(EVENT_CHAOS_2, 2000);
                            break;
                        case EVENT_CHAOS_2:
                            DoCast(SPELL_CHROMATIC_CHAOS);
                            me->SetFacingTo(1.570796f);
                            break;
                        case EVENT_SUCCESS_1:
                            if (Unit* player = me->SelectNearestPlayer(60.0f))
                            {
                                me->SetFacingToObject(player);
                                Talk(SAY_SUCCESS);
                                if (GameObject* portcullis1 = me->FindNearestGameObject(GO_PORTCULLIS_ACTIVE, 65.0f))
                                    portcullis1->SetGoState(GO_STATE_ACTIVE);
                                if (GameObject* portcullis2 = me->FindNearestGameObject(GO_PORTCULLIS_TOBOSSROOMS, 80.0f))
                                    portcullis2->SetGoState(GO_STATE_ACTIVE);
                            }
                            events.ScheduleEvent(EVENT_SUCCESS_2, 4000);
                            break;
                        case EVENT_SUCCESS_2:
                            DoCast(me, SPELL_VAELASTRASZZ_SPAWN);
                            me->DespawnOrUnsummon(1000);
                            break;
                        case EVENT_PATH_3:
                            me->GetMotionMaster()->MovePath(NEFARIUS_PATH_3, false);
                            break;
                        default:
                            break;
                    }
                }
                return;
            }

            events.Update(diff);

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_SHADOW_BOLT:
                        switch (urand(0, 1))
                        {
                            case 0:
                                DoCastVictim(SPELL_SHADOWBOLT_VOLLEY);
                                break;
                            case 1:
                                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40, true))
                                    DoCast(target, SPELL_SHADOWBOLT);
                                break;
                        }
                        ResetThreatList();
                        events.ScheduleEvent(EVENT_SHADOW_BOLT, urand(3000, 10000));
                        break;
                    case EVENT_FEAR:
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40, true))
                            DoCast(target, SPELL_FEAR);
                        events.ScheduleEvent(EVENT_FEAR, urand(10000, 20000));
                        break;
                    case EVENT_MIND_CONTROL:
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40, true))
                            DoCast(target, SPELL_SHADOW_COMMAND);
                        events.ScheduleEvent(EVENT_MIND_CONTROL, urand(30000, 35000));
                        break;
                    case EVENT_SPAWN_ADD:
                        // one color from each door, now and then a chromatic one
                        for (uint8 i = 0; i < 2; ++i)
                        {
                            if (GetLivingDrakonids() >= MAX_LIVING_DRAKONIDS)
                                break;

                            uint32 const entry = roll_chance_i(17) ? uint32(NPC_CHROMATIC_DRAKANOID) : instance->GetData(DATA_NEFARIAN_COLOR_1 + i);
                            if (Creature* dragon = me->SummonCreature(entry, DrakeSpawnLoc[i]))
                            {
                                dragon->SetFaction(FACTION_DRAGONFLIGHT_BLACK);
                                dragon->SetCorpseDelay(HOUR); // the bones are raised again in the last phase
                                dragon->AI()->AttackStart(me->GetVictim());
                            }
                        }
                        events.ScheduleEvent(EVENT_SPAWN_ADD, 4000);
                        break;
                    case EVENT_NEFARIAN:
                        SummonNefarian();
                        return;
                }

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;
            }
        }

        bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
        {
            if (menuId == GOSSIP_ID && gossipListId == GOSSIP_OPTION_ID && instance->GetBossState(DATA_NEFARIAN) == NOT_STARTED)
            {
                CloseGossipMenuFor(player);
                Talk(SAY_GAMESBEGIN_1);
                BeginEvent(player);
            }
            return false;
        }

        private:
            uint32 KilledAdds;
            bool NefarianCame;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        // the one at Vaelastrasz only talks
        if (creature->GetMapId() == 469 && creature->IsSummon())
            return new NullCreatureAI(creature);
        return GetBlackwingLairAI<boss_victor_nefariusAI>(creature);
    }
};

class boss_nefarian : public CreatureScript
{
public:
    boss_nefarian() : CreatureScript("boss_nefarian") { }

    struct boss_nefarianAI : public BossAI
    {
        boss_nefarianAI(Creature* creature) : BossAI(creature, DATA_NEFARIAN)
        {
            Initialize();
        }

        void Initialize()
        {
            Phase3 = false;
            Said5Percent = false;
            canDespawn = false;
            DespawnTimer = 30000;
        }

        void Reset() override
        {
            Initialize();
        }

        void IsSummonedBy(Unit* /*summoner*/) override
        {
            Talk(SAY_LANDING);

            // the flames reach the raid while he still flies
            scheduler.Schedule(Seconds(10), [this](TaskContext /*task*/)
            {
                Talk(SAY_SHADOWFLAME);
            });
        }

        void JustReachedHome() override
        {
            canDespawn = true;
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            events.ScheduleEvent(EVENT_SHADOWFLAME, 12000);
            events.ScheduleEvent(EVENT_FEAR, urand(25000, 35000));
            events.ScheduleEvent(EVENT_VEILOFSHADOW, urand(25000, 35000));
            events.ScheduleEvent(EVENT_CLEAVE, 7000);
            events.ScheduleEvent(EVENT_TAILLASH, 10000);
            events.ScheduleEvent(EVENT_CLASSCALL, urand(30000, 35000));
        }

        void JustDied(Unit* /*killer*/) override
        {
            _JustDied();
            scheduler.CancelAll();
            Talk(SAY_DEATH);
        }

        void KilledUnit(Unit* victim) override
        {
            if (rand32() % 5)
                return;

            Talk(SAY_SLAY, victim);
        }

        void MovementInform(uint32 type, uint32 id) override
        {
            if (type != POINT_MOTION_TYPE)
                return;

            if (id == 1)
            {
                me->SetCanFly(false);
                me->SetDisableGravity(false);
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                me->SetReactState(REACT_AGGRESSIVE);
                DoZoneInCombat();
                if (me->GetVictim())
                    AttackStart(me->GetVictim());

                // the raid died or left while he was still in the air
                if (!me->IsEngaged())
                {
                    canDespawn = true;
                    DespawnTimer = 30000;
                }
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (canDespawn && DespawnTimer <= diff)
            {
                instance->SetBossState(DATA_NEFARIAN, FAIL);

                std::list<Creature*> constructList;
                me->GetCreatureListWithEntryInGrid(constructList, NPC_BONE_CONSTRUCT, 500.0f);
                for (std::list<Creature*>::const_iterator itr = constructList.begin(); itr != constructList.end(); ++itr)
                    (*itr)->DespawnOrUnsummon();

            } else DespawnTimer -= diff;

            scheduler.Update(diff);

            if (!UpdateVictim())
                return;

            if (canDespawn)
                canDespawn = false;

            events.Update(diff);

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_SHADOWFLAME:
                        DoCastVictim(SPELL_SHADOWFLAME);
                        events.ScheduleEvent(EVENT_SHADOWFLAME, 12000);
                        break;
                    case EVENT_FEAR:
                        DoCastVictim(SPELL_BELLOWINGROAR);
                        events.ScheduleEvent(EVENT_FEAR, urand(25000, 35000));
                        break;
                    case EVENT_VEILOFSHADOW:
                        DoCastVictim(SPELL_VEILOFSHADOW);
                        events.ScheduleEvent(EVENT_VEILOFSHADOW, urand(25000, 35000));
                        break;
                    case EVENT_CLEAVE:
                        DoCastVictim(SPELL_CLEAVE);
                        events.ScheduleEvent(EVENT_CLEAVE, 7000);
                        break;
                    case EVENT_TAILLASH:
                        DoCastVictim(SPELL_TAILLASH); // the spell only hits enemies behind him
                        events.ScheduleEvent(EVENT_TAILLASH, 10000);
                        break;
                    case EVENT_CLASSCALL:
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                            switch (target->getClass())
                        {
                            case CLASS_MAGE:
                                Talk(SAY_MAGE);
                                DoCast(me, SPELL_MAGE);
                                break;
                            case CLASS_WARRIOR:
                                Talk(SAY_WARRIOR);
                                DoCast(me, SPELL_WARRIOR);
                                break;
                            case CLASS_DRUID:
                                Talk(SAY_DRUID);
                                DoCast(me, SPELL_DRUID);
                                break;
                            case CLASS_PRIEST:
                                Talk(SAY_PRIEST);
                                DoCast(me, SPELL_PRIEST);
                                break;
                            case CLASS_PALADIN:
                                Talk(SAY_PALADIN);
                                DoCast(me, SPELL_PALADIN);
                                break;
                            case CLASS_SHAMAN:
                                Talk(SAY_SHAMAN);
                                DoCast(me, SPELL_SHAMAN);
                                break;
                            case CLASS_WARLOCK:
                                Talk(SAY_WARLOCK);
                                DoCast(me, SPELL_WARLOCK);
                                break;
                            case CLASS_HUNTER:
                                Talk(SAY_HUNTER);
                                DoCast(me, SPELL_HUNTER);
                                break;
                            case CLASS_ROGUE:
                                Talk(SAY_ROGUE);
                                DoCast(me, SPELL_ROGUE);
                                break;
                            case CLASS_DEATH_KNIGHT:
                            {
                                Talk(SAY_DEATH_KNIGHT);
                                std::vector<Unit*> deathKnights;
                                for (auto const& ref : me->GetCombatManager().GetPvECombatRefs())
                                {
                                    Unit* player = ref.second->GetOther(me);
                                    if (player->IsPlayer() && player->IsAlive() && player->getClass() == CLASS_DEATH_KNIGHT)
                                        deathKnights.push_back(player);
                                }

                                for (Unit* player : deathKnights)
                                    DoCast(player, SPELL_DEATH_KNIGHT, true);
                                break;
                            }
                            default:
                                break;
                        }
                        events.ScheduleEvent(EVENT_CLASSCALL, urand(30000, 35000));
                        break;
                }

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;
            }

            // Phase3 begins when health below 20 pct
            if (!Phase3 && HealthBelowPct(20))
            {
                std::list<Creature*> constructList;
                me->GetCreatureListWithEntryInGrid(constructList, NPC_BONE_CONSTRUCT, 500.0f);
                for (std::list<Creature*>::const_iterator itr = constructList.begin(); itr != constructList.end(); ++itr)
                    if ((*itr) && !(*itr)->IsAlive())
                    {
                        // summoned creatures cannot be respawned
                        me->SummonCreature(NPC_BONE_CONSTRUCT, (*itr)->GetPosition(), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 60000);
                        (*itr)->DespawnOrUnsummon();
                    }

                Phase3 = true;
                Talk(SAY_RAISE_SKELETONS);
            }

            if (!Said5Percent && HealthBelowPct(5))
            {
                Said5Percent = true;
                Talk(SAY_5_PERCENT);
            }

            DoMeleeAttackIfReady();
        }

    private:
        bool canDespawn;
        uint32 DespawnTimer;
        bool Phase3;
        bool Said5Percent;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetBlackwingLairAI<boss_nefarianAI>(creature);
    }
};

// 23397, 23398, 23401, 23410, 23414, 23418, 23425, 23427, 23436 - class calls
class spell_nefarian_class_call : public SpellScript
{
    uint8 GetCalledClass() const
    {
        switch (GetSpellInfo()->Id)
        {
            case SPELL_MAGE:    return CLASS_MAGE;
            case SPELL_WARRIOR: return CLASS_WARRIOR;
            case SPELL_DRUID:   return CLASS_DRUID;
            case SPELL_PRIEST:  return CLASS_PRIEST;
            case SPELL_PALADIN: return CLASS_PALADIN;
            case SPELL_SHAMAN:  return CLASS_SHAMAN;
            case SPELL_WARLOCK: return CLASS_WARLOCK;
            case SPELL_HUNTER:  return CLASS_HUNTER;
            case SPELL_ROGUE:   return CLASS_ROGUE;
            default:            return CLASS_NONE;
        }
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        uint8 const calledClass = GetCalledClass();
        targets.remove_if([calledClass](WorldObject* object)
        {
            Player* player = object->ToPlayer();
            return !player || player->getClass() != calledClass;
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_nefarian_class_call::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 23401 - Corrupted Healing
class spell_nefarian_corrupted_healing : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_CORRUPTED_HEALING_DOT });
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        if (Unit* target = eventInfo.GetProcTarget())
            GetTarget()->CastSpell(target, SPELL_CORRUPTED_HEALING_DOT, aurEff);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_nefarian_corrupted_healing::HandleProc, EFFECT_0, SPELL_AURA_OVERRIDE_CLASS_SCRIPTS);
    }
};

// 23410 - Wild Magic
class spell_nefarian_wild_magic : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_WILD_POLYMORPH });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        // the spell data name no spell to trigger, the mage transforms a random ally
        PreventDefaultAction();
        GetTarget()->CastSpell(nullptr, SPELL_WILD_POLYMORPH, CastSpellExtraArgs(aurEff).AddSpellMod(SPELLVALUE_MAX_TARGETS, 1));
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_nefarian_wild_magic::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 23424 - Corrupted Totems
class spell_nefarian_corrupted_totems : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_TOTEM_FIRE_NOVA, SPELL_TOTEM_STONESKIN, SPELL_TOTEM_HEALING_STREAM, SPELL_TOTEM_WINDFURY });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        uint32 const spellId = RAND(SPELL_TOTEM_FIRE_NOVA, SPELL_TOTEM_STONESKIN, SPELL_TOTEM_HEALING_STREAM, SPELL_TOTEM_WINDFURY);
        GetCaster()->CastSpell(GetCaster(), spellId, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_nefarian_corrupted_totems::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 23427 - Summon Infernals
class spell_nefarian_summon_infernals : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_INFERNALS });
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->CastSpell(GetTarget(), SPELL_SUMMON_INFERNALS, true);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_nefarian_summon_infernals::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 23364 - Tail Lash
class spell_nefarian_tail_lash : public SpellScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ spellInfo->Effects[EFFECT_1].TriggerSpell });
    }

    // The triggered spell only targets its caster, the victims have to cast it and not the boss
    void PreventTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void HandleDisarm(SpellEffIndex effIndex)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), GetSpellInfo()->Effects[effIndex].TriggerSpell, true);
    }

    void Register() override
    {
        OnEffectLaunch.Register(&spell_nefarian_tail_lash::PreventTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHitTarget.Register(&spell_nefarian_tail_lash::HandleDisarm, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
    }
};
}

void AddSC_boss_nefarian()
{
    using namespace BlackwingLair;
    using namespace BlackwingLair::Nefarian;
    new boss_victor_nefarius();
    new boss_nefarian();
    RegisterSpellScript(spell_nefarian_class_call);
    RegisterSpellScript(spell_nefarian_corrupted_healing);
    RegisterSpellScript(spell_nefarian_wild_magic);
    RegisterSpellScript(spell_nefarian_corrupted_totems);
    RegisterSpellScript(spell_nefarian_summon_infernals);
    RegisterSpellScript(spell_nefarian_tail_lash);
}
