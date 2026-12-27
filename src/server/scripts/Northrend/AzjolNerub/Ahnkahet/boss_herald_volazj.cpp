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
#include "ahnkahet.h"
#include "InstanceScript.h"
#include "Map.h"
#include "ObjectAccessor.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "TemporarySummon.h"

namespace Ankahet::HeraldVolazj
{
enum Spells
{
    SPELL_INSANITY                                = 57496, //Dummy
    INSANITY_VISUAL                               = 57561,
    SPELL_INSANITY_TARGET                         = 57508,
    SPELL_MIND_FLAY                               = 57941,
    SPELL_SHADOW_BOLT_VOLLEY                      = 57942,
    SPELL_SHIVER                                  = 57949,
    SPELL_CLONE_PLAYER                            = 57507, //cast on player during insanity
    SPELL_INSANITY_PHASING_1                      = 57508,
    SPELL_INSANITY_PHASING_2                      = 57509,
    SPELL_INSANITY_PHASING_3                      = 57510,
    SPELL_INSANITY_PHASING_4                      = 57511,
    SPELL_INSANITY_PHASING_5                      = 57512
};

enum VisageSpells
{
    SPELL_VISAGE_SHOOT                            = 57589,
    SPELL_VISAGE_PLAGUE_STRIKE                    = 57599,
    SPELL_VISAGE_FIREBALL                         = 57628,
    SPELL_VISAGE_FROST_NOVA                       = 57629,
    SPELL_VISAGE_DISENGAGE                        = 57635,
    SPELL_VISAGE_SINISTER_STRIKE                  = 57640,
    SPELL_VISAGE_EVISCERATE                       = 57641,
    SPELL_VISAGE_SHADOW_BOLT                      = 57644,
    SPELL_VISAGE_CORRUPTION                       = 57645,
    SPELL_VISAGE_MOONFIRE                         = 57647,
    SPELL_VISAGE_WRATH                            = 57648,
    SPELL_VISAGE_NOURISH                          = 57765,
    SPELL_VISAGE_FLASH_OF_LIGHT                   = 57766,
    SPELL_VISAGE_RENEW                            = 57777,
    SPELL_VISAGE_SHADOW_WORD_PAIN                 = 57778,
    SPELL_VISAGE_MIND_FLAY                        = 57779,
    SPELL_VISAGE_LIGHTNING_BOLT                   = 57781,
    SPELL_VISAGE_EARTH_SHOCK                      = 57783,
    SPELL_VISAGE_HEALING_WAVE                     = 57785,
    SPELL_VISAGE_MORTAL_STRIKE                    = 57789,
    SPELL_VISAGE_CONSECRATION                     = 57798,
    SPELL_VISAGE_AVENGERS_SHIELD                  = 57799,
    SPELL_VISAGE_SUNDER_ARMOR                     = 57807,
    SPELL_VISAGE_FROSTBOLT                        = 57825,
    SPELL_VISAGE_THUNDER_CLAP                     = 57832
};

enum VisageData
{
    DATA_VISAGE_CLASS                             = 1
};

enum Yells
{
    SAY_AGGRO       = 0,
    SAY_SLAY_1      = 1,
    SAY_SLAY_2      = 2,
    SAY_SLAY_3      = 3,
    SAY_DEATH       = 4,
    SAY_PHASE       = 5,

    // each yell is followed by a whisper with its meaning
    WHISPER_OFFSET  = 6
};

enum Achievements
{
    ACHIEV_QUICK_DEMISE_START_EVENT               = 20382,
};

class boss_volazj : public CreatureScript
{
public:
    boss_volazj() : CreatureScript("boss_volazj") { }

    struct boss_volazjAI : public ScriptedAI
    {
        boss_volazjAI(Creature* creature) : ScriptedAI(creature), Summons(me)
        {
            Initialize();
            instance = creature->GetInstanceScript();
        }

        void Initialize()
        {
            uiMindFlayTimer = 8 * IN_MILLISECONDS;
            uiShadowBoltVolleyTimer = 5 * IN_MILLISECONDS;
            uiShiverTimer = 15 * IN_MILLISECONDS;
            // Used for Insanity handling
            insanityHandled = 0;
        }

        InstanceScript* instance;

