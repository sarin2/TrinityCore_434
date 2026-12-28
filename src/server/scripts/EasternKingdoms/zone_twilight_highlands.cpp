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
#include "ScriptedCreature.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "Group.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "TaskScheduler.h"

namespace TwilightHighlands
{
enum Points
{
    POINT_NONE                      = 0,
    POINT_ID_TORG_DRAKEFLAYER_INTRO = 1,
    POINT_ID_SULLY_KNEECAPPER_INTRO = 1,
};

enum TwilightHightlandsArena
{
    // Quests
    QUEST_ID_COC_THE_BLOODEYE_BRUISER   = 27863,
    QUEST_ID_COC_THE_DEADLY_DRAGONMAW   = 27864,
    QUEST_ID_COC_THE_WAYWARD_WILDHAMMER = 27865,
    QUEST_ID_COC_CALDERS_CREATION       = 27866,
    QUEST_ID_COC_EARL_OF_EVISCERATION   = 27867,
    QUEST_ID_COC_THE_TWILIGHT_TERROR    = 27868,

    // Events
    EVENT_SAY_REMEMBER = 1,
    EVENT_ANNOUNCE_BATTLE_1,
    EVENT_SUMMON_HURP_DERP,

    EVENT_ANNOUNCE_BATTLE_2_ALLIANCE,
    EVENT_SUMMON_TORG_DRAKEFLAYER,

    EVENT_ANNOUNCE_BATTLE_2_HORDE,
    EVENT_SUMMON_SULLY_KNEECAPPER,

    EVENT_ANNOUNCE_BATTLE_3,
    EVENT_SUMMON_CADAVER_COLLAGE,

    EVENT_ANNOUNCE_BATTLE_4,
    EVENT_SUMMON_GEOFFERY_TULVAN,
    EVENT_SAY_ONE_MORE_CHALLENGER,

    EVENT_ANNOUNCE_BATTLE_5,
    EVENT_SAY_START_BATTLE_5,
    EVENT_SUMMON_EMBERSCAR,

    EVENT_CHECK_ABANDONED,

    // Texts
    SAY_REMEMBER                    = 0,
    // Hurp'Derp
    SAY_INTRO_BATTLE_1              = 1,
    SAY_START_BATTLE_1              = 2,
    SAY_HURP_DERP_DEFEATED          = 3,
    // Torg Drakeflayer
    SAY_INTRO_BATTLE_2_ALLIANCE     = 4,
    SAY_TORG_DRAKEFLAYER_DEFEATED   = 5,
    // Sully Kneedcapper
    SAY_INTRO_BATTLE_2_HORDE        = 6,
    SAY_START_BATTLE_2_HORDE        = 7,
    SAY_SULLY_KNEECAPPER_DEFEATED   = 8,
    // Cadaver Collage
    SAY_INTRO_BATTLE_3              = 9,
    SAY_START_BATTLE_3              = 10,
    SAY_CADAVER_COLLAGE_DEFEATED    = 11,
    // Lord Geoffery Tulvan
    SAY_INTRO_BATTLE_4              = 13,
    SAY_GEOFFERY_DEFEATED           = 14,
    SAY_ONE_MORE_CHALLENGER         = 15,
    // Emberscar the Devourer
    SAY_INTRO_BATTLE_5              = 16,
    SAY_START_BATTLE_5              = 17,
    SAY_EMBERSCAR_DEFEATED          = 18,

