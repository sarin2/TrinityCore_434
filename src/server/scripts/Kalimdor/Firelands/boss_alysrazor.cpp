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
#include "CellImpl.h"
#include "Containers.h"
#include "DBCStores.h"
#include "firelands.h"
#include "GameObject.h"
#include "GridNotifiersImpl.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSplineInit.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Firelands::Alysrazor
{
enum Texts
{
    // Egg Pile
    EMOTE_CRACKING_EGGS         = 0,    // The Molten Eggs begin to crack and splinter!

    // Alysrazor
    SAY_AGGRO                   = 0,
    SAY_FLIGHT                  = 1,
    SAY_SLAY                    = 2,
    SAY_VORTEX                  = 3,
    SAY_BURNOUT                 = 4,
    SAY_IGNITED                 = 5,
    SAY_DEATH                   = 6,
    SAY_ANNOUNCE_EGGS           = 7,
    SAY_ANNOUNCE_CIRCLE         = 8,
    SAY_ANNOUNCE_FIERY_VORTEX   = 9,
    SAY_ANNOUNCE_BURNOUT        = 10,
    SAY_ANNOUNCE_IGNITED        = 11,
    SAY_ANNOUNCE_FULL_POWER     = 12,
    SAY_ANNOUNCE_FIRESTORM      = 13,
    SAY_ANNOUNCE_BERSERK        = 14,
    SAY_ANNOUNCE_LAVA_WORMS     = 15,

    // Blazing Talon Initiate (east)
    SAY_INITIATE_EAST_CALL      = 0,
    SAY_INITIATE_EAST_BEHOLD    = 1,
    SAY_INITIATE_EAST_WITNESS   = 2,

    // Blazing Talon Initiate (west)
    SAY_INITIATE_WEST_PERISH    = 0,
    SAY_INITIATE_WEST_BEHOLD    = 1,

    // Blazing Talon Clawshaper
    SAY_CLAWSHAPER_LANDED       = 0,

    // Herald of the Burning End
    SAY_ANNOUNCE_CATACLYSM      = 0,
    SAY_CATACLYSM               = 1,

    // Majordomo Staghelm
    SAY_STAGHELM_VISITORS       = 0,
    SAY_STAGHELM_ALYSRA         = 1,
    SAY_STAGHELM_FAREWELL       = 2
};

enum Spells
{
    // Harbinger of Flame
    SPELL_FIRE_IT_UP                            = 100093,
    SPELL_FIEROBLAST_TRASH                      = 100094,
    SPELL_FIEROCLAST_BARRAGE                    = 100095,
    SPELL_FIRE_CHANNELING                       = 100109,

    // Blazing Monstrosity
    SPELL_RIDE_MONSTROSITY                      = 93970,
    SPELL_SHARE_HEALTH_LEFT                     = 101502,
    SPELL_SHARE_HEALTH_RIGHT                    = 101503,
    SPELL_SLEEP_ULTRA_HIGH_PRIORITY             = 99480,
    SPELL_GENERIC_DUMMY_CAST                    = 100088,
    SPELL_LEFT_SIDE_SMACK_L                     = 100076,
    SPELL_RIGHT_SIDE_SMACK_L                    = 100078,
    SPELL_HEAD_BONK_L                           = 100080,
    SPELL_TICKLE_L                              = 100082,
    SPELL_KNOCKBACK_RIGHT                       = 100084,
    SPELL_KNOCKBACK_LEFT                        = 100085,
    SPELL_KNOCKBACK_FORWARD                     = 100086,
    SPELL_KNOCKBACK_BACK                        = 100087,
    SPELL_HEAD_BONK_R                           = 100089,
    SPELL_LEFT_SIDE_SMACK_R                     = 100090,
    SPELL_RIGHT_SIDE_SMACK_R                    = 100091,
    SPELL_TICKLE_R                              = 100092,
    SPELL_MOLTEN_BARRAGE_EFFECT_L               = 100071,
    SPELL_MOLTEN_BARRAGE_LEFT                   = 100072,
    SPELL_MOLTEN_BARRAGE_RIGHT                  = 100073,
    SPELL_MOLTEN_BARRAGE_EFFECT_R               = 100074,
    SPELL_MOLTEN_BARRAGE_VISUAL                 = 100075,
    SPELL_AGGRO_CLOSEST                         = 100462,
    SPELL_INVISIBILITY_AND_STEALTH_DETECTION    = 18950,

    // Egg Pile
    SPELL_SUMMON_SMOULDERING_HATCHLING          = 100096,
    SPELL_MOLTEN_EGG_TRASH_CALL_L               = 100097,
    SPELL_MOLTEN_EGG_TRASH_CALL_R               = 100098,
    SPELL_ALYSRAZOR_COSMETIC_EGG_XPLOSION       = 100099,

    // Alysrazor
    SPELL_FIRESTORM_INITIAL                     = 99605,
    SPELL_FIRESTORM_HEROIC                      = 100744,
    SPELL_VOLCANIC_FIRE                         = 98462,
    SPELL_BLAZING_CLAW                          = 99843,
    SPELL_MOLTING                               = 99464,
    SPELL_MOLTING_FULL_POWER                    = 99504,
    SPELL_CREATE_PYRESHELL_FRAGMENT             = 100519,
    SPELL_CANCEL_WINGS_OF_FLAME                 = 99932,
    SPELL_CANCEL_MOLTEN_FEATHERS                = 99933,
    SPELL_HARSH_WINDS                           = 100640,
    SPELL_BURNOUT                               = 99432,
    SPELL_SPARK                                 = 99921,
    SPELL_IGNITED                               = 99922,
    SPELL_BERSERK                               = 26662,

    // Molten Feather and Blazing Power
    SPELL_MOLTEN_FEATHER                        = 97128,
    SPELL_MOLTEN_FEATHER_BAR                    = 101410,
    SPELL_WINGS_OF_FLAME                        = 98619,
    SPELL_BLAZING_POWER_HASTE                   = 99461,
    SPELL_ALYSRAS_RAZOR                         = 100029,

    // Blazing Talon Initiate
    SPELL_FIEROBLAST                            = 101223,
    SPELL_BRUSHFIRE                             = 98868,
    SPELL_BLAZING_SHIELD                        = 101484,

    // Brushfire
    SPELL_BRUSHFIRE_PERIODIC                    = 98884,

    // Blazing Talon Clawshaper
    SPELL_BLAZING_TALON_TRANSFORM               = 99923,
    SPELL_IGNITION                              = 99919,

    // Voracious Hatchling
    SPELL_IMPRINTED_PLAYER                      = 99389,
    SPELL_IMPRINTED_HATCHLING                   = 99390,
    SPELL_SATIATED                              = 99359,
    SPELL_HUNGRY                                = 99361,
    SPELL_TANTRUM                               = 99362,
    SPELL_GUSHING_WOUND_1                       = 99308,
    SPELL_GUSHING_WOUND_2                       = 100024,

    // Plump Lava Worm
    SPELL_LAVA_SPEW                             = 99335,

    // Herald of the Burning End and Molten Meteor
    SPELL_CATACLYSM                             = 100761,
    SPELL_MOLTEN_METEOR_PERIODIC                = 99215,
    SPELL_MOLTEN_BOULDER                        = 99275,

    // Majordomo Staghelm
    SPELL_SMOLDERING_ROOTS                      = 100559,
    SPELL_REMOVE_SMOLDERING_ROOTS               = 100561,
    SPELL_SACRIFICE_TO_THE_FLAME                = 100557,
    SPELL_FANDRAL_TRANSFORM                     = 100565
};

#define SPELL_SHARE_HEALTH          (me->GetEntry() == NPC_BLAZING_MONSTROSITY_LEFT ? SPELL_SHARE_HEALTH_LEFT : SPELL_SHARE_HEALTH_RIGHT)
#define SPELL_MOLTEN_BARRAGE        (me->GetEntry() == NPC_BLAZING_MONSTROSITY_LEFT ? SPELL_MOLTEN_BARRAGE_LEFT : SPELL_MOLTEN_BARRAGE_RIGHT)
#define SPELL_MOLTEN_BARRAGE_EFFECT (me->GetEntry() == NPC_BLAZING_MONSTROSITY_LEFT ? SPELL_MOLTEN_BARRAGE_EFFECT_L : SPELL_MOLTEN_BARRAGE_EFFECT_R)

enum Events
{
    // Blazing Monstrosity
    EVENT_START_SPITTING                = 1,
    EVENT_CONTINUE_SPITTING             = 2,

    // Harbinger of Flame
    EVENT_FIEROBLAST                    = 1,
    EVENT_FIEROCLAST_BARRAGE            = 2,

    // Egg Pile
    EVENT_SUMMON_SMOULDERING_HATCHLING  = 1,

    // Alysrazor
    EVENT_CIRCLE                        = 1,
    EVENT_START_FLIGHT_PHASE,
    EVENT_TALK_FLIGHT,
    EVENT_MOLTING,
    EVENT_BLAZING_POWER,
    EVENT_INCENDIARY_CLOUD,
    EVENT_INITIATES,
    EVENT_BROODMOTHERS,
    EVENT_LAVA_WORMS,
    EVENT_SWOOP,
    EVENT_SWOOP_END,
    EVENT_CATACLYSM,
    EVENT_FIRESTORM,
    EVENT_FIRESTORM_CAST,
    EVENT_FIRESTORM_END,
    EVENT_START_VORTEX_PHASE,
    EVENT_TALK_CIRCLE,
    EVENT_FIERY_VORTEX,
    EVENT_FIERY_TORNADOES,
    EVENT_HARSH_WINDS,
    EVENT_BLAZING_POWER_GROUND,
    EVENT_START_BURNOUT_PHASE,
    EVENT_BURNOUT_LANDED,
    EVENT_TALK_BURNOUT,
    EVENT_TALK_IGNITED,
    EVENT_CHECK_MOLTEN_POWER,
    EVENT_BERSERK,

    // Blazing Talon Initiate
    EVENT_FIEROBLAST_INITIATE,
    EVENT_BRUSHFIRE,
    EVENT_BLAZING_SHIELD,

    // Blazing Talon Clawshaper
    EVENT_IGNITION,

    // Voracious Hatchling
    EVENT_IMPRINT,
    EVENT_CHECK_HUNGER,
    EVENT_GUSHING_WOUND,

    // Majordomo Staghelm
    EVENT_STAGHELM_ROOTS,
    EVENT_STAGHELM_TALK_ALYSRA,
    EVENT_STAGHELM_SACRIFICE,
    EVENT_STAGHELM_TALK_FAREWELL,
    EVENT_STAGHELM_LEAVE
};

enum Actions
{
    ACTION_START_INTRO          = 1,
    ACTION_ATTACK_RAID          = 2
};

enum Phases
{
    PHASE_FLIGHT                = 1,
    PHASE_VORTEX                = 2,
    PHASE_BURNOUT               = 3,
    PHASE_IGNITED               = 4
};

enum MovePoints
{
    POINT_INTRO_LANDING         = 1,
    POINT_TAKEOFF,
    POINT_SWOOP_START,
    POINT_SWOOP_END,
    POINT_FIRESTORM,
    POINT_BURNOUT,
    POINT_LANDING,
    POINT_DROP_EGG,
    POINT_ARENA_BORDER
};

enum MiscData
{
    DATA_LANDING_TEXT           = 1,
    MODEL_INVISIBLE_STALKER     = 11686,
    ANIM_KIT_BIRD_WAKE          = 1469,
    ANIM_KIT_BIRD_TURN          = 1473,
    FIERY_TORNADO_COUNT         = 6,
    IMPRINTED_AURA_STATE        = 22,
};

// Achievement "Do a Barrel Roll!": a member of the raid has been hit by one of the avoidable attacks
enum WorldStateIds
{
    WORLD_STATE_ID_HIT_BY_FIERY_TORNADO     = 5936,
    WORLD_STATE_ID_HIT_BY_BRUSHFIRE         = 5938,
    WORLD_STATE_ID_HIT_BY_LAVA_SPEW         = 5939,
    WORLD_STATE_ID_HIT_BY_INCENDIARY_CLOUD  = 5940
};

class RespawnEggEvent : public BasicEvent
{
    public:
        explicit RespawnEggEvent(Creature* egg) : _egg(egg) { }

        bool Execute(uint64 /*time*/, uint32 /*diff*/)
        {
            _egg->RestoreDisplayId();
            return true;
        }

    private:
        Creature* _egg;
};

class MoltenEggCheck
{
    public:
        explicit MoltenEggCheck(Creature* pile) : _eggPile(pile) { }

        bool operator()(Unit* object) const
        {
            if (object->GetEntry() != NPC_MOLTEN_EGG_TRASH)
                return false;

            if (object->GetDisplayId() != object->GetNativeDisplayId())
                return false;

            if (_eggPile->GetDistance2d(object) > 20.0f)
                return false;

            return true;
        }

    private:
        Creature* _eggPile;
};

class TrashRespawnWorker
{
    public:
        void operator()(Creature* creature) const
        {
            switch (creature->GetEntry())
            {
                case NPC_BLAZING_MONSTROSITY_LEFT:
                case NPC_BLAZING_MONSTROSITY_RIGHT:
                case NPC_EGG_PILE:
                case NPC_HARBINGER_OF_FLAME:
                case NPC_MOLTEN_EGG_TRASH:
                    if (!creature->IsAlive())
                        creature->Respawn(true);
                    break;
                case NPC_SMOULDERING_HATCHLING:
                    creature->DespawnOrUnsummon();
                    break;
            }
        }
};

static void AlysrazorTrashEvaded(Creature* creature)
{
    TrashRespawnWorker check;
    Trinity::CreatureWorker<TrashRespawnWorker> worker(creature, check);
    Cell::VisitGridObjects(creature, worker, SIZE_OF_GRIDS);
}

class npc_harbinger_of_flame : public CreatureScript
{
    public:
        npc_harbinger_of_flame() : CreatureScript("npc_harbinger_of_flame") { }

        struct npc_harbinger_of_flameAI : public ScriptedAI
        {
            npc_harbinger_of_flameAI(Creature* creature) : ScriptedAI(creature)
            {
            }

            void JustEngagedWith(Unit* /*target*/) override
            {
                if (Creature* bird = ObjectAccessor::GetCreature(*me, me->GetChannelObjectGuid()))
                    DoZoneInCombat(bird);

                me->InterruptSpell(CURRENT_CHANNELED_SPELL);
                _events.Reset();
                _events.ScheduleEvent(EVENT_FIEROBLAST, 1);
                _events.ScheduleEvent(EVENT_FIEROCLAST_BARRAGE, 6000);
            }

            void JustReachedHome() override
            {
                AlysrazorTrashEvaded(me);
            }

            void MoveInLineOfSight(Unit* unit) override
            {
                if (me->IsInCombat())
                    return;

                if (!unit->IsCharmedOwnedByPlayerOrPlayer())
                    return;

                ScriptedAI::MoveInLineOfSight(unit);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!me->IsInCombat())
                    if (!me->GetCurrentSpell(CURRENT_CHANNELED_SPELL))
                        if (Creature* fireBird = me->FindNearestCreature((me->GetHomePosition().GetPositionY() > -275.0f ? NPC_BLAZING_MONSTROSITY_LEFT : NPC_BLAZING_MONSTROSITY_RIGHT), 100.0f))
                            DoCast(fireBird, SPELL_FIRE_CHANNELING);

                if (!UpdateVictim())
                    return;

                _events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = _events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_FIEROBLAST:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, false, true, -SPELL_RIDE_MONSTROSITY))
                                DoCast(target, SPELL_FIEROBLAST_TRASH);
                            _events.RescheduleEvent(EVENT_FIEROBLAST, 500);  // cast time is longer, but thanks to UNIT_STATE_CASTING check it won't trigger more often (need this because this creature gets a stacking haste aura)
                            break;
                        case EVENT_FIEROCLAST_BARRAGE:
                            DoCastAOE(SPELL_FIEROCLAST_BARRAGE);
                            _events.ScheduleEvent(EVENT_FIEROCLAST_BARRAGE, urand(9000, 12000));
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
            return new npc_harbinger_of_flameAI(creature);
        }
};

