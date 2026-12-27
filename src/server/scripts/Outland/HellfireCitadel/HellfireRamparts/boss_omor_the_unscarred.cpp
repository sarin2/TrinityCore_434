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
SDName: Boss_Omar_The_Unscarred
SD%Complete: 90
SDComment: Temporary solution for orbital/shadow whip-ability. Needs more core support before making it more proper.
SDCategory: Hellfire Citadel, Hellfire Ramparts
EndScriptData */

#include "ScriptMgr.h"
#include "hellfire_ramparts.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include <algorithm>

namespace HellfireRamparts::OmorTheUnscarred
{
enum Says
{
    SAY_AGGRO                    = 0,
    SAY_SUMMON                   = 1,
    SAY_CURSE                    = 2,
    SAY_KILL_1                   = 3,
    SAY_DIE                      = 4,
    SAY_WIPE                     = 5,
    EMOTE_DEMONIC_SHIELD         = 6
};

enum Spells
{
    SPELL_ORBITAL_STRIKE         = 30637,
    SPELL_SHADOW_WHIP            = 30638,
    SPELL_TREACHEROUS_AURA       = 30695,
    SPELL_DEMONIC_SHIELD         = 31901,
    SPELL_SHADOW_BOLT            = 30686,
    SPELL_SUMMON_FIENDISH_HOUND  = 30707
};

enum Events
{
    EVENT_SHADOW_BOLT            = 1,
    EVENT_MELEE_SHADOW_BOLT,
    EVENT_SUMMON_HOUND,
    EVENT_ORBITAL_STRIKE,
    EVENT_SHADOW_WHIP,
    EVENT_TREACHEROUS_AURA,
    EVENT_DEMONIC_SHIELD
};

enum Misc
{
    MAX_LIVING_HOUNDS            = 5 // safeguard, no limit is known
};

class boss_omor_the_unscarred : public CreatureScript
{
    public:

        boss_omor_the_unscarred() : CreatureScript("boss_omor_the_unscarred") { }

        struct boss_omor_the_unscarredAI : public BossAI
        {
            boss_omor_the_unscarredAI(Creature* creature) : BossAI(creature, DATA_OMOR_THE_UNSCARRED)
            {
                Initialize();
                SetCombatMovement(false);
            }

            void Initialize()
            {
                _whipTargetGUID.Clear();
                _hasSummoned = false;
                _shieldActive = false;
                _canShootInMelee = true;
            }

            void Reset() override
            {
                Initialize();
                _Reset();
            }

            void JustEngagedWith(Unit* who) override
            {
                BossAI::JustEngagedWith(who);
                Talk(SAY_AGGRO);

                events.ScheduleEvent(EVENT_SHADOW_BOLT, 500);
                events.ScheduleEvent(EVENT_SUMMON_HOUND, 10000);
                events.ScheduleEvent(EVENT_TREACHEROUS_AURA, urand(22000, 25000));
                events.ScheduleEvent(EVENT_ORBITAL_STRIKE, 25000);
            }

            void EnterEvadeMode(EvadeReason why) override
            {
                if (me->IsAlive() && !me->IsInEvadeMode())
                    Talk(SAY_WIPE);

                BossAI::EnterEvadeMode(why);
            }

            void KilledUnit(Unit* /*victim*/) override
            {
                if (rand32() % 2)
                    return;

                Talk(SAY_KILL_1);
            }

            void JustSummoned(Creature* summoned) override
            {
                BossAI::JustSummoned(summoned);

                if (!_hasSummoned)
                {
                    Talk(SAY_SUMMON);
                    _hasSummoned = true;
                }

                if (Unit* random = SelectTarget(SELECT_TARGET_RANDOM, 0))
                    summoned->AI()->AttackStart(random);
            }

            void JustDied(Unit* /*killer*/) override
            {
                Talk(SAY_DIE);
                // The hounds fight on after his death
                summons.clear();
                _JustDied();
            }

            void DamageTaken(Unit* /*attacker*/, uint32& damage) override
            {
                if (!_shieldActive && me->HealthBelowPctDamaged(20, damage))
                {
                    _shieldActive = true;
                    events.ScheduleEvent(EVENT_DEMONIC_SHIELD, 1000);
                }
            }