    // Creatures
    NPC_HURP_DERP                   = 46944,
    NPC_TORG_DRAKEFLAYER            = 46945,
    NPC_SULLY_KNEECAPPER            = 46946,
    NPC_CADAVER_COLLAGE             = 46947,
    NPC_LORD_GEOFFERY_TULVAN        = 46948,
    NPC_LORD_GEOFFERY_WILDWOLF      = 47517,
    NPC_EMBERSCAR_THE_DEVOURER      = 46949,
};

Position const HurpDerpSpawnPosition        = { -4133.8647f, -5192.587f,    -9.481462f, 2.447715520858764648f };
Position const HurpDerpMovePosition         = { -4182.394f,  -5148.4478f,   -7.7360706f };
Position const TorgDrakeflayerSpawnPosition = { -4136.02f,   -5137.94f,     40.58253f, 3.379617214202880859 };
Position const TorgDrakeflayerJumpPosition  = { -4168.87f,   -5145.91f,     -7.73344f };
Position const SullyKneecapperSpawnPosition = { -4235.0522f, -5133.8877f,   -4.938032f, 5.69227f };
Position const CadaverCollageSpawnPosition  = { -4165.78f,   -5095.76f,     -11.078667f, 3.8550262451171875f };
Position const CadaverCollageMovePosition   = { -4182.644f,  -5148.0923f,   -7.736145f };
// The way into the arena of the last two challengers is not known, they use the entrances of Sully Kneecapper and Hurp'derp
Position const GeofferyTulvanSpawnPosition  = { -4235.0522f, -5133.8877f,   -4.938032f, 5.69227f };
Position const EmberscarSpawnPosition       = { -4133.8647f, -5192.587f,    -9.481462f, 2.447715520858764648f };
Position const ArenaCenterPosition          = { -4182.394f,  -5148.4478f,   -7.7360706f };

// 46935 - Gurgthock
struct npc_th_gurgthock : public ScriptedAI
{
    npc_th_gurgthock(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (!_playerGUID.IsEmpty())
            return;

        _playerGUID = player->GetGUID();
        me->setActive(true);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
        _events.ScheduleEvent(EVENT_SAY_REMEMBER, 1ms);
        _events.ScheduleEvent(EVENT_CHECK_ABANDONED, 1min);

        switch (quest->GetQuestId())
        {
            case QUEST_ID_COC_THE_BLOODEYE_BRUISER:
                _events.ScheduleEvent(EVENT_ANNOUNCE_BATTLE_1, 8s + 500ms);
                break;
            case QUEST_ID_COC_THE_DEADLY_DRAGONMAW:
                _events.ScheduleEvent(EVENT_ANNOUNCE_BATTLE_2_ALLIANCE, 8s + 500ms);
                break;
            case QUEST_ID_COC_THE_WAYWARD_WILDHAMMER:
                _events.ScheduleEvent(EVENT_ANNOUNCE_BATTLE_2_HORDE, 6s);
                break;
            case QUEST_ID_COC_CALDERS_CREATION:
                _events.ScheduleEvent(EVENT_ANNOUNCE_BATTLE_3, 10s);
                break;
            case QUEST_ID_COC_EARL_OF_EVISCERATION:
                _events.ScheduleEvent(EVENT_ANNOUNCE_BATTLE_4, 8s + 500ms);
                break;
            case QUEST_ID_COC_THE_TWILIGHT_TERROR:
                _events.ScheduleEvent(EVENT_ANNOUNCE_BATTLE_5, 8s + 500ms);
                break;
            default:
                break;
        }
    }

    void JustSummoned(Creature* summon) override
    {
        _challengerGUID = summon->GetGUID();
    }