class npc_blazing_monstrosity : public CreatureScript
{
    public:
        npc_blazing_monstrosity() : CreatureScript("npc_blazing_monstrosity") { }

        struct npc_blazing_monstrosityAI : public PassiveAI
        {
            npc_blazing_monstrosityAI(Creature* creature) : PassiveAI(creature), _summons(creature)
            {
            }

            void EnterEvadeMode(EvadeReason why) override
            {
                _summons.DespawnAll();
                _events.Reset();
                PassiveAI::EnterEvadeMode(why);
            }

            void JustDied(Unit* /*killer*/) override
            {
                _summons.DespawnAll();
                _events.Reset();
            }

            void JustReachedHome() override
            {
                AlysrazorTrashEvaded(me);
            }

            void JustEngagedWith(Unit* /*target*/) override
            {
                DoZoneInCombat();
                me->RemoveAurasDueToSpell(SPELL_SLEEP_ULTRA_HIGH_PRIORITY);
                me->PlayOneShotAnimKitId(ANIM_KIT_BIRD_WAKE);
                _events.Reset();
                _events.ScheduleEvent(EVENT_START_SPITTING, 6000);
                _events.ScheduleEvent(EVENT_CONTINUE_SPITTING, 9000);
            }

            void PassengerBoarded(Unit* passenger, int8 /*seat*/, bool apply) override
            {
                if (!apply)
                    return;

                // Our passenger is another vehicle (boardable by players)
                DoCast(passenger, SPELL_SHARE_HEALTH, true);
                passenger->SetFaction(35);
                passenger->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);

                // Hack to relocate vehicle on vehicle so exiting players are not moved under map
                Movement::MoveSplineInit init(passenger);
                init.DisableTransportPathTransformations();
                init.MoveTo(0.6654003f, 0.0f, 1.9815f);
                init.SetFacing(0.0f);
                init.Launch();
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
                if (!UpdateVictim())
                    return;

                _events.Update(diff);

                while (uint32 eventId = _events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_START_SPITTING:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, false, true, -SPELL_RIDE_MONSTROSITY))
                                DoCast(target, SPELL_MOLTEN_BARRAGE);
                            break;
                        case EVENT_CONTINUE_SPITTING:
                            DoCastAOE(SPELL_MOLTEN_BARRAGE_EFFECT);
                            if (Creature* egg = me->FindNearestCreature(NPC_EGG_PILE, 100.0f))
                                egg->AI()->DoAction(me->GetEntry());
                            break;
                    }
                }
            }

        private:
            SummonList _summons;
            EventMap _events;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_blazing_monstrosityAI(creature);
        }
};

class npc_molten_barrage : public CreatureScript
{
    public:
        npc_molten_barrage() : CreatureScript("npc_molten_barrage") { }

        struct npc_molten_barrageAI : public NullCreatureAI
        {
            npc_molten_barrageAI(Creature* creature) : NullCreatureAI(creature) { }

            void AttackStart(Unit* target) override
            {
                if (target)
                    me->GetMotionMaster()->MoveFollow(target, 0.0f, 0.0f, MOTION_SLOT_IDLE);
            }

            void IsSummonedBy(Unit* /*summoner*/) override
            {
                DoCastAOE(SPELL_AGGRO_CLOSEST, true);
                DoCast(me, SPELL_MOLTEN_BARRAGE_VISUAL);
                DoCast(me, SPELL_INVISIBILITY_AND_STEALTH_DETECTION, true);
            }

            void MovementInform(uint32 movementType, uint32 /*pointId*/) override
            {
                if (movementType != EFFECT_MOTION_TYPE)
                    return;

                DoCastAOE(SPELL_AGGRO_CLOSEST);
                me->ClearUnitState(UNIT_STATE_CANNOT_TURN);
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_molten_barrageAI(creature);
        }
};

class npc_egg_pile : public CreatureScript
{
    public:
        npc_egg_pile() : CreatureScript("npc_egg_pile") { }

        struct npc_egg_pileAI : public CreatureAI
        {
            npc_egg_pileAI(Creature* creature) : CreatureAI(creature)
            {
            }

            void AttackStart(Unit* /*target*/) override { }

            void Reset() override
            {
                me->SetReactState(REACT_PASSIVE);
                _events.Reset();
                _callHatchlingSpell = 0;
            }

            void JustDied(Unit* /*killer*/) override
            {
                _events.Reset();
                std::list<Creature*> eggs;
                GetCreatureListWithEntryInGrid(eggs, me, NPC_MOLTEN_EGG_TRASH, 20.0f);
                for (std::list<Creature*>::const_iterator itr = eggs.begin(); itr != eggs.end(); ++itr)
                    (*itr)->CastSpell(*itr, SPELL_ALYSRAZOR_COSMETIC_EGG_XPLOSION, TRIGGERED_FULL_MASK);

                DoCast(me, SPELL_ALYSRAZOR_COSMETIC_EGG_XPLOSION, true);
            }

            void JustReachedHome() override
            {
                AlysrazorTrashEvaded(me);
            }

