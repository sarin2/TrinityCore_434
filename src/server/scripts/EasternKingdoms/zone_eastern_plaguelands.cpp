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

/*
 * The members of Fiona's Caravan who go with the player: Gidwin and Tarenar for the trial in the crypt of Light's Hope Chapel,
 * Vex'tul on his last way to the bonfire of Zul'Mashar.
 */

#include "ScriptMgr.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace EasternPlaguelands
{
enum Quests
{
    QUEST_THE_TRIAL_OF_THE_CRYPT            = 27464,
    QUEST_INTO_THE_FLAMES                   = 27482
};

enum Creatures
{
    NPC_GIDWIN_GOLDBRAIDS                   = 45677,
    NPC_TARENAR_SUNSTRIKE                   = 45678,
    NPC_INTO_THE_FLAMES_CREDIT              = 45738,
    NPC_VEXTUL                              = 45741
};

enum Spells
{
    SPELL_BLESSING_OF_MIGHT                 = 19740,
    SPELL_BLESSING_OF_KINGS                 = 20217,
    SPELL_SUMMON_TARENAR_SUNSTRIKE          = 85217,
    SPELL_SUMMON_GIDWIN_GOLDBRAIDS          = 85218,
    SPELL_SUMMON_VEXTUL                     = 85334,
    SPELL_VEXTUL_DEATH                      = 85337
};

enum Texts
{
    SAY_GIDWIN_COMBAT                       = 0,
    SAY_VEXTUL_NO_REASON_TO_REMAIN          = 0,
    SAY_VEXTUL_GREEN_FIELDS                 = 1
};

enum Events
{
    EVENT_COMBAT_LINE                       = 1,
    EVENT_FAREWELL_1,
    EVENT_FAREWELL_2,
    EVENT_FAREWELL_JUMP,
    EVENT_FAREWELL_DIE
};

enum Actions
{
    ACTION_FAREWELL                         = 1
};

struct CompanionInfo
{
    uint32 Entry;
    uint32 SummonSpell;
    uint32 Quest;
    uint32 Blessing;
};

CompanionInfo const Companions[] =
{
    { NPC_GIDWIN_GOLDBRAIDS, SPELL_SUMMON_GIDWIN_GOLDBRAIDS, QUEST_THE_TRIAL_OF_THE_CRYPT, SPELL_BLESSING_OF_MIGHT },
    { NPC_TARENAR_SUNSTRIKE, SPELL_SUMMON_TARENAR_SUNSTRIKE, QUEST_THE_TRIAL_OF_THE_CRYPT, SPELL_BLESSING_OF_KINGS },
    { NPC_VEXTUL,            SPELL_SUMMON_VEXTUL,            QUEST_INTO_THE_FLAMES,        0                       }
};

CompanionInfo const* GetCompanionInfo(uint32 entry)
{
    for (CompanionInfo const& info : Companions)
        if (info.Entry == entry)
            return &info;

    return nullptr;
}

Creature* GetCompanion(Player const* player, uint32 entry)
{
    for (Unit* controlled : player->m_Controlled)
        if (controlled->GetEntry() == entry && controlled->IsAlive())
            return controlled->ToCreature();

    return nullptr;
}

Position const BonfirePosition = { 3464.21f, -5005.53f, 203.2f };

struct npc_fionas_caravan_companion : public ScriptedAI
{
    npc_fionas_caravan_companion(Creature* creature) : ScriptedAI(creature), _info(GetCompanionInfo(creature->GetEntry())), _checkTimer(1000), _secondsBehind(0), _farewell(false) { }

    static constexpr float FollowRange = 20.0f;
    static constexpr float LeashRange = 60.0f;
    static constexpr uint32 MaxSecondsBehind = 4;

    void IsSummonedBy(Unit* summoner) override
    {
        if (!summoner->IsPlayer() || !_info)
            return;

        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_DEFENSIVE);
        Follow(summoner);
    }

    // They leave the start of a fight to the player
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (me->GetEntry() == NPC_GIDWIN_GOLDBRAIDS)
            _events.RescheduleEvent(EVENT_COMBAT_LINE, 3s, 10s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!_EnterEvadeMode())
            return;

        _events.CancelEvent(EVENT_COMBAT_LINE);
        if (!_farewell)
            if (Player* player = GetPlayer())
                Follow(player);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_FAREWELL || _farewell)
            return;

        _farewell = true;
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        _events.ScheduleEvent(EVENT_FAREWELL_1, 1s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_playerGUID.IsEmpty())
            return;

        _events.Update(diff);

        if (_checkTimer <= diff)
        {
            _checkTimer = 1000;
            if (!CheckPlayer())
                return;
        }
        else
            _checkTimer -= diff;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_COMBAT_LINE:
                    Talk(SAY_GIDWIN_COMBAT);
                    _events.Repeat(12s, 20s);
                    break;
                case EVENT_FAREWELL_1:
                    if (Player* player = GetPlayer())
                        me->SetFacingToObject(player);
                    Talk(SAY_VEXTUL_NO_REASON_TO_REMAIN);
                    _events.ScheduleEvent(EVENT_FAREWELL_2, 7s);
                    break;
                case EVENT_FAREWELL_2:
                    Talk(SAY_VEXTUL_GREEN_FIELDS, GetPlayer());
                    _events.ScheduleEvent(EVENT_FAREWELL_JUMP, 5s);
                    break;
                case EVENT_FAREWELL_JUMP:
                    me->GetMotionMaster()->MoveJump(BonfirePosition, 10.0f, 10.0f);
                    _events.ScheduleEvent(EVENT_FAREWELL_DIE, 2s);
                    break;
                case EVENT_FAREWELL_DIE:
                    DoCastSelf(SPELL_VEXTUL_DEATH, true);
                    if (me->IsAlive())
                        me->KillSelf();
                    Leave(4s);
                    return;
                default:
                    break;
            }
        }

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    Player* GetPlayer() const { return ObjectAccessor::GetPlayer(*me, _playerGUID); }

    void Follow(Unit* player)
    {
        me->GetMotionMaster()->Clear();
        me->FollowTarget(player);
    }

    void Leave(Milliseconds delay = 0ms)
    {
        if (Player* player = GetPlayer())
            player->RemoveAurasDueToSpell(_info->SummonSpell);

        _playerGUID.Clear();
        me->DespawnOrUnsummon(delay);
    }

    // Keeps the companion with the player, returns false when he is not needed any more
    bool CheckPlayer()
    {
        Player* player = GetPlayer();
        if (!player || !player->IsInWorld() || player->GetMap() != me->GetMap())
        {
            Leave();
            return false;
        }

        if (_farewell)
            return true;

        QuestStatus const status = player->GetQuestStatus(_info->Quest);
        if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
        {
            Leave();
            return false;
        }

        // a rider is too fast for him, and he does not find every way
        bool const onGround = player->IsAlive() && !player->IsInFlight() && !player->IsFlying() && !player->IsFalling();
        _secondsBehind = me->IsWithinDist(player, FollowRange) || me->IsEngaged() ? 0 : _secondsBehind + 1;
        if (onGround && (_secondsBehind > MaxSecondsBehind || !me->IsWithinDist(player, LeashRange)))
        {
            _secondsBehind = 0;
            me->CombatStop(true);
            me->NearTeleportTo(player->GetPosition());
            Follow(player);
        }

        if (me->IsEngaged())
            return true;

        if (Unit* victim = player->IsInCombat() ? player->GetVictim() : nullptr)
            if (me->IsWithinDist(victim, 40.0f) && me->IsValidAttackTarget(victim))
                AttackStart(victim);

        if (_info->Blessing && player->IsAlive() && !player->IsMounted() && !player->HasAura(_info->Blessing) && me->IsWithinDist(player, 25.0f))
            DoCast(player, _info->Blessing, true);

        return true;
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    CompanionInfo const* _info;
    uint32 _checkTimer;
    uint32 _secondsBehind;
    bool _farewell;
};

