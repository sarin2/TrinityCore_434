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
 * The last steps of the quest chain about Quel'Delar (achievement 4596):
 * 24535, 24563 Thalorien Dawnseeker, 24553, 24564, 24594, 24595, 24596, 24598 The Purification of Quel'Delar
 */

#include "ScriptMgr.h"
#include "GameObject.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"

namespace QuelDelar
{
enum Creatures
{
    NPC_THALORIEN_DAWNSEEKER        = 37205,
    NPC_SUNWELL_DEFENDER            = 37211,
    NPC_SCOURGE_ZOMBIE              = 37538,
    NPC_GHOUL_INVADER               = 37539,
    NPC_CRYPT_RAIDER                = 37541,
    NPC_MORLEN_COLDGRIP             = 37542,
    NPC_GRAND_MAGISTER_ROMMATH      = 37763,
    NPC_LORTHEMAR_THERON            = 37764,
    NPC_CAPTAIN_AURIC_SUNCHASER     = 37765,

    NPC_THALORIEN_CREDIT            = 37601
};

enum GameObjects
{
    GO_QUEL_DELAR                   = 201794
};

enum Spells
{
    SPELL_THALORIEN_WHIRLWIND       = 67716,
    SPELL_THALORIEN_CREDIT          = 70265
};

enum Texts
{
    // Thalorien Dawnseeker
    SAY_THALORIEN_DEFEND            = 0,
    SAY_THALORIEN_WITHDRAW          = 1,
    SAY_THALORIEN_STAND             = 2,
    SAY_THALORIEN_HONOR             = 3,
    SAY_THALORIEN_STRANGER          = 4,
    SAY_THALORIEN_LISTEN            = 5,
    SAY_THALORIEN_SURVIVE           = 6,
    SAY_THALORIEN_WHY               = 7,
    SAY_THALORIEN_QUEL_DELAR        = 8,
    SAY_THALORIEN_BLESSING          = 9,

    // Morlen Coldgrip
    SAY_MORLEN_INTRO                = 0,
    SAY_MORLEN_GHOULS               = 1,
    SAY_MORLEN_RAIDERS              = 2,
    SAY_MORLEN_FIGHT                = 3
};

enum Misc
{
    MENU_THALORIEN_REMAINS          = 37552,

    POINT_LEAVE                     = 1,

    DATA_SWORD_CLEANSED             = 1,

    QUEST_THALORIEN_ALLIANCE        = 24535,
    QUEST_THALORIEN_HORDE           = 24563
};

/*######
## Thalorien Dawnseeker's last stand
######*/

// The Scourge comes up the Dead Scar from the south. Places and times are estimates.
Position const ThalorienPos = { 11787.0f, -7080.0f, 25.8f, 4.85f };
Position const MorlenPos    = { 11778.0f, -7108.0f, 24.0f, 1.33f };
Position const WavePos      = { 11779.0f, -7103.0f, 24.0f, 1.33f };
Position const LeavePos     = { 11812.0f, -7030.0f, 24.6f, 0.0f };

// 37552 - Thalorien Dawnseeker's Remains
struct npc_thalorien_dawnseekers_remains : public ScriptedAI
{
    npc_thalorien_dawnseekers_remains(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != MENU_THALORIEN_REMAINS)
            return false;

        CloseGossipMenuFor(player);
        if (player->GetQuestStatus(QUEST_THALORIEN_ALLIANCE) != QUEST_STATUS_INCOMPLETE && player->GetQuestStatus(QUEST_THALORIEN_HORDE) != QUEST_STATUS_INCOMPLETE)
            return true;

        // One battle at a time
        if (!me->FindNearestCreature(NPC_THALORIEN_DAWNSEEKER, 100.0f))
            if (Creature* thalorien = me->SummonCreature(NPC_THALORIEN_DAWNSEEKER, ThalorienPos, TEMPSUMMON_TIMED_DESPAWN, 15 * MINUTE * IN_MILLISECONDS))
                thalorien->AI()->SetGUID(player->GetGUID());

        return true;
    }
};