            void DoAction(int32 action) override
            {
                if (action != NPC_BLAZING_MONSTROSITY_LEFT &&
                    action != NPC_BLAZING_MONSTROSITY_RIGHT)
                    return;

                if (action == NPC_BLAZING_MONSTROSITY_LEFT)
                    Talk(EMOTE_CRACKING_EGGS);

                _callHatchlingSpell = (action == NPC_BLAZING_MONSTROSITY_LEFT) ? SPELL_MOLTEN_EGG_TRASH_CALL_L : SPELL_MOLTEN_EGG_TRASH_CALL_R;
                DoZoneInCombat();
                _events.Reset();
                _events.ScheduleEvent(EVENT_SUMMON_SMOULDERING_HATCHLING, 1);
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
                        case EVENT_SUMMON_SMOULDERING_HATCHLING:
                        {
                            std::list<Creature*> eggs;
                            MoltenEggCheck check(me);
                            Trinity::CreatureListSearcher<MoltenEggCheck> searcher(me, eggs, check);
                            Cell::VisitGridObjects(me, searcher, 20.0f);

                            if (!eggs.empty())
                            {
                                Creature* egg = Trinity::Containers::SelectRandomContainerElement(eggs);
                                egg->CastSpell(egg, SPELL_SUMMON_SMOULDERING_HATCHLING, TRIGGERED_FULL_MASK);
                                egg->SetDisplayId(MODEL_INVISIBLE_STALKER);
                                egg->m_Events.AddEvent(new RespawnEggEvent(egg), egg->m_Events.CalculateTime(5000));
                            }

                            if (_callHatchlingSpell)
                                DoCastAOE(_callHatchlingSpell, true);
                            _events.ScheduleEvent(EVENT_SUMMON_SMOULDERING_HATCHLING, urand(6000, 10000));
                            break;
                        }
                        default:
                            break;
                    }
                }

                DoMeleeAttackIfReady();
            }

        private:
            EventMap _events;
            uint32 _callHatchlingSpell =0;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_egg_pileAI(creature);
        }
};

class spell_alysrazor_cosmetic_egg_xplosion : public SpellScriptLoader
{
    public:
        spell_alysrazor_cosmetic_egg_xplosion() : SpellScriptLoader("spell_alysrazor_cosmetic_egg_xplosion") { }

        class spell_alysrazor_cosmetic_egg_xplosion_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                if (!sCreatureDisplayInfoStore.LookupEntry(MODEL_INVISIBLE_STALKER))
                    return false;
                return true;
            }

            void HandleExplosion(SpellEffIndex effIndex)
            {
                PreventHitDefaultEffect(effIndex);
                GetHitUnit()->SetDisplayId(MODEL_INVISIBLE_STALKER);
                if (Creature* creature = GetHitCreature())
                    creature->DespawnOrUnsummon(4000);
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_alysrazor_cosmetic_egg_xplosion_SpellScript::HandleExplosion, EFFECT_0, SPELL_EFFECT_DUMMY);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_alysrazor_cosmetic_egg_xplosion_SpellScript();
        }
};

class spell_alysrazor_turn_monstrosity : public SpellScriptLoader
{
    public:
        spell_alysrazor_turn_monstrosity() : SpellScriptLoader("spell_alysrazor_turn_monstrosity") { }

        class spell_alysrazor_turn_monstrosity_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_GENERIC_DUMMY_CAST, SPELL_KNOCKBACK_RIGHT, SPELL_KNOCKBACK_LEFT, SPELL_KNOCKBACK_FORWARD, SPELL_KNOCKBACK_BACK });
            }

            void KnockBarrage(SpellEffIndex effIndex)
            {
                PreventHitDefaultEffect(effIndex);
                GetHitUnit()->GetMotionMaster()->MoveIdle();
                if (TempSummon* summ = GetHitUnit()->ToTempSummon())
                    if (Unit* summoner = summ->GetSummoner())
                        GetHitUnit()->CastSpell(summoner, SPELL_GENERIC_DUMMY_CAST, TRIGGERED_FULL_MASK);

                float angle = 0.0f;
                if (Unit* bird = GetCaster()->GetVehicleBase())
                {
                    bird->SetOrientationTowards(GetHitUnit());
                    angle = bird->GetOrientation();
                }

                uint32 spellId = 0;
                switch (GetSpellInfo()->Id)
                {
                    case SPELL_RIGHT_SIDE_SMACK_R:
                    case SPELL_RIGHT_SIDE_SMACK_L:
                        spellId = SPELL_KNOCKBACK_RIGHT;
                        angle -= float(M_PI) * 0.5f;
                        break;
                    case SPELL_LEFT_SIDE_SMACK_R:
                    case SPELL_LEFT_SIDE_SMACK_L:
                        spellId = SPELL_KNOCKBACK_LEFT;
                        angle += float(M_PI) * 0.5f;
                        break;
                    case SPELL_HEAD_BONK_R:
                    case SPELL_HEAD_BONK_L:
                        spellId = SPELL_KNOCKBACK_FORWARD;
                        break;
                    case SPELL_TICKLE_R:
                    case SPELL_TICKLE_L:
                        spellId = SPELL_KNOCKBACK_BACK;
                        angle -= float(M_PI);
                        break;
                }

                // Cannot wait for object update to process facing spline, it's needed in next spell cast
                GetHitUnit()->SetOrientation(angle);
                GetHitUnit()->SetFacingTo(angle);
                GetHitUnit()->AddUnitState(UNIT_STATE_CANNOT_TURN);
                GetHitUnit()->CastSpell(GetHitUnit(), spellId, TRIGGERED_FULL_MASK);
            }

            void TurnBird(SpellEffIndex effIndex)
            {
                PreventHitDefaultEffect(effIndex);
                GetHitUnit()->PlayOneShotAnimKitId(ANIM_KIT_BIRD_TURN);
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_alysrazor_turn_monstrosity_SpellScript::KnockBarrage, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
                OnEffectHitTarget.Register(&spell_alysrazor_turn_monstrosity_SpellScript::TurnBird, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_alysrazor_turn_monstrosity_SpellScript();
        }
};

class spell_alysrazor_aggro_closest : public SpellScriptLoader
{
    public:
        spell_alysrazor_aggro_closest() : SpellScriptLoader("spell_alysrazor_aggro_closest") { }

        class spell_alysrazor_aggro_closest_SpellScript : public SpellScript
        {
            bool Load() override
            {
                return GetCaster()->GetTypeId() == TYPEID_UNIT;
            }

            void HandleEffect(SpellEffIndex effIndex)
            {
                PreventHitDefaultEffect(effIndex);

                // The barrage is a trigger creature and has no threat list, so the closest target is searched here
                float const distance = GetCaster()->GetExactDist2d(GetHitUnit());
                if (_target && distance >= _distance)
                    return;

                _target = GetHitUnit();
                _distance = distance;
            }

            void UpdateTarget()
            {
                GetCaster()->ClearUnitState(UNIT_STATE_CASTING);
                if (_target)
                    GetCaster()->GetAI()->AttackStart(_target);
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_alysrazor_aggro_closest_SpellScript::HandleEffect, EFFECT_0, SPELL_EFFECT_DUMMY);
                AfterCast.Register(&spell_alysrazor_aggro_closest_SpellScript::UpdateTarget);
            }

            Unit* _target = nullptr;
            float _distance = 0.0f;
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_alysrazor_aggro_closest_SpellScript();
        }
};

class spell_alysrazor_fieroblast : public SpellScriptLoader
{
    public:
        spell_alysrazor_fieroblast() : SpellScriptLoader("spell_alysrazor_fieroblast") { }

        class spell_alysrazor_fieroblast_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_FIRE_IT_UP });
            }

            void FireItUp()
            {
                GetCaster()->CastSpell(GetCaster(), SPELL_FIRE_IT_UP, TRIGGERED_FULL_MASK);
            }

            void Register() override
            {
                AfterCast.Register(&spell_alysrazor_fieroblast_SpellScript::FireItUp);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_alysrazor_fieroblast_SpellScript();
        }
};

// The arena of Alysrazor
Position const ArenaCenter              = { -42.0f, -276.0f, 54.5f, 3.1415927f };
Position const InitiateEastSpawn        = { -1.0f,  -370.0f, 85.0f };
Position const InitiateEastLanding      = { -19.0f, -329.0f, 53.0f };
Position const InitiateWestSpawn        = { -108.0f, -203.0f, 88.0f };
Position const InitiateWestLanding      = { -76.0f, -240.0f, 57.5f };
Position const BroodmotherSpawn1        = { -80.0f, -190.0f, 95.0f };
Position const BroodmotherSpawn2        = { -80.0f, -370.0f, 95.0f };
Position const MoltenEggPosition1       = { -60.0f, -248.0f, 58.0f };
Position const MoltenEggPosition2       = { -60.0f, -304.0f, 58.0f };
Position const StaghelmDestination      = { 190.0f, -248.0f, 110.0f };
static constexpr float const ArenaRadius            = 55.0f;
static constexpr float const FlightHeight           = 40.0f;
static constexpr float const FlightRadius           = 45.0f;
static constexpr float const SwoopHeight            = 8.0f;
// The lane of the low flights during a Molting leads through the center to the volcano in the north-east
static constexpr float const SwoopLaneOrientation   = -0.66f;
static constexpr float const SwoopRadius            = 46.0f;
static constexpr float const SwoopSpeed             = 9.2f;
static constexpr Milliseconds const SwoopApproach   = 4s;
static constexpr float const HarshWindsDistance     = 60.0f;

// Times of the flight phase after the start of the encounter and after each Full Power.
// The initiates land 5 seconds, the eggs open 19 seconds and the heralds start to cast 2 seconds after their event
struct FlightTimes
{
    std::vector<Milliseconds> Moltings;
    std::vector<Milliseconds> Initiates;
    std::vector<Milliseconds> Broodmothers;
    std::vector<Milliseconds> LavaWorms;
    std::vector<Milliseconds> Heralds;
    std::vector<Milliseconds> Firestorms;
    Milliseconds Vortex;
};

FlightTimes const FirstFlightNormal =
{
    { 12500ms, 72500ms, 132500ms },
    { 23s, 54500ms, 86s, 108s, 129s, 148s },
    { 28s },
    { 66s, 129s },
    { },
    { },
    187s
};

FlightTimes const LaterFlightNormal =
{
    { 53s, 112s },
    { 8500ms, 40s, 71500ms, 93s, 114s, 135s },
    { 13s },
    { 52s, 113s },
    { },
    { },
    167s
};

// Each Firestorm on heroic difficulty comes with one more Molting and is followed by new eggs
FlightTimes const FirstFlightHeroic =
{
    { 12500ms },
    { 23s, 45s, 109s, 130s, 151s, 192s },
    { 17s },
    { 45s, 130s, 212s },
    { 31s, 63s, 116s, 148s, 209s },
    { 91s, 174s },
    244s
};