        uint32 uiMindFlayTimer;
        uint32 uiShadowBoltVolleyTimer;
        uint32 uiShiverTimer;
        uint32 insanityHandled;
        SummonList Summons;

        void YellAndWhisper(uint8 group)
        {
            Talk(group);
            for (MapReference const& ref : me->GetMap()->GetPlayers())
                Talk(group + WHISPER_OFFSET, ref.GetSource());
        }

        // returns the percentage of health after taking the given damage.
        uint32 GetHealthPct(uint32 damage)
        {
            if (damage > me->GetHealth())
                return 0;
            return 100*(me->GetHealth()-damage)/me->GetMaxHealth();
        }

        void DamageTaken(Unit* /*pAttacker*/, uint32 &damage) override
        {
            if (me->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE))
                damage = 0;

            if ((GetHealthPct(0) >= 66 && GetHealthPct(damage) < 66)||
                (GetHealthPct(0) >= 33 && GetHealthPct(damage) < 33))
            {
                me->InterruptNonMeleeSpells(false);
                DoCast(me, SPELL_INSANITY, false);
            }
        }

        void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
        {
            if (spell->Id == SPELL_INSANITY)
            {
                // Not good target or too many players
                if (target->GetTypeId() != TYPEID_PLAYER || insanityHandled > 4)
                    return;
                // First target - start channel visual and set self as unnattackable
                if (!insanityHandled)
                {
                    YellAndWhisper(SAY_PHASE);
                    // Channel visual
                    DoCast(me, INSANITY_VISUAL, true);
                    // Unattackable
                    me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                    me->SetControlled(true, UNIT_STATE_STUNNED);
                }

                // phase the player
                target->CastSpell(target, SPELL_INSANITY_TARGET + insanityHandled, true);

                SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(SPELL_INSANITY_TARGET + insanityHandled);
                if (!spellInfo)
                    return;

                // summon twisted party members for this target
                Map::PlayerList const& players = me->GetMap()->GetPlayers();
                for (Map::PlayerList::const_iterator i = players.begin(); i != players.end(); ++i)
                {
                    Player* player = i->GetSource();
                    if (!player || !player->IsAlive())
                        continue;
                    // Summon clone
                    if (Unit* summon = me->SummonCreature(NPC_TWISTED_VISAGE, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), me->GetOrientation(), TEMPSUMMON_CORPSE_DESPAWN, 0))
                    {
                        // clone
                        player->CastSpell(summon, SPELL_CLONE_PLAYER, true);
                        // phase the summon, it must not keep the phases inherited from the boss
                        PhasingHandler::ResetPhaseShift(summon);
                        PhasingHandler::AddPhase(summon, spellInfo->Effects[EFFECT_0].MiscValueB, true);
                        // the visages attack at once and do not wait for the player to move
                        if (Creature* visage = summon->ToCreature())
                        {
                            visage->AI()->SetData(DATA_VISAGE_CLASS, player->getClass());
                            visage->AI()->AttackStart(target->ToUnit());
                        }
                    }
                }
                ++insanityHandled;
            }
        }

        void ResetPlayersPhase()
        {
            Map::PlayerList const& players = me->GetMap()->GetPlayers();
            for (Map::PlayerList::const_iterator i = players.begin(); i != players.end(); ++i)
            {
                Player* player = i->GetSource();
                for (uint32 index = 0; index <= 4; ++index)
                    player->RemoveAurasDueToSpell(SPELL_INSANITY_TARGET + index);
            }
        }

        void Reset() override
        {
            Initialize();

            instance->SetBossState(DATA_HERALD_VOLAZJ, NOT_STARTED);

            // Visible for all players in insanity
            for (uint32 i = 173; i <= 177; ++i)
                PhasingHandler::AddPhase(me, i, false);
            PhasingHandler::AddPhase(me, 169, true);

            ResetPlayersPhase();

            // Cleanup
            Summons.DespawnAll();
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->SetControlled(false, UNIT_STATE_STUNNED);
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            YellAndWhisper(SAY_AGGRO);

            instance->SetBossState(DATA_HERALD_VOLAZJ, IN_PROGRESS);
            instance->TriggerGameEvent(ACHIEV_QUICK_DEMISE_START_EVENT);
        }