// 37205 - Thalorien Dawnseeker
struct npc_thalorien_dawnseeker : public ScriptedAI
{
    npc_thalorien_dawnseeker(Creature* creature) : ScriptedAI(creature), _summons(creature), _wave(0), _ended(false) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);

        for (uint8 i = 0; i < 10; ++i)
        {
            float const angle = float(M_PI) * (0.6f + 0.1f * i) + ThalorienPos.GetOrientation() - float(M_PI);
            me->SummonCreature(NPC_SUNWELL_DEFENDER, ThalorienPos.GetPositionX() + 6.0f * std::cos(angle), ThalorienPos.GetPositionY() + 6.0f * std::sin(angle),
                ThalorienPos.GetPositionZ(), ThalorienPos.GetOrientation(), TEMPSUMMON_TIMED_DESPAWN, 60 * IN_MILLISECONDS);
        }

        _scheduler.Schedule(2s, [this](TaskContext /*context*/) { Talk(SAY_THALORIEN_DEFEND); })
            .Schedule(8s, [this](TaskContext /*context*/) { Talk(SAY_THALORIEN_WITHDRAW); })
            .Schedule(15s, [this](TaskContext /*context*/) { Talk(SAY_THALORIEN_STAND); })
            .Schedule(24s, [this](TaskContext /*context*/) { Talk(SAY_THALORIEN_HONOR); })
            .Schedule(31s, [this](TaskContext /*context*/)
            {
                for (ObjectGuid const& guid : _summons)
                    if (Creature* defender = ObjectAccessor::GetCreature(*me, guid))
                        defender->GetMotionMaster()->MovePoint(POINT_LEAVE, LeavePos);
            })
            .Schedule(35s, [this](TaskContext /*context*/)
            {
                _summons.DespawnEntry(NPC_SUNWELL_DEFENDER);
                if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                {
                    me->SetFacingToObject(player);
                    Talk(SAY_THALORIEN_STRANGER, player);
                }
            })
            .Schedule(43s, [this](TaskContext /*context*/)
            {
                me->SetFacingTo(ThalorienPos.GetOrientation());
                if (Creature* morlen = me->SummonCreature(NPC_MORLEN_COLDGRIP, MorlenPos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS))
                {
                    morlen->SetReactState(REACT_PASSIVE);
                    morlen->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                    morlen->AI()->Talk(SAY_MORLEN_INTRO);
                }
            })
            .Schedule(52s, [this](TaskContext /*context*/) { Talk(SAY_THALORIEN_LISTEN); })
            .Schedule(58s, [this](TaskContext /*context*/)
            {
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
                me->SetReactState(REACT_AGGRESSIVE);
                StartNextWave();
            })
            .Schedule(63s, [this](TaskContext context)
            {
                if (_ended)
                    return;

                // An enemy that has been pulled away and evaded has to come back, otherwise the next wave never starts
                for (ObjectGuid const& guid : _summons)
                    if (Creature* enemy = ObjectAccessor::GetCreature(*me, guid))
                        if (enemy->IsAlive() && !enemy->IsEngaged() && !enemy->IsInEvadeMode() && (enemy->GetEntry() != NPC_MORLEN_COLDGRIP || _wave > 3))
                            EngageThalorien(enemy);

                context.Repeat(5s);
            })
            .Schedule(14min + 50s, [this](TaskContext /*context*/)
            {
                // Shortly before his own time is over: nobody of the battle may stay behind
                _ended = true;
                _summons.DespawnAll();
                me->DespawnOrUnsummon();
            });
    }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _playerGUID = guid;
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        _summons.Despawn(summon);
        if (_ended || !_wave)
            return;

        for (ObjectGuid const& guid : _summons)
            if (Creature* other = ObjectAccessor::GetCreature(*me, guid))
                if (other->IsAlive() && (other->GetEntry() != NPC_MORLEN_COLDGRIP || _wave > 3))
                    return;

        _scheduler.Schedule(4s, [this](TaskContext /*context*/) { StartNextWave(); });
    }

    void JustDied(Unit* /*killer*/) override
    {
        // He has fallen too early: the battle has to be started again
        _scheduler.CancelAll();
        _summons.DespawnAll();
        me->DespawnOrUnsummon(5s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        me->CombatStop(true);
        if (IsEngaged())
            EngagementOver();
        if (!_ended)
            me->GetMotionMaster()->MovePoint(0, ThalorienPos);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _combatScheduler.CancelAll();
        // "Whirlwinds every chance he gets"
        _combatScheduler.Schedule(2s, [this](TaskContext context)
        {
            if (me->GetVictim() && me->IsWithinMeleeRange(me->GetVictim()))
                DoCastSelf(SPELL_THALORIEN_WHIRLWIND);
            context.Repeat(4s, 5s);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (!UpdateVictim())
            return;

        _combatScheduler.Update(diff);
        if (!me->HasUnitState(UNIT_STATE_CASTING))
            DoMeleeAttackIfReady();
    }

private:
    void SummonWave(uint32 entry, uint8 count)
    {
        for (uint8 i = 0; i < count; ++i)
        {
            float const offset = (float(i) - float(count - 1) / 2.0f) * 3.0f;
            if (Creature* enemy = me->SummonCreature(entry, WavePos.GetPositionX() + offset, WavePos.GetPositionY(), WavePos.GetPositionZ(), WavePos.GetOrientation(),
                TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS))
                EngageThalorien(enemy);
        }
    }

    void EngageThalorien(Creature* enemy)
    {
        enemy->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        enemy->SetReactState(REACT_AGGRESSIVE);
        enemy->AI()->AttackStart(me);
        AttackStart(enemy);
    }

    void StartNextWave()
    {
        Creature* morlen = nullptr;
        for (ObjectGuid const& guid : _summons)
            if (guid.GetEntry() == NPC_MORLEN_COLDGRIP)
                morlen = ObjectAccessor::GetCreature(*me, guid);

        switch (++_wave)
        {
            case 1:
                SummonWave(NPC_SCOURGE_ZOMBIE, 5);
                break;
            case 2:
                if (morlen)
                    morlen->AI()->Talk(SAY_MORLEN_GHOULS);
                SummonWave(NPC_GHOUL_INVADER, 5);
                break;
            case 3:
                if (morlen)
                    morlen->AI()->Talk(SAY_MORLEN_RAIDERS);
                SummonWave(NPC_CRYPT_RAIDER, 3);
                break;
            case 4:
                if (morlen)
                {
                    morlen->AI()->Talk(SAY_MORLEN_FIGHT);
                    EngageThalorien(morlen);
                    break;
                }
                [[fallthrough]];
            default:
                Victory();
                break;
        }
    }

    void Victory()
    {
        _ended = true;
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(0, ThalorienPos);
        _scheduler.Schedule(2s, [this](TaskContext /*context*/) { Talk(SAY_THALORIEN_SURVIVE); })
            .Schedule(8s, [this](TaskContext /*context*/) { Talk(SAY_THALORIEN_WHY); })
            .Schedule(14s, [this](TaskContext /*context*/)
            {
                if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                    me->SetFacingToObject(player);
                Talk(SAY_THALORIEN_QUEL_DELAR);
            })
            .Schedule(20s, [this](TaskContext /*context*/)
            {
                Talk(SAY_THALORIEN_BLESSING);
                me->SetStandState(UNIT_STAND_STATE_KNEEL);
                DoCastSelf(SPELL_THALORIEN_CREDIT, true);

                // The spell does not reach a player who stands behind an obstacle
                if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                    if (me->IsWithinDist(player, 60.0f) && (player->GetReqKillOrCastCurrentCount(QUEST_THALORIEN_ALLIANCE, NPC_THALORIEN_CREDIT) == 0
                        && player->GetReqKillOrCastCurrentCount(QUEST_THALORIEN_HORDE, NPC_THALORIEN_CREDIT) == 0))
                        player->KilledMonsterCredit(NPC_THALORIEN_CREDIT);

                me->DespawnOrUnsummon(12s);
            });
    }

    TaskScheduler _scheduler;
    TaskScheduler _combatScheduler;
    SummonList _summons;
    ObjectGuid _playerGUID;
    uint8 _wave;
    bool _ended;
};

/*######
## The Purification of Quel'Delar
######*/

struct SunwellLine
{
    Seconds Delay;
    uint32 Speaker;
    uint8 TextGroup;
};

SunwellLine constexpr SunwellLinesBloodElf[] =
{
    { 3s,  NPC_LORTHEMAR_THERON,        0 },
    { 7s,  NPC_GRAND_MAGISTER_ROMMATH,  0 },
    { 13s, NPC_LORTHEMAR_THERON,        1 },
    { 23s, NPC_LORTHEMAR_THERON,        3 },
    { 32s, NPC_GRAND_MAGISTER_ROMMATH,  1 },
    { 41s, NPC_CAPTAIN_AURIC_SUNCHASER, 0 },
    { 50s, NPC_GRAND_MAGISTER_ROMMATH,  2 }
};

SunwellLine constexpr SunwellLinesOther[] =
{
    { 3s,  NPC_LORTHEMAR_THERON,        0 },
    { 7s,  NPC_GRAND_MAGISTER_ROMMATH,  0 },
    { 13s, NPC_LORTHEMAR_THERON,        2 },
    { 25s, NPC_CAPTAIN_AURIC_SUNCHASER, 1 },
    { 34s, NPC_GRAND_MAGISTER_ROMMATH,  3 },
    { 38s, NPC_GRAND_MAGISTER_ROMMATH,  4 },
    { 45s, NPC_GRAND_MAGISTER_ROMMATH,  5 },
    { 54s, NPC_CAPTAIN_AURIC_SUNCHASER, 2 }
};

// 37764 - Lor'themar Theron, he is the first to speak when the sword has been cleansed
struct npc_lorthemar_theron_quel_delar : public ScriptedAI
{
    npc_lorthemar_theron_quel_delar(Creature* creature) : ScriptedAI(creature) { }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != DATA_SWORD_CLEANSED)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, guid);
        if (!player)
            return;

        _scheduler.CancelAll();
        if (player->getRace() == RACE_BLOODELF)
            for (SunwellLine const& line : SunwellLinesBloodElf)
                ScheduleLine(line, guid);
        else
            for (SunwellLine const& line : SunwellLinesOther)
                ScheduleLine(line, guid);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void ScheduleLine(SunwellLine const& line, ObjectGuid const& guid)
    {
        _scheduler.Schedule(line.Delay, [this, line, guid](TaskContext /*context*/)
        {
            Creature* speaker = line.Speaker == me->GetEntry() ? me : me->FindNearestCreature(line.Speaker, 80.0f);
            if (speaker)
                speaker->AI()->Talk(line.TextGroup, ObjectAccessor::GetPlayer(*me, guid));
        });
    }

    TaskScheduler _scheduler;
};