FlightTimes const LaterFlightHeroic =
{
    { },
    { 8s, 30s, 82s, 104s, 124s, 165s },
    { 3s },
    { 30s, 104s, 185s },
    { 16s, 47s, 89s, 122s, 182s },
    { 65s, 148s },
    218s
};

// The first two waves arrive on both sides, the later ones alternate between east and west. One initiate speaks for each wave
struct InitiateWave
{
    uint32 Speaker;
    uint8 Text;
    bool BothSides;
};

static constexpr std::array<InitiateWave, 6> const InitiateWaves =
{{
    { NPC_BLAZING_TALON_INITIATE_EAST, SAY_INITIATE_EAST_CALL,    true  },
    { NPC_BLAZING_TALON_INITIATE_EAST, SAY_INITIATE_EAST_CALL,    true  },
    { NPC_BLAZING_TALON_INITIATE_EAST, SAY_INITIATE_EAST_BEHOLD,  false },
    { NPC_BLAZING_TALON_INITIATE_WEST, SAY_INITIATE_WEST_PERISH,  false },
    { NPC_BLAZING_TALON_INITIATE_EAST, SAY_INITIATE_EAST_WITNESS, false },
    { NPC_BLAZING_TALON_INITIATE_WEST, SAY_INITIATE_WEST_BEHOLD,  false }
}};

static constexpr uint8 const MaxIgnitions = 3;

inline Position GetArenaPosition(WorldObject const* object, float distance, float angle, float height = 0.0f)
{
    Position position = ArenaCenter;
    position.m_positionX += distance * std::cos(angle);
    position.m_positionY += distance * std::sin(angle);
    float const ground = object->GetMap()->GetHeight(object->GetPhaseShift(), position.m_positionX, position.m_positionY, ArenaCenter.GetPositionZ() + 15.0f, true, 50.0f);
    if (ground > INVALID_HEIGHT)
        position.m_positionZ = ground;
    position.m_positionZ += height;
    return position;
}

inline float RandomAngle()
{
    return frand(0.0f, float(M_PI) * 2.0f);
}

struct boss_alysrazor : public BossAI
{
    boss_alysrazor(Creature* creature) : BossAI(creature, DATA_ALYSRAZOR), _introState(IntroState::Waiting), _introTimer(2 * IN_MILLISECONDS),
        _initiateWaves(0), _incendiaryClouds(0), _ignitions(0), _attackAfterLanding(false), _maneuvering(false) { }

    void InitializeAI() override
    {
        BossAI::InitializeAI();
        me->SetDisableGravity(true);
    }

    void JustAppeared() override
    {
        BossAI::JustAppeared();
        _introState = IntroState::Waiting;
        me->GetMotionMaster()->MoveCirclePath(ArenaCenter.GetPositionX(), ArenaCenter.GetPositionY(), me->GetPositionZ(), FlightRadius, true, 16);
    }

    void Reset() override
    {
        BossAI::Reset();
        me->SetReactState(REACT_PASSIVE);
        // The molten power only changes by the abilities of the encounter
        me->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_REGENERATE_POWER);
        me->SetMaxPower(POWER_MANA, 100);
        me->SetPower(POWER_MANA, 100);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        for (uint32 worldStateId : { WORLD_STATE_ID_HIT_BY_FIERY_TORNADO, WORLD_STATE_ID_HIT_BY_BRUSHFIRE, WORLD_STATE_ID_HIT_BY_LAVA_SPEW, WORLD_STATE_ID_HIT_BY_INCENDIARY_CLOUD })
            instance->DoUpdateWorldState(worldStateId, 0);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        DoCastSelf(SPELL_FIRESTORM_INITIAL, true);
        DoCastAOE(SPELL_MOLTEN_FEATHER_BAR, true);
        SetVolcanicFire(true);
        _ignitions = 0;

        events.ScheduleEvent(EVENT_BERSERK, 15min);
        // Delayed because the attack start still adds a chase movement after this call
        events.ScheduleEvent(EVENT_START_FLIGHT_PHASE, 1ms);
    }

    // Prevents that a chase movement replaces the scripted movement
    void AttackStart(Unit* who) override
    {
        if (!me->IsEngaged() || !me->HasReactState(REACT_PASSIVE))
            BossAI::AttackStart(who);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!me->IsAlive())
            return;

        CleanUpEncounter();
        summons.DespawnAll();
        _DespawnAtEvade(30s);
    }

    void JustDied(Unit* killer) override
    {
        BossAI::JustDied(killer);
        Talk(SAY_DEATH);
        CleanUpEncounter();
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);

        switch (summon->GetEntry())
        {
            case NPC_BLAZING_TALON_INITIATE_EAST:
            case NPC_BLAZING_TALON_INITIATE_WEST:
            case NPC_BLAZING_TALON_CLAWSHAPER:
            case NPC_VORACIOUS_HATCHLING_1:
            case NPC_VORACIOUS_HATCHLING_2:
                DoZoneInCombat(summon);
                break;
            default:
                break;
        }
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_ATTACK_RAID)
            return;

        // Alysrazor arrives after Majordomo Staghelm has left the arena
        me->m_Events.AddEventAtOffset([this]()
        {
            _attackAfterLanding = true;
            Land();
        }, 9600ms);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        switch (id)
        {
            case POINT_INTRO_LANDING:
                _introState = IntroState::Finished;
                me->SetHomePosition(ArenaCenter);
                me->SetFacingTo(ArenaCenter.GetOrientation());
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC);
                me->SetReactState(REACT_AGGRESSIVE);
                if (_attackAfterLanding)
                {
                    // The raid is held by the roots until she attacks
                    DoCastAOE(SPELL_REMOVE_SMOLDERING_ROOTS, true);
                    DoZoneInCombat();
                }
                _attackAfterLanding = false;
                break;
            case POINT_TAKEOFF:
                events.ScheduleEvent(EVENT_CIRCLE, 1ms);
                break;
            case POINT_SWOOP_START:
                events.ScheduleEvent(EVENT_SWOOP, 1ms);
                break;
            case POINT_SWOOP_END:
                events.ScheduleEvent(EVENT_SWOOP_END, 1ms);
                break;
            case POINT_FIRESTORM:
                Talk(SAY_ANNOUNCE_FIRESTORM);
                events.ScheduleEvent(EVENT_FIRESTORM_CAST, 1s);
                break;
            case POINT_BURNOUT:
                events.ScheduleEvent(EVENT_BURNOUT_LANDED, 1ms, 0, PHASE_BURNOUT);
                break;
            default:
                break;
        }
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            // Flight
            case EVENT_CIRCLE:
                _maneuvering = false;
                Circle();
                break;
            case EVENT_START_FLIGHT_PHASE:
                StartFlightPhase();
                break;
            case EVENT_TALK_FLIGHT:
                Talk(SAY_FLIGHT);
                break;
            case EVENT_MOLTING:
            {
                // Alysrazor leaves her circle and crosses the arena close to the ground, starting at the nearer end of the lane
                _maneuvering = true;
                events.CancelEvent(EVENT_CIRCLE);
                _swoopAngle = std::cos(ArenaCenter.GetAngle(me) - SwoopLaneOrientation) >= 0.0f ? SwoopLaneOrientation : SwoopLaneOrientation + float(M_PI);
                Position const start = GetArenaPosition(me, SwoopRadius, _swoopAngle, SwoopHeight);
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(POINT_SWOOP_START, start, false, me->GetExactDist(start) * float(IN_MILLISECONDS) / SwoopApproach.count());
                break;
            }
            case EVENT_BLAZING_POWER:
                me->SummonCreature(NPC_BLAZING_POWER, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 3 * IN_MILLISECONDS);
                events.Repeat(4s);
                break;
            case EVENT_INCENDIARY_CLOUD:
                // The amount of clouds increases over time. There are always three clouds on heroic difficulty
                _incendiaryClouds = IsHeroic() ? 3 : std::min<uint8>(_incendiaryClouds + 1, 9);
                for (uint8 i = 0; i < (_incendiaryClouds + 2) / 3 + (IsHeroic() ? 2 : 0); ++i)
                    me->SummonCreature(NPC_INCENDIARY_CLOUD, me->GetNearPosition(9.0f, float(M_PI_2) + i * float(M_PI) * 2.0f / 3.0f), TEMPSUMMON_TIMED_DESPAWN, 3 * IN_MILLISECONDS);
                events.Repeat(8s);
                break;
            case EVENT_INITIATES:
            {
                InitiateWave const& wave = InitiateWaves[_initiateWaves++ % InitiateWaves.size()];
                for (uint32 entry : { NPC_BLAZING_TALON_INITIATE_EAST, NPC_BLAZING_TALON_INITIATE_WEST })
                {
                    if (!wave.BothSides && entry != wave.Speaker)
                        continue;

                    Creature* initiate = me->SummonCreature(entry, entry == NPC_BLAZING_TALON_INITIATE_EAST ? InitiateEastSpawn : InitiateWestSpawn, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS);
                    if (initiate && initiate->IsAIEnabled() && entry == wave.Speaker)
                        initiate->AI()->SetData(DATA_LANDING_TEXT, wave.Text);
                }
                break;
            }
            case EVENT_BROODMOTHERS:
                SummonBroodmothers();
                break;
            case EVENT_LAVA_WORMS:
                Talk(SAY_ANNOUNCE_LAVA_WORMS);
                for (uint8 i = 0; i < 4; ++i)
                    me->SummonCreature(NPC_PLUMP_LAVA_WORM, GetArenaPosition(me, 28.0f, float(M_PI_4) + i * float(M_PI_2)), TEMPSUMMON_TIMED_DESPAWN, 45 * IN_MILLISECONDS);
                break;
            case EVENT_SWOOP:
                DoCastSelf(SPELL_MOLTING, true);
                // The Firestorm replaces the Blazing Claw on heroic difficulty
                if (!IsHeroic())
                    DoCastSelf(SPELL_BLAZING_CLAW, true);
                me->GetMotionMaster()->MovePoint(POINT_SWOOP_END, GetArenaPosition(me, SwoopRadius, _swoopAngle + float(M_PI), SwoopHeight), false, SwoopSpeed);
                break;
            case EVENT_SWOOP_END:
                me->RemoveAurasDueToSpell(SPELL_BLAZING_CLAW);
                TakeOff();
                break;
            case EVENT_CATACLYSM:
                me->SummonCreature(NPC_HERALD_OF_THE_BURNING_END, GetArenaPosition(me, frand(5.0f, 25.0f), RandomAngle()), TEMPSUMMON_TIMED_DESPAWN, 20 * IN_MILLISECONDS);
                break;
            case EVENT_FIRESTORM:
            {
                if (_maneuvering)
                {
                    events.Repeat(1s);
                    break;
                }
                _maneuvering = true;
                Position position = ArenaCenter;
                position.m_positionZ += SwoopHeight;
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(POINT_FIRESTORM, position);
                break;
            }
            case EVENT_FIRESTORM_CAST:
                summons.DespawnEntry(NPC_BRUSHFIRE);
                DoCastSelf(SPELL_MOLTING, true);
                DoCastSelf(SPELL_FIRESTORM_HEROIC);
                // The events are waiting for the end of the Firestorm
                me->m_Events.AddEventAtOffset([this]()
                {
                    if (me->IsAlive() && me->IsEngaged())
                        SummonBroodmothers();
                }, 7s);
                events.ScheduleEvent(EVENT_FIRESTORM_END, 11s);
                break;
            case EVENT_FIRESTORM_END:
                RemoveMeteorCovers();
                TakeOff();
                break;

            // Fiery Vortex
            case EVENT_START_VORTEX_PHASE:
                if (_maneuvering)
                {
                    events.Repeat(1s);
                    break;
                }
                StartVortexPhase();
                break;
            case EVENT_TALK_CIRCLE:
                Talk(SAY_ANNOUNCE_CIRCLE);
                break;
            case EVENT_FIERY_VORTEX:
                Talk(SAY_ANNOUNCE_FIERY_VORTEX);
                DoCastAOE(SPELL_CANCEL_WINGS_OF_FLAME, true);
                me->SummonCreature(NPC_FIERY_VORTEX, GetArenaPosition(me, 0.0f, 0.0f), TEMPSUMMON_MANUAL_DESPAWN);
                break;
            case EVENT_FIERY_TORNADOES:
                for (uint8 i = 0; i < FIERY_TORNADO_COUNT; ++i)
                    if (Creature* tornado = me->SummonCreature(NPC_FIERY_TORNADO, GetArenaPosition(me, 25.0f + 13.0f * (i / 2), i * float(M_PI) + (i / 2)), TEMPSUMMON_MANUAL_DESPAWN))
                        if (tornado->IsAIEnabled())
                            tornado->AI()->SetData(0, i);
                break;
            case EVENT_HARSH_WINDS:
                DoCastAOE(SPELL_HARSH_WINDS, true);
                events.Repeat(1s);
                break;
            case EVENT_BLAZING_POWER_GROUND:
                me->SummonCreature(NPC_BLAZING_POWER, GetArenaPosition(me, frand(20.0f, 45.0f), RandomAngle(), 1.0f), TEMPSUMMON_TIMED_DESPAWN, 3 * IN_MILLISECONDS);
                events.Repeat(3s);
                break;

            // Burnout
            case EVENT_START_BURNOUT_PHASE:
                StartBurnoutPhase();
                break;
            case EVENT_BURNOUT_LANDED:
                Talk(SAY_ANNOUNCE_BURNOUT);
                events.ScheduleEvent(EVENT_TALK_BURNOUT, 2s, 0, PHASE_BURNOUT);
                me->SetDisableGravity(false);
                me->SetControlled(true, UNIT_STATE_ROOT);
                me->SetPower(POWER_MANA, 0);
                DoCastSelf(SPELL_BURNOUT, true);
                DoCastSelf(SPELL_SPARK, true);
                if (Creature* clawshaper = me->SummonCreature(NPC_BLAZING_TALON_CLAWSHAPER, InitiateEastSpawn, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS))
                    if (clawshaper->IsAIEnabled())
                        clawshaper->AI()->SetData(DATA_LANDING_TEXT, SAY_CLAWSHAPER_LANDED);
                me->SummonCreature(NPC_BLAZING_TALON_CLAWSHAPER, InitiateWestSpawn, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS);
                events.ScheduleEvent(EVENT_CHECK_MOLTEN_POWER, 1s, 0, PHASE_BURNOUT);
                break;
            case EVENT_TALK_BURNOUT:
                Talk(SAY_BURNOUT);
                break;
            case EVENT_TALK_IGNITED:
                Talk(SAY_IGNITED);
                break;
            case EVENT_CHECK_MOLTEN_POWER:
                if (events.IsInPhase(PHASE_BURNOUT) && me->GetPower(POWER_MANA) >= 50)
                    StartIgnitedPhase();
                else if (events.IsInPhase(PHASE_IGNITED) && me->GetPower(POWER_MANA) >= 100)
                {
                    // Alysrazor remains on the ground until the end of the encounter
                    if (_ignitions >= MaxIgnitions)
                    {
                        Talk(SAY_ANNOUNCE_BERSERK);
                        break;
                    }

                    Talk(SAY_ANNOUNCE_FULL_POWER);
                    me->RemoveAurasDueToSpell(SPELL_IGNITED);
                    me->RemoveAurasDueToSpell(SPELL_BLAZING_CLAW);
                    me->AttackStop();
                    me->SetReactState(REACT_PASSIVE);
                    DoCastSelf(SPELL_MOLTING_FULL_POWER, true); // also triggers Full Power
                    instance->SetData(DATA_CHARGE_FOCUS, NPC_DULL_PYRESHELL_FOCUS);
                    StartFlightPhase();
                    events.ScheduleEvent(EVENT_TALK_FLIGHT, 2s, 0, PHASE_FLIGHT);
                }
                else
                    events.Repeat(500ms);
                break;
            case EVENT_BERSERK:
                Talk(SAY_ANNOUNCE_BERSERK);
                DoCastSelf(SPELL_BERSERK, true);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_introState != IntroState::Finished)
        {
            UpdateIntro(diff);
            return;
        }

        BossAI::UpdateAI(diff);
    }

