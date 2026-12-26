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
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "zulgurub.h"

namespace ZulGurub::Grilek
{
enum Yells
{
    SAY_AGGRO               = 0,
    SAY_SLAY                = 1,
    SAY_PURSUIT             = 2,
    SAY_PURSUIT_END         = 3,
    SAY_WHISPER_PURSUIT     = 4,
    SAY_ANNOUNCE_PURSUIT    = 5,
    SAY_DEATH               = 6
};

enum Spells
{
    SPELL_AVATAR                = 96618,
    SPELL_PURSUIT               = 96631,
    SPELL_ENTANGLING_ROOTS      = 96633,
    SPELL_RUPTURE_LINE          = 96619,
    SPELL_RUPTURE_LINE_SPIKES   = 96620
};

enum Events
{
    EVENT_AVATAR            = 1,
    EVENT_PURSUIT,
    EVENT_PURSUIT_END,
    EVENT_ENTANGLING_ROOTS,
    EVENT_RUPTURE_LINE
};

float constexpr RUPTURE_LINE_RANGE  = 10.f;
float constexpr RUPTURE_LINE_LENGTH = 45.f;
float constexpr RUPTURE_LINE_STEP   = 4.f;

struct boss_grilek : public BossAI
{
    boss_grilek(Creature* creature) : BossAI(creature, DATA_GRILEK) { }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        events.ScheduleEvent(EVENT_RUPTURE_LINE, 5s);
        events.ScheduleEvent(EVENT_AVATAR, 10s);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_PURSUIT || !target->IsPlayer())
            return;

        _pursuedPlayerGUID = target->GetGUID();
        Talk(SAY_WHISPER_PURSUIT, target);
        Talk(SAY_ANNOUNCE_PURSUIT, target);
        Talk(SAY_PURSUIT);
        events.ScheduleEvent(EVENT_ENTANGLING_ROOTS, 5s);
        events.ScheduleEvent(EVENT_PURSUIT_END, 15s);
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
                case EVENT_AVATAR:
                    DoCastSelf(SPELL_AVATAR);
                    events.ScheduleEvent(EVENT_PURSUIT, 1ms);
                    events.Repeat(45s, 46s);
                    break;
                case EVENT_PURSUIT:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true))
                        DoCast(target, SPELL_PURSUIT);
                    break;
                case EVENT_PURSUIT_END:
                    Talk(SAY_PURSUIT_END);
                    break;
                case EVENT_ENTANGLING_ROOTS:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _pursuedPlayerGUID))
                        if (player->IsAlive())
                            DoCast(player, SPELL_ENTANGLING_ROOTS);
                    break;
                case EVENT_RUPTURE_LINE:
                    // The spikes hit after 4 seconds, never while Avatar multiplies his physical damage
                    if (me->HasAura(SPELL_AVATAR) || events.GetTimeUntilEvent(EVENT_AVATAR) < 5000)
                        events.Repeat(1s);
                    else if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, RUPTURE_LINE_RANGE, true))
                    {
                        DoCast(target, SPELL_RUPTURE_LINE);
                        events.Repeat(15s, 18s);
                    }
                    else
                        events.Repeat(1s);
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
    ObjectGuid _pursuedPlayerGUID;
};

// 96631 - Pursuit
class spell_grilek_pursuit : public SpellScript
{
    // The pursued player fixates the attention of Gri'lek on himself
    void HandleFixate(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetCaster(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_grilek_pursuit::HandleFixate, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 96619 - Rupture Line
class spell_grilek_rupture_line : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_RUPTURE_LINE_SPIKES });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        float const angle = caster->GetAngle(GetHitUnit());

        for (float distance = RUPTURE_LINE_STEP / 2.f; distance < RUPTURE_LINE_LENGTH; distance += RUPTURE_LINE_STEP)
        {
            Position dest = caster->GetPosition();
            dest.m_positionX += std::cos(angle) * distance;
            dest.m_positionY += std::sin(angle) * distance;
            caster->UpdateAllowedPositionZ(dest.m_positionX, dest.m_positionY, dest.m_positionZ);
            caster->CastSpell(dest, SPELL_RUPTURE_LINE_SPIKES, true);
        }
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_grilek_rupture_line::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_boss_grilek()
{
    using namespace ZulGurub;
    using namespace ZulGurub::Grilek;
    RegisterZulGurubCreatureAI(boss_grilek);
    RegisterSpellScript(spell_grilek_pursuit);
    RegisterSpellScript(spell_grilek_rupture_line);
}