        void JustSummoned(Creature* summon) override
        {
            Summons.Summon(summon);
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            uint32 nextPhase = 0;
            Summons.Despawn(summon);

            // Check if all summons in this phase killed
            for (SummonList::const_iterator iter = Summons.begin(); iter != Summons.end(); ++iter)
            {
                if (Creature* visage = ObjectAccessor::GetCreature(*me, *iter))
                {
                    // Not all are dead
                    if (visage->IsInPhase(summon))
                        return;
                    else
                    {
                        nextPhase = visage->GetPhaseShift().GetPhases().begin()->Id;
                        break;
                    }
                }
            }

            // Roll Insanity
            Map::PlayerList const& PlayerList = me->GetMap()->GetPlayers();
            if (!PlayerList.isEmpty())
            {
                for (Map::PlayerList::const_iterator i = PlayerList.begin(); i != PlayerList.end(); ++i)
                {
                    if (Player* player = i->GetSource())
                    {
                        for (uint32 index = 0; index <= 4; ++index)
                            player->RemoveAurasDueToSpell(SPELL_INSANITY_TARGET + index);
                        if (nextPhase)
                            player->CastSpell(player, SPELL_INSANITY_TARGET + nextPhase - 173, true);
                    }
                }
            }
        }

        void UpdateAI(uint32 diff) override
        {
            //Return since we have no target
            if (!UpdateVictim())
                return;

            if (insanityHandled)
            {
                if (!Summons.empty())
                    return;

                insanityHandled = 0;
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                me->SetControlled(false, UNIT_STATE_STUNNED);
                me->RemoveAurasDueToSpell(INSANITY_VISUAL);
            }

            if (uiMindFlayTimer <= diff)
            {
                DoCastVictim(SPELL_MIND_FLAY);
                uiMindFlayTimer = 20*IN_MILLISECONDS;
            } else uiMindFlayTimer -= diff;

            if (uiShadowBoltVolleyTimer <= diff)
            {
                DoCastVictim(SPELL_SHADOW_BOLT_VOLLEY);
                uiShadowBoltVolleyTimer = 5*IN_MILLISECONDS;
            } else uiShadowBoltVolleyTimer -= diff;

            if (uiShiverTimer <= diff)
            {
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                    DoCast(target, SPELL_SHIVER);
                uiShiverTimer = 15*IN_MILLISECONDS;
            } else uiShiverTimer -= diff;

            DoMeleeAttackIfReady();
        }

        void JustDied(Unit* /*killer*/) override
        {
            // both lines were heard at his death
            YellAndWhisper(urand(SAY_SLAY_3, SAY_DEATH));

            instance->SetBossState(DATA_HERALD_VOLAZJ, DONE);

            Summons.DespawnAll();
            ResetPlayersPhase();
        }

        void KilledUnit(Unit* who) override
        {
            if (who->GetTypeId() == TYPEID_PLAYER)
                YellAndWhisper(urand(SAY_SLAY_1, SAY_SLAY_3));
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetAhnKahetAI<boss_volazjAI>(creature);
    }
};

enum class VisageTarget : uint8
{
    Victim,
    Self,
    InjuredVisage
};

struct VisageAbility
{
    uint8 Class;
    uint32 SpellId;
    VisageTarget Target;
    Seconds Cooldown;
};