            void ExecuteEvent(uint32 eventId) override
            {
                switch (eventId)
                {
                    case EVENT_SHADOW_BOLT:
                        // Somebody in front of him is rarely the target of a bolt, the interval of these is an estimate
                        if (me->IsWithinMeleeRange(me->GetVictim()))
                        {
                            if (!_canShootInMelee)
                            {
                                events.ScheduleEvent(EVENT_SHADOW_BOLT, 1000);
                                break;
                            }
                            _canShootInMelee = false;
                            events.ScheduleEvent(EVENT_MELEE_SHADOW_BOLT, urand(20000, 30000));
                        }
                        DoCastVictim(SPELL_SHADOW_BOLT);
                        events.ScheduleEvent(EVENT_SHADOW_BOLT, urand(4000, 6500));
                        break;
                    case EVENT_MELEE_SHADOW_BOLT:
                        _canShootInMelee = true;
                        break;
                    case EVENT_SUMMON_HOUND:
                    {
                        uint32 const hounds = uint32(std::count_if(summons.begin(), summons.end(), [this](ObjectGuid guid)
                        {
                            Creature* hound = ObjectAccessor::GetCreature(*me, guid);
                            return hound && hound->IsAlive();
                        }));
                        if (hounds < MAX_LIVING_HOUNDS)
                            DoCastSelf(SPELL_SUMMON_FIENDISH_HOUND);
                        events.ScheduleEvent(EVENT_SUMMON_HOUND, IsHeroic() ? urand(10000, 12500) : urand(15000, 30000));
                        break;
                    }
                    case EVENT_ORBITAL_STRIKE:
                    {
                        Unit* target = me->IsWithinMeleeRange(me->GetVictim()) ? me->GetVictim() : SelectTarget(SELECT_TARGET_RANDOM, 0);
                        if (!target || target->GetTypeId() != TYPEID_PLAYER)
                        {
                            events.ScheduleEvent(EVENT_ORBITAL_STRIKE, 1000);
                            break;
                        }

                        DoCast(target, SPELL_ORBITAL_STRIKE);
                        _whipTargetGUID = target->GetGUID();
                        // Nothing may delay the whip while the player is in the air
                        events.DelayEvents(2500);
                        events.ScheduleEvent(EVENT_SHADOW_WHIP, 2000);
                        events.ScheduleEvent(EVENT_ORBITAL_STRIKE, urand(16000, 18000));
                        break;
                    }
                    case EVENT_SHADOW_WHIP:
                        // The player is not pulled back when he was not thrown into the air
                        if (Player* target = ObjectAccessor::GetPlayer(*me, _whipTargetGUID))
                            if (target->HasUnitMovementFlag(MOVEMENTFLAG_FALLING_FAR))
                                DoCast(target, SPELL_SHADOW_WHIP);
                        _whipTargetGUID.Clear();
                        break;
                    case EVENT_TREACHEROUS_AURA:
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                        {
                            Talk(SAY_CURSE);
                            DoCast(target, SPELL_TREACHEROUS_AURA);
                        }
                        events.ScheduleEvent(EVENT_TREACHEROUS_AURA, urand(12000, 18000));
                        break;
                    case EVENT_DEMONIC_SHIELD:
                        Talk(EMOTE_DEMONIC_SHIELD);
                        DoCastSelf(SPELL_DEMONIC_SHIELD);
                        events.ScheduleEvent(EVENT_DEMONIC_SHIELD, 15000);
                        break;
                    default:
                        break;
                }
            }

            private:
                ObjectGuid _whipTargetGUID;
                bool _hasSummoned;
                bool _shieldActive;
                bool _canShootInMelee;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetHellfireRampartsAI<boss_omor_the_unscarredAI>(creature);
        }
};
}

void AddSC_boss_omor_the_unscarred()
{
    using namespace HellfireRamparts;
    using namespace HellfireRamparts::OmorTheUnscarred;
    new boss_omor_the_unscarred();
}