private:
    enum class IntroState : uint8
    {
        Waiting,
        Landing,
        Finished
    };

    // Alysrazor is circling above her arena until her brood has been defeated
    void UpdateIntro(uint32 diff)
    {
        if (_introTimer > diff)
        {
            _introTimer -= diff;
            return;
        }
        _introTimer = 2 * IN_MILLISECONDS;

        if (_introState != IntroState::Waiting || instance->GetBossState(DATA_ALYSRAZOR) == DONE)
            return;

        bool playerNearby = false;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player const* player = ref.GetSource())
                if (player->IsAlive() && player->GetExactDist2d(ArenaCenter) < 120.0f)
                    playerNearby = true;

        if (!playerNearby)
            return;

        for (uint32 entry : { NPC_BLAZING_MONSTROSITY_LEFT, NPC_BLAZING_MONSTROSITY_RIGHT, NPC_HARBINGER_OF_FLAME })
            if (me->FindNearestCreature(entry, 200.0f))
                return;

        if (!instance->GetData(DATA_ALYSRAZOR_INTRO_STARTED))
        {
            // Majordomo Staghelm has to notice the raid before the first attempt
            Creature* staghelm = me->FindNearestCreature(NPC_MAJORDOMO_STAGHELM_INTRO, 200.0f);
            if (staghelm && staghelm->IsAIEnabled())
            {
                if (!staghelm->SelectNearestPlayer(30.0f))
                    return;

                instance->SetData(DATA_ALYSRAZOR_INTRO_STARTED, 1);
                _introState = IntroState::Landing;
                staghelm->AI()->DoAction(ACTION_START_INTRO);
                return;
            }

            instance->SetData(DATA_ALYSRAZOR_INTRO_STARTED, 1);
        }

        Land();
    }

    void Land()
    {
        _introState = IntroState::Landing;
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_INTRO_LANDING, ArenaCenter);
    }

    void StartFlightPhase()
    {
        _initiateWaves = 0;
        _incendiaryClouds = 0;
        events.SetPhase(PHASE_FLIGHT);
        TakeOff();

        auto schedule = [this](uint32 eventId, std::vector<Milliseconds> const& times)
        {
            for (Milliseconds time : times)
                events.ScheduleEvent(eventId, time, 0, PHASE_FLIGHT);
        };

        bool const isFirstFlight = _ignitions == 0;
        FlightTimes const& times = IsHeroic() ? (isFirstFlight ? FirstFlightHeroic : LaterFlightHeroic) : (isFirstFlight ? FirstFlightNormal : LaterFlightNormal);
        for (Milliseconds molting : times.Moltings)
            events.ScheduleEvent(EVENT_MOLTING, molting - SwoopApproach, 0, PHASE_FLIGHT);
        schedule(EVENT_INITIATES, times.Initiates);
        schedule(EVENT_BROODMOTHERS, times.Broodmothers);
        schedule(EVENT_LAVA_WORMS, times.LavaWorms);
        schedule(EVENT_CATACLYSM, times.Heralds);
        schedule(EVENT_FIRESTORM, times.Firestorms);
        events.ScheduleEvent(EVENT_BLAZING_POWER, 8s, 0, PHASE_FLIGHT);
        events.ScheduleEvent(EVENT_INCENDIARY_CLOUD, 14s, 0, PHASE_FLIGHT);
        events.ScheduleEvent(EVENT_START_VORTEX_PHASE, times.Vortex, 0, PHASE_FLIGHT);
    }

    void SummonBroodmothers()
    {
        me->SummonCreature(NPC_BLAZING_BROODMOTHER_1, BroodmotherSpawn1, TEMPSUMMON_TIMED_DESPAWN, 40 * IN_MILLISECONDS);
        me->SummonCreature(NPC_BLAZING_BROODMOTHER_2, BroodmotherSpawn2, TEMPSUMMON_TIMED_DESPAWN, 40 * IN_MILLISECONDS);
    }

    void StartVortexPhase()
    {
        events.SetPhase(PHASE_VORTEX);
        Talk(SAY_VORTEX);
        summons.DespawnEntry(NPC_PLUMP_LAVA_WORM);
        Circle();

        events.ScheduleEvent(EVENT_TALK_CIRCLE, 2500ms, 0, PHASE_VORTEX);
        events.ScheduleEvent(EVENT_FIERY_VORTEX, 10s, 0, PHASE_VORTEX);
        events.ScheduleEvent(EVENT_HARSH_WINDS, 13s, 0, PHASE_VORTEX);
        events.ScheduleEvent(EVENT_BLAZING_POWER_GROUND, 13s, 0, PHASE_VORTEX);
        events.ScheduleEvent(EVENT_FIERY_TORNADOES, 13s, 0, PHASE_VORTEX);
        events.ScheduleEvent(EVENT_START_BURNOUT_PHASE, 31s, 0, PHASE_VORTEX);
    }

    void StartBurnoutPhase()
    {
        events.SetPhase(PHASE_BURNOUT);
        summons.DespawnEntry(NPC_FIERY_TORNADO);
        summons.DespawnEntry(NPC_FIERY_VORTEX);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_BURNOUT, ArenaCenter);
    }

    void StartIgnitedPhase()
    {
        ++_ignitions;
        events.SetPhase(PHASE_IGNITED);
        Talk(SAY_ANNOUNCE_IGNITED);
        events.ScheduleEvent(EVENT_TALK_IGNITED, 3500ms, 0, PHASE_IGNITED);
        DoCastAOE(SPELL_CANCEL_MOLTEN_FEATHERS, true);
        me->RemoveAurasDueToSpell(SPELL_BURNOUT);
        me->RemoveAurasDueToSpell(SPELL_SPARK);
        me->SetControlled(false, UNIT_STATE_ROOT);
        me->SetReactState(REACT_AGGRESSIVE);
        DoCastSelf(SPELL_IGNITED, true);
        DoCastSelf(SPELL_BLAZING_CLAW, true);
        events.ScheduleEvent(EVENT_CHECK_MOLTEN_POWER, 1s, 0, PHASE_IGNITED);
    }

    void TakeOff()
    {
        _maneuvering = true;
        me->SetDisableGravity(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_TAKEOFF, GetArenaPosition(me, FlightRadius, ArenaCenter.GetAngle(me), FlightHeight));
    }

    void Circle()
    {
        // Alysrazor is flying in small and rapid circles while the Fiery Vortex is active
        bool const vortex = events.IsInPhase(PHASE_VORTEX);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveCirclePath(ArenaCenter.GetPositionX(), ArenaCenter.GetPositionY(), ArenaCenter.GetPositionZ() + FlightHeight,
            vortex ? 20.0f : FlightRadius, true, 16, vortex ? 30.0f : 14.0f);
    }

    void SetVolcanicFire(bool apply)
    {
        std::list<Creature*> bunnies;
        GetCreatureListWithEntryInGrid(bunnies, me, NPC_VOLCANO_FIRE_BUNNY, 200.0f);
        for (Creature* bunny : bunnies)
        {
            // Only the bunnies on the ground are blocking the ways to the arena
            if (bunny->GetPositionZ() > ArenaCenter.GetPositionZ() + 5.0f)
                continue;

            if (apply)
                bunny->CastSpell(bunny, SPELL_VOLCANIC_FIRE, true);
            else
                bunny->RemoveAurasDueToSpell(SPELL_VOLCANIC_FIRE);
        }
    }

    void RemoveMeteorCovers()
    {
        summons.DespawnEntry(NPC_MOLTEN_METEOR_COVER);
        std::list<GameObject*> meteors;
        GetGameObjectListWithEntryInGrid(meteors, me, GO_MOLTEN_METEOR, 200.0f);
        for (GameObject* meteor : meteors)
            meteor->Delete();
    }

    void CleanUpEncounter()
    {
        RemoveMeteorCovers();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        SetVolcanicFire(false);
        for (uint32 spellId : { SPELL_WINGS_OF_FLAME, SPELL_MOLTEN_FEATHER, SPELL_MOLTEN_FEATHER_BAR, SPELL_BLAZING_POWER_HASTE, SPELL_ALYSRAS_RAZOR, SPELL_IMPRINTED_PLAYER })
            instance->DoRemoveAurasDueToSpellOnPlayers(spellId);
    }

    IntroState _introState;
    uint32 _introTimer;
    uint8 _initiateWaves;
    uint8 _incendiaryClouds;
    uint8 _ignitions;
    bool _attackAfterLanding;
    bool _maneuvering;
    float _swoopAngle = 0.0f;
};