    void SummonedCreatureDies(Creature* summon, Unit* killer) override
    {
        // Summon has been defeated. Enable Questgiver and complete quest for killer's group
        summon->DespawnOrUnsummon(3s);

        switch (summon->GetEntry())
        {
            case NPC_HURP_DERP:
                Talk(SAY_HURP_DERP_DEFEATED, killer);
                CompleteQuest(summon, QUEST_ID_COC_THE_BLOODEYE_BRUISER);
                break;
            case NPC_TORG_DRAKEFLAYER:
                Talk(SAY_TORG_DRAKEFLAYER_DEFEATED, killer);
                CompleteQuest(summon, QUEST_ID_COC_THE_DEADLY_DRAGONMAW);
                break;
            case NPC_SULLY_KNEECAPPER:
                Talk(SAY_SULLY_KNEECAPPER_DEFEATED, killer);
                CompleteQuest(summon, QUEST_ID_COC_THE_WAYWARD_WILDHAMMER);
                break;
            case NPC_LORD_GEOFFERY_TULVAN:
            case NPC_LORD_GEOFFERY_WILDWOLF:
                Talk(SAY_GEOFFERY_DEFEATED, killer);
                _events.ScheduleEvent(EVENT_SAY_ONE_MORE_CHALLENGER, 7s);
                CompleteQuest(summon, QUEST_ID_COC_EARL_OF_EVISCERATION);
                break;
            case NPC_EMBERSCAR_THE_DEVOURER:
                Talk(SAY_EMBERSCAR_DEFEATED, killer);
                CompleteQuest(summon, QUEST_ID_COC_THE_TWILIGHT_TERROR);
                break;
            default:
                break;
        }

        ResetArena();
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        // Summon has entered evade mode. Fail quest and reset quest giver
        if (summon->IsAlive())
        {
            switch (summon->GetEntry())
            {
                case NPC_HURP_DERP:
                    FailQuest(summon, QUEST_ID_COC_THE_BLOODEYE_BRUISER);
                    break;
                case NPC_TORG_DRAKEFLAYER:
                    FailQuest(summon, QUEST_ID_COC_THE_DEADLY_DRAGONMAW);
                    break;
                case NPC_SULLY_KNEECAPPER:
                    FailQuest(summon, QUEST_ID_COC_THE_WAYWARD_WILDHAMMER);
                    break;
                case NPC_CADAVER_COLLAGE:
                    if (summon->IsHovering())
                    {
                        CompleteQuest(summon, QUEST_ID_COC_CALDERS_CREATION);
                        Talk(SAY_CADAVER_COLLAGE_DEFEATED, ObjectAccessor::GetUnit(*me, _playerGUID));
                    }
                    else
                        FailQuest(summon, QUEST_ID_COC_CALDERS_CREATION);
                    break;
                case NPC_LORD_GEOFFERY_TULVAN:
                case NPC_LORD_GEOFFERY_WILDWOLF:
                    FailQuest(summon, QUEST_ID_COC_EARL_OF_EVISCERATION);
                    break;
                case NPC_EMBERSCAR_THE_DEVOURER:
                    FailQuest(summon, QUEST_ID_COC_THE_TWILIGHT_TERROR);
                    break;
                default:
                    break;
            }

            ResetArena();
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SAY_REMEMBER:
                    if (Unit const* player = ObjectAccessor::GetUnit(*me, _playerGUID))
                        Talk(SAY_REMEMBER, player);
                    break;
                case EVENT_ANNOUNCE_BATTLE_1:
                    if (Unit const* player = ObjectAccessor::GetUnit(*me, _playerGUID))
                        Talk(SAY_INTRO_BATTLE_1, player);
                    _events.ScheduleEvent(EVENT_SUMMON_HURP_DERP, 8s);
                    break;
                case EVENT_SUMMON_HURP_DERP:
                    Talk(SAY_START_BATTLE_1);
                    if (Creature* hurpDerp = DoSummon(NPC_HURP_DERP, HurpDerpSpawnPosition))
                    {
                        hurpDerp->SetHomePosition(HurpDerpMovePosition);
                        hurpDerp->GetMotionMaster()->MovePoint(POINT_NONE, HurpDerpMovePosition);
                    }
                    break;
                case EVENT_ANNOUNCE_BATTLE_2_ALLIANCE:
                    if (Unit const* player = ObjectAccessor::GetUnit(*me, _playerGUID))
                        Talk(SAY_INTRO_BATTLE_2_ALLIANCE, player);
                    _events.ScheduleEvent(EVENT_SUMMON_TORG_DRAKEFLAYER, 6s);
                    break;
                case EVENT_SUMMON_TORG_DRAKEFLAYER:
                    if (Creature* torg = DoSummon(NPC_TORG_DRAKEFLAYER, TorgDrakeflayerSpawnPosition))
                    {
                        torg->SetHomePosition(TorgDrakeflayerJumpPosition);
                        torg->GetMotionMaster()->MoveJump(TorgDrakeflayerJumpPosition, 11.5f, 16.f, POINT_ID_TORG_DRAKEFLAYER_INTRO);
                    }
                    break;
                case EVENT_ANNOUNCE_BATTLE_2_HORDE:
                    if (Unit const* player = ObjectAccessor::GetUnit(*me, _playerGUID))
                        Talk(SAY_INTRO_BATTLE_2_HORDE, player);
                    _events.ScheduleEvent(EVENT_SUMMON_SULLY_KNEECAPPER, 6s);
                    break;
                case EVENT_SUMMON_SULLY_KNEECAPPER:
                    Talk(SAY_START_BATTLE_2_HORDE);
                    DoSummon(NPC_SULLY_KNEECAPPER, SullyKneecapperSpawnPosition);
                    break;
                case EVENT_ANNOUNCE_BATTLE_3:
                    if (Unit const* player = ObjectAccessor::GetUnit(*me, _playerGUID))
                        Talk(SAY_INTRO_BATTLE_3, player);
                    _events.ScheduleEvent(EVENT_SUMMON_CADAVER_COLLAGE, 8s + 500ms);
                    break;
                case EVENT_SUMMON_CADAVER_COLLAGE:
                    Talk(SAY_START_BATTLE_3);
                    DoSummon(NPC_CADAVER_COLLAGE, CadaverCollageSpawnPosition);
                    break;
                case EVENT_ANNOUNCE_BATTLE_4:
                    if (Unit const* player = ObjectAccessor::GetUnit(*me, _playerGUID))
                        Talk(SAY_INTRO_BATTLE_4, player);
                    _events.ScheduleEvent(EVENT_SUMMON_GEOFFERY_TULVAN, 8s);
                    break;
                case EVENT_SUMMON_GEOFFERY_TULVAN:
                    DoSummon(NPC_LORD_GEOFFERY_TULVAN, GeofferyTulvanSpawnPosition);
                    break;
                case EVENT_SAY_ONE_MORE_CHALLENGER:
                    Talk(SAY_ONE_MORE_CHALLENGER);
                    break;
                case EVENT_ANNOUNCE_BATTLE_5:
                    if (Unit const* player = ObjectAccessor::GetUnit(*me, _playerGUID))
                        Talk(SAY_INTRO_BATTLE_5, player);
                    _events.ScheduleEvent(EVENT_SAY_START_BATTLE_5, 10s);
                    break;
                case EVENT_SAY_START_BATTLE_5:
                    Talk(SAY_START_BATTLE_5);
                    _events.ScheduleEvent(EVENT_SUMMON_EMBERSCAR, 6s);
                    break;
                case EVENT_SUMMON_EMBERSCAR:
                    DoSummon(NPC_EMBERSCAR_THE_DEVOURER, EmberscarSpawnPosition);
                    break;
                case EVENT_CHECK_ABANDONED:
                {
                    // A challenger nobody fights would keep the arena closed for everybody else
                    Unit const* player = ObjectAccessor::GetUnit(*me, _playerGUID);
                    Creature* challenger = ObjectAccessor::GetCreature(*me, _challengerGUID);
                    if (player && player->IsWithinDist(me, 150.0f))
                        _events.Repeat(15s);
                    else if (!challenger)
                        ResetArena();
                    else if (challenger->IsInCombat())
                        _events.Repeat(15s);
                    else
                        challenger->DespawnOrUnsummon();
                    break;
                }
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _challengerGUID;

    void ResetArena()
    {
        me->setActive(false);
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
        _playerGUID.Clear();
        _challengerGUID.Clear();
        _events.CancelEvent(EVENT_CHECK_ABANDONED);
    }

    void CompleteQuest(Creature const* defeatedBoss, uint32 questId)
    {
        Unit* unit = ObjectAccessor::GetUnit(*me, _playerGUID);
        if (!unit || !unit->IsPlayer())
            return;

        Player* player = unit->ToPlayer();
        player->GroupEventHappens(questId, defeatedBoss);
    }

    void FailQuest(Creature* const boss, uint32 questId)
    {
        Unit* unit = ObjectAccessor::GetUnit(*me, _playerGUID);
        if (!unit || !unit->IsPlayer())
            return;

        Player* player = unit->ToPlayer();

        if (Group* group = player->GetGroup())
        {
            for (GroupReference* itr = group->GetFirstMember(); itr != nullptr; itr = itr->next())
            {
                Player* member = itr->GetSource();
                if (member && member->IsAtGroupRewardDistance(boss) && !player->GetCorpse())
                    member->FailQuest(questId);
            }
        }
        else
            player->FailQuest(questId);
    }
};

enum LordGeofferyTulvan
{
    // Texts, the ones of the wolf belong to creature 47517
    SAY_TULVAN_INTRO                = 0,
    SAY_TULVAN_BEAST_WITHIN         = 1,
    SAY_WILDWOLF_TRANSFORMED        = 0,
    SAY_WILDWOLF_UNDYING_FRENZY     = 1,

    SPELL_UPPERCUT                  = 80182,
    SPELL_DEATH_BY_PEASANT          = 88619,
    SPELL_UNDYING_FRENZY            = 88616,

    POINT_TULVAN_ARENA              = 1
};

// Common part of the last two challengers: they walk into the arena, get attackable there and leave when nobody fights them any longer
struct ArenaChallengerAI : public ScriptedAI
{
    ArenaChallengerAI(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetHomePosition(ArenaCenterPosition);
        me->GetMotionMaster()->MovePoint(POINT_TULVAN_ARENA, ArenaCenterPosition);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_TULVAN_ARENA || me->IsInCombat())
            return;

        Talk(0); // both speak their first text here

        _introScheduler.Schedule(4s, [this](TaskContext /*context*/)
        {
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            me->SetReactState(REACT_AGGRESSIVE);
        })
        .Schedule(3min, [this](TaskContext /*context*/)
        {
            // Nobody came
            if (!me->IsInCombat())
                me->DespawnOrUnsummon();
        });
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 60.0f, true))
            summon->AI()->AttackStart(target);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _summons.DespawnAll();
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        _summons.DespawnAll();
        me->DespawnOrUnsummon();
    }

protected:
    SummonList _summons;
    TaskScheduler _introScheduler;
    TaskScheduler _scheduler;
};