// 85308 - The Trial of the Crypt
class spell_the_trial_of_the_crypt : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_TARENAR_SUNSTRIKE, SPELL_SUMMON_GIDWIN_GOLDBRAIDS });
    }

    // The three are tested together: a friend who fell or was lost with a logout is there again
    void HandleCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetQuestStatus(QUEST_THE_TRIAL_OF_THE_CRYPT) != QUEST_STATUS_INCOMPLETE)
            return;

        for (CompanionInfo const& info : Companions)
            if (info.Quest == QUEST_THE_TRIAL_OF_THE_CRYPT && !GetCompanion(player, info.Entry))
                player->CastSpell(player, info.SummonSpell, true);
    }

    void Register() override
    {
        AfterCast.Register(&spell_the_trial_of_the_crypt::HandleCast);
    }
};

// 85327 - Destroy Thresh'jin's Remains
class spell_destroy_threshjins_remains : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_VEXTUL, SPELL_VEXTUL_DEATH });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetQuestStatus(QUEST_INTO_THE_FLAMES) != QUEST_STATUS_INCOMPLETE)
            return;

        if (!GetCompanion(player, NPC_VEXTUL))
            player->CastSpell(player, SPELL_SUMMON_VEXTUL, true);

        if (Creature* vextul = GetCompanion(player, NPC_VEXTUL))
            vextul->AI()->DoAction(ACTION_FAREWELL);

        // the second effect of the spell triggers a spell that is not in the client data
        player->KilledMonsterCredit(NPC_INTO_THE_FLAMES_CREDIT);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_destroy_threshjins_remains::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_eastern_plaguelands()
{
    using namespace EasternPlaguelands;

    RegisterCreatureAI(npc_fionas_caravan_companion);
    RegisterSpellScript(spell_the_trial_of_the_crypt);
    RegisterSpellScript(spell_destroy_threshjins_remains);
}