// Majordomo Staghelm welcomes the raid and sacrifices the captive druids before Alysrazor attacks for the first time
struct npc_alysrazor_majordomo_staghelm : public NullCreatureAI
{
    npc_alysrazor_majordomo_staghelm(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        NullCreatureAI::JustAppeared();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_START_INTRO)
            return;

        me->SetFacingTo(me->GetAngle(&ArenaCenter));
        Talk(SAY_STAGHELM_VISITORS);
        _events.ScheduleEvent(EVENT_STAGHELM_ROOTS, 4800ms);
        _events.ScheduleEvent(EVENT_STAGHELM_TALK_ALYSRA, 9600ms);
        _events.ScheduleEvent(EVENT_STAGHELM_SACRIFICE, 19600ms);
        _events.ScheduleEvent(EVENT_STAGHELM_TALK_FAREWELL, 25400ms);
        _events.ScheduleEvent(EVENT_STAGHELM_LEAVE, 28600ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_STAGHELM_ROOTS:
                    // Moves the raid into the arena
                    DoCastAOE(SPELL_SMOLDERING_ROOTS);
                    break;
                case EVENT_STAGHELM_TALK_ALYSRA:
                    Talk(SAY_STAGHELM_ALYSRA);
                    break;
                case EVENT_STAGHELM_SACRIFICE:
                    DoCastSelf(SPELL_SACRIFICE_TO_THE_FLAME, true);
                    break;
                case EVENT_STAGHELM_TALK_FAREWELL:
                    Talk(SAY_STAGHELM_FAREWELL);
                    break;
                case EVENT_STAGHELM_LEAVE:
                {
                    DoCastSelf(SPELL_FANDRAL_TRANSFORM, true);
                    me->SetDisableGravity(true);
                    me->GetMotionMaster()->MovePoint(0, StaghelmDestination, false, 20.0f);

                    std::list<Creature*> druids;
                    GetCreatureListWithEntryInGrid(druids, me, NPC_CAPTIVE_DRUID_OF_THE_TALON, 100.0f);
                    for (Creature* druid : druids)
                        druid->DespawnOrUnsummon(8s, 604800s);
                    me->DespawnOrUnsummon(8s, 604800s);

                    if (Creature* alysrazor = _instance->GetCreature(DATA_ALYSRAZOR))
                        if (alysrazor->IsAIEnabled())
                            alysrazor->AI()->DoAction(ACTION_ATTACK_RAID);
                    break;
                }
                default:
                    break;
            }
        }
    }

private:
    InstanceScript* _instance;
    EventMap _events;
};

// Base for the druids of the Blazing Talon which are arriving in the air
struct npc_alysrazor_blazing_talon : public ScriptedAI
{
    npc_alysrazor_blazing_talon(Creature* creature) : ScriptedAI(creature), instance(creature->GetInstanceScript()), _landed(false) { }

    virtual void Landed() = 0;
    virtual void HandleEvent(uint32 eventId) = 0;

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == DATA_LANDING_TEXT)
            _landingText = uint8(value);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_LANDING)
            return;

        _landed = true;
        me->SetDisableGravity(false);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
        me->SetReactState(REACT_AGGRESSIVE);
        DoZoneInCombat();
        if (_landingText)
            Talk(*_landingText);
        Landed();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_landed || !UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            HandleEvent(eventId);
            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

protected:
    void FlyTo(Position const& position)
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        me->GetMotionMaster()->MovePoint(POINT_LANDING, position);
    }

    InstanceScript* instance;
    EventMap events;

private:
    bool _landed;
    Optional<uint8> _landingText;
};

struct npc_alysrazor_blazing_talon_initiate : public npc_alysrazor_blazing_talon
{
    npc_alysrazor_blazing_talon_initiate(Creature* creature) : npc_alysrazor_blazing_talon(creature) { }

    void JustAppeared() override
    {
        FlyTo(me->GetEntry() == NPC_BLAZING_TALON_INITIATE_EAST ? InitiateEastLanding : InitiateWestLanding);
    }

    void Landed() override
    {
        // The initiates are casters and do not follow their targets
        SetCombatMovement(false);
        events.ScheduleEvent(EVENT_FIEROBLAST_INITIATE, 1s);
        events.ScheduleEvent(EVENT_BRUSHFIRE, 6s, 10s);
        if (IsHeroic())
            events.ScheduleEvent(EVENT_BLAZING_SHIELD, 1s);
    }

    void JustSummoned(Creature* summon) override
    {
        // Transfer the fire to Alysrazor so that it despawns with the end of the encounter
        if (Creature* alysrazor = instance->GetCreature(DATA_ALYSRAZOR))
            if (alysrazor->IsAIEnabled())
                alysrazor->AI()->JustSummoned(summon);
    }

    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_FIEROBLAST_INITIATE:
                DoCastVictim(SPELL_FIEROBLAST);
                events.Repeat(500ms);
                break;
            case EVENT_BRUSHFIRE:
                // There are no new fires until the end of the Firestorm
                if (me->HasAura(SPELL_BLAZING_SHIELD))
                {
                    events.Repeat(1s);
                    break;
                }
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                {
                    me->SetFacingToObject(target);
                    DoCast(target, SPELL_BRUSHFIRE);
                }
                events.Repeat(12s, 16s);
                break;
            case EVENT_BLAZING_SHIELD:
                // Protects the initiates against the Firestorm of Alysrazor
                if (Creature* alysrazor = instance->GetCreature(DATA_ALYSRAZOR))
                    if (alysrazor->FindCurrentSpellBySpellId(SPELL_FIRESTORM_HEROIC) && !me->HasAura(SPELL_BLAZING_SHIELD))
                        DoCastSelf(SPELL_BLAZING_SHIELD, true);
                events.Repeat(1s);
                break;
            default:
                break;
        }
    }
};

struct npc_alysrazor_blazing_talon_clawshaper : public npc_alysrazor_blazing_talon
{
    npc_alysrazor_blazing_talon_clawshaper(Creature* creature) : npc_alysrazor_blazing_talon(creature) { }

    void JustAppeared() override
    {
        FlyTo(GetArenaPosition(me, 15.0f, ArenaCenter.GetAngle(me)));
    }

    void Landed() override
    {
        DoCastSelf(SPELL_BLAZING_TALON_TRANSFORM, true);
        events.ScheduleEvent(EVENT_IGNITION, 1s);
    }

    void HandleEvent(uint32 eventId) override
    {
        if (eventId != EVENT_IGNITION)
            return;

        // The clawshapers are fueling Alysrazor until she reaches her full power
        if (Creature* alysrazor = instance->GetCreature(DATA_ALYSRAZOR))
            if (alysrazor->HasAura(SPELL_BURNOUT))
                DoCast(alysrazor, SPELL_IGNITION);
        events.Repeat(8s);
    }
};

struct npc_alysrazor_blazing_broodmother : public NullCreatureAI
{
    npc_alysrazor_blazing_broodmother(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->SetDisableGravity(true);
        me->GetMotionMaster()->MovePoint(POINT_DROP_EGG, me->GetEntry() == NPC_BLAZING_BROODMOTHER_1 ? MoltenEggPosition1 : MoltenEggPosition2);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_DROP_EGG)
            return;