// 70477, 70548 - Cleanse Quel'Delar
class spell_item_cleanse_quel_delar : public SpellScript
{
    void HandleSendEvent(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;

        // The sword rises from the Sunwell and has to be picked up
        Position pos = player->GetNearPosition(3.0f, 0.0f);
        if (!player->FindNearestGameObject(GO_QUEL_DELAR, 20.0f))
            player->SummonGameObject(GO_QUEL_DELAR, pos, QuaternionData::fromEulerAnglesZYX(pos.GetOrientation(), 0.0f, 0.0f), 3 * MINUTE);

        if (Creature* lorthemar = player->FindNearestCreature(NPC_LORTHEMAR_THERON, 80.0f))
            lorthemar->AI()->SetGUID(player->GetGUID(), DATA_SWORD_CLEANSED);
    }

    void Register() override
    {
        OnEffectHit.Register(&spell_item_cleanse_quel_delar::HandleSendEvent, EFFECT_0, SPELL_EFFECT_SEND_EVENT);
    }
};
}

void AddSC_isle_of_queldanas()
{
    using namespace QuelDelar;
    RegisterCreatureAI(npc_thalorien_dawnseekers_remains);
    RegisterCreatureAI(npc_thalorien_dawnseeker);
    RegisterCreatureAI(npc_lorthemar_theron_quel_delar);
    RegisterSpellScript(spell_item_cleanse_quel_delar);
}