// 46948 - Lord Geoffery Tulvan, at 60% health he turns into 47517 - Lord Geoffery Wildwolf
struct npc_th_lord_geoffery_tulvan : public ArenaChallengerAI
{
    npc_th_lord_geoffery_tulvan(Creature* creature) : ArenaChallengerAI(creature), _transformed(false) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _scheduler.Schedule(7s, [this](TaskContext context)
        {
            DoCastVictim(SPELL_UPPERCUT);
            context.Repeat(15s, 20s);
        })
        .Schedule(12s, [this](TaskContext context)
        {
            if (_transformed)
                return;

            DoCast(me, SPELL_DEATH_BY_PEASANT);
            context.Repeat(35s);
        });
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_transformed || !me->HealthBelowPctDamaged(60, damage))
            return;

        _transformed = true;
        damage = 0;
        Talk(SAY_TULVAN_BEAST_WITHIN);

        _scheduler.Schedule(3s, [this](TaskContext context)
        {
            // The other entry has the same health, it only must not be healed by the change
            uint32 const health = me->GetHealth();
            me->UpdateEntry(NPC_LORD_GEOFFERY_WILDWOLF);
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            me->SetHealth(std::max<uint32>(1, std::min<uint32>(health, me->GetMaxHealth())));
            Talk(SAY_WILDWOLF_TRANSFORMED);

            context.Schedule(8s, [this](TaskContext context)
            {
                Talk(SAY_WILDWOLF_UNDYING_FRENZY);
                DoCastVictim(SPELL_UNDYING_FRENZY);
                context.Repeat(20s, 25s);
            });
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _introScheduler.Update(diff);

        if (!UpdateVictim())
            return;

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        _scheduler.Update(diff);
        DoMeleeAttackIfReady();
    }

private:
    bool _transformed;
};