        me->m_Events.AddEventAtOffset([this]()
        {
            if (Creature* alysrazor = _instance->GetCreature(DATA_ALYSRAZOR))
            {
                Position position = me->GetPosition();
                me->UpdateGroundPositionZ(position.GetPositionX(), position.GetPositionY(), position.m_positionZ);
                alysrazor->SummonCreature(me->GetEntry() == NPC_BLAZING_BROODMOTHER_1 ? NPC_MOLTEN_EGG_1 : NPC_MOLTEN_EGG_2, position, TEMPSUMMON_MANUAL_DESPAWN);
            }
            me->GetMotionMaster()->MovePoint(0, me->GetEntry() == NPC_BLAZING_BROODMOTHER_1 ? BroodmotherSpawn1 : BroodmotherSpawn2);
            me->DespawnOrUnsummon(8s);
        }, 500ms);
    }

private:
    InstanceScript* _instance;
};

struct npc_alysrazor_molten_egg : public NullCreatureAI
{
    npc_alysrazor_molten_egg(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->m_Events.AddEventAtOffset([this]()
        {
            Creature* alysrazor = _instance->GetCreature(DATA_ALYSRAZOR);
            if (!alysrazor || !alysrazor->IsAlive() || !alysrazor->IsEngaged() || !alysrazor->IsAIEnabled())
                return;

            if (me->GetEntry() == NPC_MOLTEN_EGG_1)
                alysrazor->AI()->Talk(SAY_ANNOUNCE_EGGS);
            if (_instance->GetData(DATA_DELEGATION_ACTIVE))
                DoCastSelf(SPELL_CREATE_PYRESHELL_FRAGMENT, true);
            alysrazor->SummonCreature(me->GetEntry() == NPC_MOLTEN_EGG_1 ? NPC_VORACIOUS_HATCHLING_1 : NPC_VORACIOUS_HATCHLING_2, me->GetPosition(),
                TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS);
            me->DespawnOrUnsummon(1s);
        }, 12s);
    }

private:
    InstanceScript* _instance;
};

struct npc_alysrazor_voracious_hatchling : public ScriptedAI
{
    npc_alysrazor_voracious_hatchling(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        // The hatchlings are weak against the attacks of the player they have imprinted on
        me->ModifyAuraState(AuraStateType(IMPRINTED_AURA_STATE), true);
        DoCastSelf(SPELL_SATIATED, true);
        _events.ScheduleEvent(EVENT_IMPRINT, 1ms);
        _events.ScheduleEvent(EVENT_CHECK_HUNGER, 1s);
        _events.ScheduleEvent(EVENT_GUSHING_WOUND, 8s, 12s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        if (Player* player = ObjectAccessor::GetPlayer(*me, _imprintedPlayerGUID))
            player->RemoveAurasDueToSpell(SPELL_IMPRINTED_PLAYER, me->GetGUID());
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_IMPRINT:
                    Imprint();
                    _events.Repeat(2s);
                    break;
                case EVENT_CHECK_HUNGER:
                    CheckHunger();
                    _events.Repeat(1s);
                    break;
                case EVENT_GUSHING_WOUND:
                    DoCastVictim(me->GetEntry() == NPC_VORACIOUS_HATCHLING_1 ? SPELL_GUSHING_WOUND_1 : SPELL_GUSHING_WOUND_2);
                    _events.Repeat(20s, 25s);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    // Hatchlings are attacking the closest player at the time of their birth until he dies
    void Imprint()
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _imprintedPlayerGUID);
        if (player && player->IsAlive())
            return;

        player = nullptr;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* candidate = ref.GetSource())
                if (candidate->IsAlive() && !candidate->IsGameMaster() && !candidate->HasAura(SPELL_IMPRINTED_PLAYER))
                    if (!player || me->GetExactDistSq(candidate) < me->GetExactDistSq(player))
                        player = candidate;

        me->RemoveAurasDueToSpell(SPELL_IMPRINTED_HATCHLING);
        if (!player)
            return;

        _imprintedPlayerGUID = player->GetGUID();
        me->AddAura(SPELL_IMPRINTED_PLAYER, player);
        player->CastSpell(me, SPELL_IMPRINTED_HATCHLING, true);
    }

    void CheckHunger()
    {
        if (me->HasAura(sSpellMgr->GetSpellIdForDifficulty(SPELL_SATIATED, me)))
            return;

        if (Creature* worm = me->FindNearestCreature(NPC_PLUMP_LAVA_WORM, 10.0f))
        {
            worm->DespawnOrUnsummon();
            me->RemoveAurasDueToSpell(SPELL_HUNGRY);
            me->RemoveAurasDueToSpell(SPELL_TANTRUM);
            DoCastSelf(SPELL_SATIATED, true);
        }
        else if (!me->HasAura(SPELL_HUNGRY))
            DoCastSelf(SPELL_HUNGRY, true);
    }

    EventMap _events;
    ObjectGuid _imprintedPlayerGUID;
};

struct npc_alysrazor_plump_lava_worm : public NullCreatureAI
{
    npc_alysrazor_plump_lava_worm(Creature* creature) : NullCreatureAI(creature), _angle(0.0f), _timer(1 * IN_MILLISECONDS) { }

    void JustAppeared() override
    {
        _angle = RandomAngle();
        // The worm keeps its eyes on a target which moves around it in circles
        if (Creature* target = me->SummonCreature(NPC_LAVA_WORM_TARGET, GetTargetPosition(), TEMPSUMMON_TIMED_DESPAWN, 45 * IN_MILLISECONDS))
        {
            _targetGUID = target->GetGUID();
            me->SetFacingToObject(target);
            DoCast(target, SPELL_LAVA_SPEW);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 500;

        _angle = Position::NormalizeOrientation(_angle + 0.2f);
        if (Creature* target = ObjectAccessor::GetCreature(*me, _targetGUID))
            target->NearTeleportTo(GetTargetPosition());
        me->SetFacingTo(_angle);
    }

private:
    Position GetTargetPosition() const
    {
        Position position = me->GetPosition();
        position.m_positionX += 10.0f * std::cos(_angle);
        position.m_positionY += 10.0f * std::sin(_angle);
        return position;
    }

    ObjectGuid _targetGUID;
    float _angle;
    uint32 _timer;
};

struct npc_alysrazor_brushfire : public NullCreatureAI
{
    npc_alysrazor_brushfire(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        DoCastSelf(SPELL_BRUSHFIRE_PERIODIC, true);

        // Moves in a straight line until it reaches the border of the arena
        float const angle = summoner->GetOrientation();
        float distance = 0.0f;
        Position destination = me->GetPosition();
        while (distance < 120.0f)
        {
            Position next = me->GetPosition();
            next.m_positionX += (distance + 5.0f) * std::cos(angle);
            next.m_positionY += (distance + 5.0f) * std::sin(angle);
            if (next.GetExactDist2d(ArenaCenter) > ArenaRadius)
                break;
            distance += 5.0f;
            destination = next;
        }
        me->UpdateGroundPositionZ(destination.m_positionX, destination.m_positionY, destination.m_positionZ);
        me->SetSpeedRate(MOVE_RUN, 0.75f);
        me->GetMotionMaster()->MovePoint(POINT_ARENA_BORDER, destination);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_ARENA_BORDER)
            me->DespawnOrUnsummon(500ms);
    }
};

struct npc_alysrazor_molten_feather : public NullCreatureAI
{
    npc_alysrazor_molten_feather(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        // The feathers are falling down to the ground
        me->SetDisableGravity(false);
        me->GetMotionMaster()->MoveFall();
    }

    void OnSpellClick(Unit* /*clicker*/, bool& result) override
    {
        if (!result)
            return;

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->DespawnOrUnsummon(100ms);
    }
};

struct npc_alysrazor_fiery_tornado : public NullCreatureAI
{
    npc_alysrazor_fiery_tornado(Creature* creature) : NullCreatureAI(creature) { }

    // The tornadoes are moving in circles around the vortex
    void SetData(uint32 /*type*/, uint32 index) override
    {
        me->m_Events.AddEventAtOffset([this, index]()
        {
            me->GetMotionMaster()->MoveCirclePath(ArenaCenter.GetPositionX(), ArenaCenter.GetPositionY(), ArenaCenter.GetPositionZ() + 5.0f,
                25.0f + 13.0f * (index / 2), (index / 2) % 2 == 0, 16, 12.0f);
        }, 3s);
    }
};

struct npc_alysrazor_herald_of_the_burning_end : public NullCreatureAI
{
    npc_alysrazor_herald_of_the_burning_end(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->m_Events.AddEventAtOffset([this]()
        {
            Talk(SAY_ANNOUNCE_CATACLYSM);
            DoCastSelf(SPELL_CATACLYSM);
        }, 2s);
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (spell->Id != SPELL_CATACLYSM || reason != SPELL_FINISHED_SUCCESSFUL_CAST)
            return;

        Talk(SAY_CATACLYSM);
        if (Creature* alysrazor = _instance->GetCreature(DATA_ALYSRAZOR))
            alysrazor->SummonCreature(NPC_MOLTEN_METEOR, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 60 * IN_MILLISECONDS);
        me->m_Events.AddEventAtOffset([this]() { me->KillSelf(); }, 100ms);
    }

private:
    InstanceScript* _instance;
};

struct npc_alysrazor_molten_meteor : public NullCreatureAI
{
    npc_alysrazor_molten_meteor(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()), _angle(0.0f), _destroyed(false) { }

    void JustAppeared() override
    {
        // Starts to roll in one of eight directions
        _angle = urand(0, 7) * float(M_PI_4);
        me->SetReactState(REACT_PASSIVE);
        me->m_Events.AddEventAtOffset([this]()
        {
            if (_destroyed)
                return;
            DoCastSelf(SPELL_MOLTEN_METEOR_PERIODIC, true);
            me->SetSpeedRate(MOVE_RUN, 0.75f);
            float distance = 0.0f;
            Position destination = me->GetPosition();
            while (destination.GetExactDist2d(ArenaCenter) < ArenaRadius && distance < 130.0f)
            {
                distance += 2.0f;
                destination = me->GetPosition();
                destination.m_positionX += distance * std::cos(_angle);
                destination.m_positionY += distance * std::sin(_angle);
            }
            me->UpdateGroundPositionZ(destination.m_positionX, destination.m_positionY, destination.m_positionZ);
            me->GetMotionMaster()->MovePoint(POINT_ARENA_BORDER, destination);
        }, 3s);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_ARENA_BORDER || _destroyed)
            return;