// The client has a set of weak class spells for the copies. Which class uses which spell follows from the spell itself, the timers are estimates
VisageAbility const VisageAbilities[] =
{
    { CLASS_WARRIOR,        SPELL_VISAGE_MORTAL_STRIKE,     VisageTarget::Victim,           8s  },
    { CLASS_WARRIOR,        SPELL_VISAGE_SUNDER_ARMOR,      VisageTarget::Victim,           6s  },
    { CLASS_WARRIOR,        SPELL_VISAGE_THUNDER_CLAP,      VisageTarget::Self,             12s },
    { CLASS_PALADIN,        SPELL_VISAGE_CONSECRATION,      VisageTarget::Self,             12s },
    { CLASS_PALADIN,        SPELL_VISAGE_AVENGERS_SHIELD,   VisageTarget::Victim,           15s },
    { CLASS_PALADIN,        SPELL_VISAGE_FLASH_OF_LIGHT,    VisageTarget::InjuredVisage,    10s },
    { CLASS_HUNTER,         SPELL_VISAGE_SHOOT,             VisageTarget::Victim,           3s  },
    { CLASS_HUNTER,         SPELL_VISAGE_DISENGAGE,         VisageTarget::Victim,           15s },
    { CLASS_ROGUE,          SPELL_VISAGE_SINISTER_STRIKE,   VisageTarget::Victim,           5s  },
    { CLASS_ROGUE,          SPELL_VISAGE_EVISCERATE,        VisageTarget::Victim,           12s },
    { CLASS_PRIEST,         SPELL_VISAGE_SHADOW_WORD_PAIN,  VisageTarget::Victim,           18s },
    { CLASS_PRIEST,         SPELL_VISAGE_MIND_FLAY,         VisageTarget::Victim,           8s  },
    { CLASS_PRIEST,         SPELL_VISAGE_RENEW,             VisageTarget::InjuredVisage,    15s },
    { CLASS_DEATH_KNIGHT,   SPELL_VISAGE_PLAGUE_STRIKE,     VisageTarget::Victim,           8s  },
    { CLASS_SHAMAN,         SPELL_VISAGE_LIGHTNING_BOLT,    VisageTarget::Victim,           6s  },
    { CLASS_SHAMAN,         SPELL_VISAGE_EARTH_SHOCK,       VisageTarget::Victim,           10s },
    { CLASS_SHAMAN,         SPELL_VISAGE_HEALING_WAVE,      VisageTarget::InjuredVisage,    12s },
    { CLASS_MAGE,           SPELL_VISAGE_FIREBALL,          VisageTarget::Victim,           6s  },
    { CLASS_MAGE,           SPELL_VISAGE_FROSTBOLT,         VisageTarget::Victim,           10s },
    { CLASS_MAGE,           SPELL_VISAGE_FROST_NOVA,        VisageTarget::Self,             20s },
    { CLASS_WARLOCK,        SPELL_VISAGE_SHADOW_BOLT,       VisageTarget::Victim,           6s  },
    { CLASS_WARLOCK,        SPELL_VISAGE_CORRUPTION,        VisageTarget::Victim,           18s },
    { CLASS_DRUID,          SPELL_VISAGE_WRATH,             VisageTarget::Victim,           5s  },
    { CLASS_DRUID,          SPELL_VISAGE_MOONFIRE,          VisageTarget::Victim,           12s },
    { CLASS_DRUID,          SPELL_VISAGE_NOURISH,           VisageTarget::InjuredVisage,    10s }
};

// 30625 - Twisted Visage
struct npc_twisted_visage : public ScriptedAI
{
    npc_twisted_visage(Creature* creature) : ScriptedAI(creature) { }

    void SetData(uint32 type, uint32 value) override
    {
        if (type != DATA_VISAGE_CLASS)
            return;

        _events.Reset();
        for (uint32 i = 0; i < std::size(VisageAbilities); ++i)
            if (VisageAbilities[i].Class == value)
                _events.ScheduleEvent(i + 1, 1s, VisageAbilities[i].Cooldown);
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
            VisageAbility const& ability = VisageAbilities[eventId - 1];

            Unit* target = nullptr;
            switch (ability.Target)
            {
                case VisageTarget::Self:
                    target = me;
                    break;
                case VisageTarget::Victim:
                    target = me->GetVictim();
                    break;
                case VisageTarget::InjuredVisage:
                    target = DoSelectBelowHpPctFriendlyWithEntry(NPC_TWISTED_VISAGE, 30.0f, 50, false);
                    break;
                default:
                    break;
            }

            // the visages have no mana
            bool const success = target && DoCast(target, ability.SpellId, TRIGGERED_IGNORE_POWER_COST) == SPELL_CAST_OK;
            _events.ScheduleEvent(eventId, success ? ability.Cooldown : 1s);

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};
}

void AddSC_boss_volazj()
{
    using namespace Ankahet;
    using namespace Ankahet::HeraldVolazj;
    new boss_volazj();
    RegisterCreatureAIWithFactory(npc_twisted_visage, GetAhnKahetAI);
}