enum EmberscarTheDevourer
{
    SAY_EMBERSCAR_INTRO             = 0,
    SAY_EMBERSCAR_POOLS             = 1,
    SAY_EMBERSCAR_SKIES_BURN        = 2,

    SPELL_EMBERSCAR_FIREBALL        = 90446,
    SPELL_MAGMATIC_FAULT            = 90333,
    SPELL_MAGMATIC_FAULT_ERUPTION   = 90334,
    SPELL_ACTIVATE_POOLS            = 90409,
    SPELL_POOL_OF_LAVA              = 90406,
    SPELL_RAIN_OF_FIRE              = 90426,

    NPC_POOL_OF_LAVA                = 48549,
    NPC_EMBERSCAR_SKY_BUNNY         = 48560
};

// 46949 - Emberscar the Devourer
struct npc_th_emberscar_the_devourer : public ArenaChallengerAI
{
    npc_th_emberscar_the_devourer(Creature* creature) : ArenaChallengerAI(creature), _skiesBurn(false) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _scheduler.Schedule(1s, [this](TaskContext context)
        {
            DoCastVictim(SPELL_EMBERSCAR_FIREBALL);
            context.Repeat(4s);
        })
        .Schedule(9s, [this](TaskContext context)
        {
            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.0f, true))
                DoCast(target, SPELL_MAGMATIC_FAULT);
            context.Repeat(10s, 13s);
        })
        .Schedule(20s, [this](TaskContext context)
        {
            Talk(SAY_EMBERSCAR_POOLS);
            DoCast(me, SPELL_ACTIVATE_POOLS);
            context.Repeat(30s);
        });
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_skiesBurn || !me->HealthBelowPctDamaged(10, damage))
            return;

        _skiesBurn = true;
        Talk(SAY_EMBERSCAR_SKIES_BURN);
        _scheduler.Schedule(1s, [this](TaskContext context)
        {
            std::vector<Creature*> bunnies;
            me->GetCreatureListWithEntryInGrid(bunnies, NPC_EMBERSCAR_SKY_BUNNY, 200.0f);
            if (!bunnies.empty())
                Trinity::Containers::SelectRandomContainerElement(bunnies)->CastSpell(ArenaCenterPosition, SPELL_RAIN_OF_FIRE, true);
            context.Repeat(2s);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _introScheduler.Update(diff);

        if (!UpdateVictim())
            return;

        _scheduler.Update(diff);
        DoMeleeAttackIfReady();
    }

private:
    bool _skiesBurn;
};