        // Splits into three boulders which are rolling back
        me->m_Events.AddEventAtOffset([this]()
        {
            Creature* alysrazor = _instance->GetCreature(DATA_ALYSRAZOR);
            if (alysrazor && alysrazor->IsEngaged() && !_destroyed)
            {
                float angle = _angle + float(M_PI) - 0.5f;
                for (uint32 entry : { NPC_MOLTEN_BOULDER_1, NPC_MOLTEN_BOULDER_2, NPC_MOLTEN_BOULDER_3 })
                {
                    Position position = me->GetPosition();
                    position.SetOrientation(Position::NormalizeOrientation(angle));
                    alysrazor->SummonCreature(entry, position, TEMPSUMMON_TIMED_DESPAWN, 25 * IN_MILLISECONDS);
                    angle += 0.5f;
                }
            }
            me->DespawnOrUnsummon();
        }, 1ms);
    }

    // A destroyed meteor stays on its place and protects the raid from the Firestorm
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_destroyed)
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth())
            return;

        damage = me->GetHealth() - 1;
        _destroyed = true;
        me->m_Events.AddEventAtOffset([this]()
        {
            if (Creature* alysrazor = _instance->GetCreature(DATA_ALYSRAZOR))
                alysrazor->SummonCreature(NPC_MOLTEN_METEOR_COVER, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 90 * IN_MILLISECONDS);
            me->DespawnOrUnsummon();
        }, 1ms);
    }

private:
    InstanceScript* _instance;
    float _angle;
    bool _destroyed;
};

struct npc_alysrazor_molten_meteor_cover : public NullCreatureAI
{
    npc_alysrazor_molten_meteor_cover(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->SummonGameObject(GO_MOLTEN_METEOR, me->GetPosition(), QuaternionData(), 90);
    }
};

struct npc_alysrazor_molten_boulder : public NullCreatureAI
{
    npc_alysrazor_molten_boulder(Creature* creature) : NullCreatureAI(creature), _timer(200) { }

    void JustAppeared() override
    {
        Position destination = me->GetPosition();
        destination.m_positionX += 90.0f * std::cos(me->GetOrientation());
        destination.m_positionY += 90.0f * std::sin(me->GetOrientation());
        me->UpdateGroundPositionZ(destination.m_positionX, destination.m_positionY, destination.m_positionZ);
        me->GetMotionMaster()->MovePoint(POINT_ARENA_BORDER, destination);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_ARENA_BORDER)
            me->DespawnOrUnsummon(1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 200;
        DoCastAOE(SPELL_MOLTEN_BOULDER, true);
    }

private:
    uint32 _timer;
};

inline uint32 GetMoltenFeatherClassSpell(uint8 playerClass)
{
    switch (playerClass)
    {
        case CLASS_MAGE: return 98761;
        case CLASS_WARRIOR: return 98762;
        case CLASS_WARLOCK: return 98764;
        case CLASS_PRIEST: return 98765;
        case CLASS_DRUID: return 98766;
        case CLASS_ROGUE: return 98767;
        case CLASS_HUNTER: return 98768;
        case CLASS_PALADIN: return 98769;
        case CLASS_SHAMAN: return 98770;
        case CLASS_DEATH_KNIGHT: return 98771;
        default: return 0;
    }
}

inline void RemoveMoltenFeathers(Unit* target)
{
    target->RemoveAurasDueToSpell(SPELL_MOLTEN_FEATHER);
    if (uint32 spellId = GetMoltenFeatherClassSpell(target->getClass()))
        target->RemoveAurasDueToSpell(spellId);
    target->SetPower(POWER_ALTERNATE_POWER, 0);
}

// 100071, 100074 - Molten Barrage
class spell_alysrazor_molten_barrage : public AuraScript
{
    bool Validate(SpellInfo const* spell) override
    {
        return ValidateSpellInfo({ spell->Effects[EFFECT_0].TriggerSpell });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        // The missile is aimed at the channel target of its caster, so it has to be casted by the monstrosity instead of the barrage itself
        PreventDefaultAction();
        if (Unit* caster = GetCaster())
            caster->CastSpell(GetTarget(), GetSpellInfo()->Effects[EFFECT_0].TriggerSpell, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_alysrazor_molten_barrage::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 97128 - Molten Feather
class spell_alysrazor_molten_feather : public SpellScript
{
    bool Validate(SpellInfo const* /*spell*/) override
    {
        return ValidateSpellInfo({ SPELL_WINGS_OF_FLAME });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        // All spells can be casted while moving
        Unit* target = GetHitUnit();
        if (uint32 spellId = GetMoltenFeatherClassSpell(target->getClass()))
            target->CastSpell(target, spellId, true);
    }

    void HandleWings()
    {
        Unit* caster = GetCaster();
        if (Aura const* aura = caster->GetAura(GetSpellInfo()->Id))
            if (aura->GetStackAmount() >= 3)
                caster->CastSpell(caster, SPELL_WINGS_OF_FLAME, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_alysrazor_molten_feather::HandleScript, EFFECT_2, SPELL_EFFECT_SCRIPT_EFFECT);
        AfterCast.Register(&spell_alysrazor_molten_feather::HandleWings);
    }
};

// 98619 - Wings of Flame
class spell_alysrazor_wings_of_flame : public AuraScript
{
    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        RemoveMoltenFeathers(GetTarget());
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_alysrazor_wings_of_flame::AfterRemove, EFFECT_0, SPELL_AURA_FLY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 99933 - Molten Feather Aura Multi-Cancel
class spell_alysrazor_cancel_molten_feathers : public SpellScript
{
    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        RemoveMoltenFeathers(GetHitUnit());
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_alysrazor_cancel_molten_feathers::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 99461 - Blazing Power
class spell_alysrazor_blazing_power : public AuraScript
{
    bool Validate(SpellInfo const* /*spell*/) override
    {
        return ValidateSpellInfo({ SPELL_WINGS_OF_FLAME, SPELL_ALYSRAS_RAZOR });
    }

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (Aura* wings = target->GetAura(SPELL_WINGS_OF_FLAME))
            wings->RefreshDuration();

        if (GetStackAmount() >= GetSpellInfo()->StackAmount)
            target->CastSpell(target, SPELL_ALYSRAS_RAZOR, true);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_alysrazor_blazing_power::AfterApply, EFFECT_0, SPELL_AURA_MELEE_SLOW, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

// 99308, 100024 - Gushing Wound
class spell_alysrazor_gushing_wound : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        if (GetTarget()->HealthBelowPct(50))
        {
            PreventDefaultAction();
            Remove();
        }
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_alysrazor_gushing_wound::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DAMAGE);
    }
};

// 98885, 100715, 100716, 100717 - Brushfire
// 99336, 100725, 100726, 100727 - Lava Spew
// 99427, 100729, 100730, 100731 - Incendiary Cloud
// 99816, 100733, 100734, 100735 - Fiery Tornado
class spell_alysrazor_avoidable_attack : public SpellScript
{
    void HandleHit()
    {
        Unit* caster = GetCaster();
        if (!caster || !GetHitPlayer())
            return;

        InstanceScript* instance = caster->GetInstanceScript();
        if (!instance)
            return;

        switch (caster->GetEntry())
        {
            case NPC_FIERY_TORNADO:
                instance->DoUpdateWorldState(WORLD_STATE_ID_HIT_BY_FIERY_TORNADO, 1);
                break;
            case NPC_BRUSHFIRE:
                instance->DoUpdateWorldState(WORLD_STATE_ID_HIT_BY_BRUSHFIRE, 1);
                break;
            case NPC_PLUMP_LAVA_WORM:
                instance->DoUpdateWorldState(WORLD_STATE_ID_HIT_BY_LAVA_SPEW, 1);
                break;
            case NPC_INCENDIARY_CLOUD:
                instance->DoUpdateWorldState(WORLD_STATE_ID_HIT_BY_INCENDIARY_CLOUD, 1);
                break;
            default:
                break;
        }
    }

    void Register() override
    {
        AfterHit.Register(&spell_alysrazor_avoidable_attack::HandleHit);
    }
};

// 100640 - Harsh Winds
class spell_alysrazor_harsh_winds : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target)
        {
            float const distance = target->GetExactDist2d(ArenaCenter);
            return distance < HarshWindsDistance || distance > 200.0f;
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_alysrazor_harsh_winds::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// 100745 - Firestorm
class spell_alysrazor_firestorm : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        std::list<Creature*> meteors;
        GetCreatureListWithEntryInGrid(meteors, GetCaster(), NPC_MOLTEN_METEOR_COVER, 150.0f);
        targets.remove_if([&](WorldObject const* target)
        {
            return std::any_of(meteors.begin(), meteors.end(), [&](Creature const* meteor) { return meteor->IsInBetween(GetCaster(), target, 5.0f); });
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_alysrazor_firestorm::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};
}

void AddSC_boss_alysrazor()
{
    using namespace Firelands;
    using namespace Firelands::Alysrazor;
    new npc_harbinger_of_flame();
    new npc_blazing_monstrosity();
    new npc_molten_barrage();
    new npc_egg_pile();
    new spell_alysrazor_cosmetic_egg_xplosion();
    new spell_alysrazor_turn_monstrosity();
    new spell_alysrazor_aggro_closest();
    new spell_alysrazor_fieroblast();
    RegisterFirelandsCreatureAI(boss_alysrazor);
    RegisterFirelandsCreatureAI(npc_alysrazor_majordomo_staghelm);
    RegisterFirelandsCreatureAI(npc_alysrazor_blazing_talon_initiate);
    RegisterFirelandsCreatureAI(npc_alysrazor_blazing_talon_clawshaper);
    RegisterFirelandsCreatureAI(npc_alysrazor_blazing_broodmother);
    RegisterFirelandsCreatureAI(npc_alysrazor_molten_egg);
    RegisterFirelandsCreatureAI(npc_alysrazor_voracious_hatchling);
    RegisterFirelandsCreatureAI(npc_alysrazor_plump_lava_worm);
    RegisterFirelandsCreatureAI(npc_alysrazor_brushfire);
    RegisterFirelandsCreatureAI(npc_alysrazor_molten_feather);
    RegisterFirelandsCreatureAI(npc_alysrazor_fiery_tornado);
    RegisterFirelandsCreatureAI(npc_alysrazor_herald_of_the_burning_end);
    RegisterFirelandsCreatureAI(npc_alysrazor_molten_meteor);
    RegisterFirelandsCreatureAI(npc_alysrazor_molten_meteor_cover);
    RegisterFirelandsCreatureAI(npc_alysrazor_molten_boulder);
    RegisterSpellScript(spell_alysrazor_molten_barrage);
    RegisterSpellScript(spell_alysrazor_molten_feather);
    RegisterSpellScript(spell_alysrazor_wings_of_flame);
    RegisterSpellScript(spell_alysrazor_cancel_molten_feathers);
    RegisterSpellScript(spell_alysrazor_blazing_power);
    RegisterSpellScript(spell_alysrazor_gushing_wound);
    RegisterSpellScript(spell_alysrazor_avoidable_attack);
    RegisterSpellScript(spell_alysrazor_harsh_winds);
    RegisterSpellScript(spell_alysrazor_firestorm);
}