// 48549 - Pool of Lava, how long a pool stays active and how large it is are estimates
struct npc_th_pool_of_lava : public ScriptedAI
{
    npc_th_pool_of_lava(Creature* creature) : ScriptedAI(creature) { }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_ACTIVATE_POOLS)
            return;

        _scheduler.CancelAll();
        _scheduler.Schedule(2s, [this](TaskContext context)
        {
            DoCastSelf(SPELL_POOL_OF_LAVA, true);
            if (context.GetRepeatCounter() < 13)
                context.Repeat(1s);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

// 90406 - Pool of Lava
class spell_th_pool_of_lava : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // The spell has no radius
        targets.clear();
        std::vector<Player*> players;
        GetCaster()->GetPlayerListInGrid(players, 7.0f);
        for (Player* player : players)
            if (player->IsAlive() && GetCaster()->IsValidAttackTarget(player))
                targets.push_back(player);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_th_pool_of_lava::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};

// 90333 - Magmatic Fault
class spell_th_magmatic_fault : public SpellScript
{
    bool Validate(SpellInfo const* /*spell*/) override
    {
        return ValidateSpellInfo({ SPELL_MAGMATIC_FAULT_ERUPTION });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        // The ground bursts two seconds later at the place where the target stood
        Position const position = GetHitUnit()->GetPosition();
        Unit* caster = GetCaster();
        caster->m_Events.AddEventAtOffset([caster, position]()
        {
            if (caster->IsAlive())
                caster->CastSpell(position, SPELL_MAGMATIC_FAULT_ERUPTION, true);
        }, 2s);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_th_magmatic_fault::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 94999 - Grab Targetting
class spell_th_grab_targeting : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([this](WorldObject const* target)
        {
            Unit const* unit = target->ToUnit();
            return (!unit || !unit->IsInCombatWith(GetCaster()));
        });

        if (targets.size() > 1)
            Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleDummyEffect(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;

        caster->CastSpell(GetHitUnit(), GetEffectValue(), true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_th_grab_targeting::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_th_grab_targeting::HandleDummyEffect, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

std::array<Position, 2> ChargeDestinations =
{
    Position(-4204.6f, -5180.2f, -8.61639f),
    Position(-4194.45f, -5104.34f, -7.22446f)
};

// 88540 - Charge
class spell_th_charge : public SpellScript
{
    void SetDest(SpellDestination& dest)
    {
        // While the target type indicates a nearby entry target, there is no sniffable unit target at given coordinates.
        dest.Relocate(Trinity::Containers::SelectRandomContainerElement(ChargeDestinations));
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_th_charge::SetDest, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};

enum BrawlerExplosion
{
    SPELL_PLAGUE_EXPLOSION  = 88614,
    SPELL_BRAWLER_PARTS_00  = 87706,
    SPELL_BRAWLER_PARTS_01  = 87708,
    SPELL_BRAWLER_PARTS_02  = 87711
};

std::array<uint32, 3> BrawlerPartsSpells
{
    SPELL_BRAWLER_PARTS_00,
    SPELL_BRAWLER_PARTS_01,
    SPELL_BRAWLER_PARTS_02
};

// 87705 - Brawler Explosion
class spell_th_brawler_explosion : public SpellScript
{
    bool Validate(SpellInfo const* /*spell*/) override
    {
        return ValidateSpellInfo(
            {
                SPELL_PLAGUE_EXPLOSION,
                SPELL_BRAWLER_PARTS_00,
                SPELL_BRAWLER_PARTS_01,
                SPELL_BRAWLER_PARTS_02
            });
    }

    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        for (uint8 i = 0; i < BrawlerPartsSpells.size(); ++i)
            for (uint8 j = 0; j < 2; j++)
                target->CastSpell(target, BrawlerPartsSpells[i], true);

        target->CastSpell(target, SPELL_PLAGUE_EXPLOSION);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_th_brawler_explosion::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 90449 - Poison
class spell_th_poison : public AuraScript
{
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        if (Unit* target = GetTarget())
        {
            uint32 triggerSpell = GetSpellInfo()->Effects[EFFECT_0].TriggerSpell;
            int32 radius = int32(166.66f * aurEff->GetTickNumber());
            target->CastSpell(nullptr, triggerSpell, CastSpellExtraArgs(aurEff).SetOriginalCaster(target->GetGUID()).AddSpellMod(SPELLVALUE_RADIUS_MOD, radius));
        }
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_th_poison::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

/*######
## Skullcrusher the Mountain, quests 27787 and 27788 (achievements 5320 and 5321)
## Alliance in phase 327, Horde in phase 328. The altars and the horn of the original battle are missing,
## the share of the allies in the damage is an estimate
######*/

enum SkullcrusherTheMountain
{
    QUEST_SKULLCRUSHER_ALLIANCE             = 27787,
    QUEST_SKULLCRUSHER_HORDE                = 27788,

    NPC_SKULLCRUSHER_THE_MOUNTAIN           = 46732,
    NPC_MASTER_MATHIAS_SHAW_SKULLCRUSHER    = 46892,
    NPC_GARONA_HALFORCEN_SKULLCRUSHER       = 46893,
    NPC_KURDRAN_WILDHAMMER_SKULLCRUSHER     = 46895,
    NPC_WARLORD_ZAELA_SKULLCRUSHER          = 46897,
    NPC_SURVIVE_THE_BACKHAND_CREDIT         = 46967,
    NPC_CASSIUS_THE_WHITE_SKULLCRUSHER      = 47038
};

// 46732 - Skullcrusher the Mountain
struct npc_skullcrusher_the_mountain : public ScriptedAI
{
    npc_skullcrusher_the_mountain(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _scheduler.CancelAll();
        _allies.clear();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        static uint32 const allyEntries[] = { NPC_KURDRAN_WILDHAMMER_SKULLCRUSHER, NPC_WARLORD_ZAELA_SKULLCRUSHER, NPC_MASTER_MATHIAS_SHAW_SKULLCRUSHER,
            NPC_GARONA_HALFORCEN_SKULLCRUSHER, NPC_CASSIUS_THE_WHITE_SKULLCRUSHER };

        for (uint32 entry : allyEntries)
        {
            if (Creature* ally = me->FindNearestCreature(entry, 60.0f))
            {
                _allies.push_back(ally->GetGUID());
                ally->AI()->AttackStart(me);
                if (entry == NPC_KURDRAN_WILDHAMMER_SKULLCRUSHER || entry == NPC_WARLORD_ZAELA_SKULLCRUSHER)
                    AddThreat(ally, 5000000.0f);
            }
        }

        _scheduler.Schedule(3s, [this](TaskContext context)
        {
            // Everybody has to survive the first blow
            for (Player* player : GetFighters())
                player->KnockbackFrom(me->GetPositionX(), me->GetPositionY(), 10.0f, 15.0f);

            context.Schedule(5s, [this](TaskContext /*context*/)
            {
                for (Player* player : GetFighters())
                    player->KilledMonsterCredit(NPC_SURVIVE_THE_BACKHAND_CREDIT);
            });
        })
        .Schedule(10s, [this](TaskContext context)
        {
            for (ObjectGuid const& guid : _allies)
            {
                Creature* ally = ObjectAccessor::GetCreature(*me, guid);
                if (!ally || !ally->IsAlive() || !me->IsAlive())
                    continue;

                ally->SetFullHealth();
                if (ally->GetVictim() != me)
                    ally->AI()->AttackStart(me);

                Unit::DealDamage(ally, me, uint32(me->CountPctFromMaxHealth(1) / 3));
            }

            context.Repeat(2s);
        });
    }

    void JustDied(Unit* /*killer*/) override
    {
        // The allies do most of the damage, the players get the credit in any case
        for (Player* player : GetFighters())
        {
            player->KilledMonsterCredit(NPC_SURVIVE_THE_BACKHAND_CREDIT);
            player->KilledMonsterCredit(NPC_SKULLCRUSHER_THE_MOUNTAIN);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _scheduler.Update(diff);
        DoMeleeAttackIfReady();
    }

private:
    std::vector<Player*> GetFighters() const
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 80.0f);
        players.erase(std::remove_if(players.begin(), players.end(), [](Player const* player)
        {
            return !player->IsAlive() || (player->GetQuestStatus(QUEST_SKULLCRUSHER_ALLIANCE) != QUEST_STATUS_INCOMPLETE
                && player->GetQuestStatus(QUEST_SKULLCRUSHER_HORDE) != QUEST_STATUS_INCOMPLETE);
        }), players.end());
        return players;
    }

    TaskScheduler _scheduler;
    std::vector<ObjectGuid> _allies;
};

enum JulakDoom
{
    // Spells
    SPELL_MASSIVE_SHOCKWAVE             = 93610,
    SPELL_BLACK_BREATH                  = 93611,
    SPELL_BLACK_BREATH_PERIODIC         = 94635,
    SPELL_DARK_WHISPERS                 = 93621,
    SPELL_CAPTIVATING_GAZE_TARGETING    = 94682,
    SPELL_CAPTIVATING_GAZE_FORCE_BEAM   = 94664,
    SPELL_CAPTIVATING_GAZE_PERIODIC     = 94662,

    // Events
    EVENT_MASSIVE_SHOCKWAVE             = 1,
    EVENT_BLACK_BREATH,
    EVENT_DARK_WHISPERS,
    EVENT_CAPTIVATING_GAZE,

    // Creatures
    NPC_MESMERIZING_GAZE                = 50464,
    NPC_BLACK_BREATH                    = 51247
};

struct npc_th_julak_doom : public ScriptedAI
{
    npc_th_julak_doom(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        // Every second pool of the Black Breath comes together with a Massive Shockwave. The rhythm of the breath and of the gaze is an estimate
        _events.ScheduleEvent(EVENT_BLACK_BREATH, 9s + 500ms);
        _events.ScheduleEvent(EVENT_MASSIVE_SHOCKWAVE, 10s);
        _events.ScheduleEvent(EVENT_CAPTIVATING_GAZE, 15s);
        _events.ScheduleEvent(EVENT_DARK_WHISPERS, 40s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        RemoveSummons();
        ScriptedAI::EnterEvadeMode(why);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        RemoveSummons();
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        if (summon->GetEntry() == NPC_BLACK_BREATH)
        {
            summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
            summon->CastSpell(summon, SPELL_BLACK_BREATH_PERIODIC, true);
        }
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

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MASSIVE_SHOCKWAVE:
                    DoCastAOE(SPELL_MASSIVE_SHOCKWAVE);
                    _events.Repeat(28s + 500ms);
                    break;
                case EVENT_BLACK_BREATH:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 60.0f, true))
                        DoCast(target, SPELL_BLACK_BREATH);
                    _events.Repeat(14s + 250ms);
                    break;
                case EVENT_DARK_WHISPERS:
                    DoCastAOE(SPELL_DARK_WHISPERS);
                    _events.Repeat(40s);
                    break;
                case EVENT_CAPTIVATING_GAZE:
                    DoCastAOE(SPELL_CAPTIVATING_GAZE_TARGETING);
                    _events.Repeat(25s);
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
    void RemoveSummons()
    {
        _summons.DespawnAll();

        // The gaze belongs to the player who is followed by it
        std::vector<Creature*> gazes;
        me->GetCreatureListWithEntryInGrid(gazes, NPC_MESMERIZING_GAZE, 200.0f);
        for (Creature* gaze : gazes)
            gaze->DespawnOrUnsummon();
    }

    EventMap _events;
    SummonList _summons;
};

// 50464 - Mesmerizing Gaze
struct npc_th_mesmerizing_gaze : public NullCreatureAI
{
    npc_th_mesmerizing_gaze(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _targetGUID = summoner->GetGUID();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(true);
        DoCastSelf(SPELL_CAPTIVATING_GAZE_PERIODIC, true);
        // The head of Julak-Doom (50091), a passenger of his body, focuses the beam on the gaze
        DoCastAOE(SPELL_CAPTIVATING_GAZE_FORCE_BEAM, true);

        _scheduler.Schedule(500ms, [this](TaskContext context)
        {
            Unit* target = ObjectAccessor::GetUnit(*me, _targetGUID);
            if (!target || !target->IsAlive())
            {
                me->GetMotionMaster()->Clear();
                me->StopMoving();
                return;
            }

            me->GetMotionMaster()->MovePoint(POINT_NONE, target->GetPosition());
            context.Repeat(500ms);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _targetGUID;
};

// 93612 - Black Breath
class spell_th_julak_doom_black_breath : public SpellScript
{
    // The client data has a radius of 100 yards, the players of the time saw the damage up to about 10 yards outside of the visible pool
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([caster = GetCaster()](WorldObject const* target)
        {
            return caster->GetExactDist2d(target) > MaxDistance;
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_th_julak_doom_black_breath::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }

    static constexpr float MaxDistance = 15.0f;
};

// 93621 - Dark Whispers
class spell_th_julak_doom_dark_whispers : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (!_selected)
        {
            _selected = true;

            // Two or three players near him fall under his control, never the one he attacks: a lone player would end the fight that way
            // Nobody can be charmed on a mount or a vehicle, he would only get the triple damage of the aura
            Unit const* victim = GetCaster()->GetVictim();
            targets.remove_if([victim](WorldObject const* target)
            {
                Player const* player = target->ToPlayer();
                return !player || player == victim || player->IsCharmed() || player->IsMounted() || player->GetVehicle();
            });

            // While he attacks a pet or a totem somebody has to stay free as well: a lone hunter would kill his own pet
            std::size_t count = urand(2, 3);
            if (!victim || victim->GetTypeId() != TYPEID_PLAYER)
                count = std::min(count, targets.empty() ? 0 : targets.size() - 1);

            Trinity::Containers::RandomResize(targets, count);
            _targets = targets;
        }
        else
            targets = _targets;
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_th_julak_doom_dark_whispers::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }

    std::list<WorldObject*> _targets;
    bool _selected = false;
};

class spell_th_julak_doom_dark_whispers_AuraScript : public AuraScript
{
    bool CheckProc(ProcEventInfo& /*eventInfo*/)
    {
        return GetTarget()->HealthBelowPct(90);
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Remove();
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_th_julak_doom_dark_whispers_AuraScript::CheckProc);
        OnProc.Register(&spell_th_julak_doom_dark_whispers_AuraScript::HandleProc);
    }
};

// 94682 - Captivating Gaze
class spell_th_julak_doom_captivating_gaze : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target)
        {
            Player const* player = target->ToPlayer();
            return !player || player->IsCharmed();
        });

        if (targets.size() > 1)
            targets.remove(GetCaster()->GetVictim());

        if (targets.size() > 1)
            Trinity::Containers::RandomResize(targets, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_th_julak_doom_captivating_gaze::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};
}

void AddSC_twilight_highlands()
{
    using namespace TwilightHighlands;
    RegisterCreatureAI(npc_th_gurgthock);
    RegisterCreatureAI(npc_th_lord_geoffery_tulvan);
    RegisterCreatureAI(npc_th_emberscar_the_devourer);
    RegisterCreatureAI(npc_th_pool_of_lava);
    RegisterCreatureAI(npc_skullcrusher_the_mountain);
    RegisterSpellScript(spell_th_pool_of_lava);
    RegisterSpellScript(spell_th_magmatic_fault);
    RegisterSpellScript(spell_th_grab_targeting);
    RegisterSpellScript(spell_th_charge);
    RegisterSpellScript(spell_th_brawler_explosion);
    RegisterSpellScript(spell_th_poison);
    RegisterCreatureAI(npc_th_julak_doom);
    RegisterCreatureAI(npc_th_mesmerizing_gaze);
    RegisterSpellScript(spell_th_julak_doom_black_breath);
    RegisterSpellAndAuraScriptPair(spell_th_julak_doom_dark_whispers, spell_th_julak_doom_dark_whispers_AuraScript);
    RegisterSpellScript(spell_th_julak_doom_captivating_gaze);
}
