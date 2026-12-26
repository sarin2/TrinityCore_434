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

#include "well_of_eternity.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

#include <array>

namespace WellOfEternity::QueenAzshara
{
enum Spells
{
    // Queen Azshara
    SPELL_SERVANT_OF_THE_QUEEN  = 102334,
    SPELL_TOTAL_OBEDIENCE       = 103241,
    SPELL_ENCOUNTER_CREDIT      = 94981,

    // Hand of the Queen
    SPELL_PUPPET_CROSS          = 102310,
    SPELL_PUPPET_STRING_1       = 102312,
    SPELL_PUPPET_STRING_2       = 102315,
    SPELL_PUPPET_STRING_3       = 102318,
    SPELL_PUPPET_STRING_4       = 102319,

    // Enchanted Magus (Fire)
    SPELL_FIRE_CHANNEL          = 110494,
    SPELL_FIREBALL              = 102265,
    SPELL_FIREBOMB              = 102482,
    SPELL_BLASTWAVE             = 102483,

    // Enchanted Magus (Frost)
    SPELL_FROST_CHANNEL         = 110492,
    SPELL_ICE_FLING             = 102478,
    SPELL_COLDFLAME             = 102465,
    SPELL_COLDFLAME_DAMAGE      = 102466,
    SPELL_BLADES_OF_ICE         = 102467,

    // Enchanted Magus (Arcane)
    SPELL_ARCANE_CHANNEL        = 110495,
    SPELL_ARCANE_SHOCK          = 102463,

    // Arcane Circle
    SPELL_ARCANE_BOMB           = 102455,
    SPELL_ARCANE_BOMB_VISUAL    = 102460
};

enum Events
{
    // Queen Azshara
    EVENT_CHECK_PLAYERS = 1,
    EVENT_CALL_MAGI,
    EVENT_ACTIVATE_MAGI,
    EVENT_SERVANT_OF_THE_QUEEN,
    EVENT_TOTAL_OBEDIENCE,
    EVENT_OUTRO_1,
    EVENT_OUTRO_2,
    EVENT_OUTRO_3,
    EVENT_OUTRO_4,
    EVENT_OUTRO_5,

    // Enchanted Magus
    EVENT_SEARCH_TARGET,
    EVENT_FIREBALL,
    EVENT_FIREBOMB,
    EVENT_BLASTWAVE,
    EVENT_ICE_FLING,
    EVENT_COLDFLAME,
    EVENT_BLADES_OF_ICE,
    EVENT_ARCANE_SHOCK,
    EVENT_ARCANE_BOMB,

    // Arcane Circle
    EVENT_DROP_BOMB,
    EVENT_DETONATE
};

enum Texts
{
    // Queen Azshara
    SAY_AGGRO                   = 0,
    SAY_CALL_MAGI               = 2,
    SAY_SERVANT_OF_THE_QUEEN    = 3,
    SAY_TOTAL_OBEDIENCE         = 4,
    SAY_STRUCK_1                = 5,
    SAY_STRUCK_2                = 6,
    SAY_STRUCK_3                = 7,
    SAY_SLAY                    = 8,
    SAY_OUTRO_1                 = 9,
    SAY_OUTRO_2                 = 10,
    SAY_OUTRO_3                 = 11,
    EMOTE_TOTAL_OBEDIENCE       = 12,

    // Shadowbat
    SAY_SHADOWBAT               = 0,

    // Enchanted Magus
    SAY_MAGUS_CALLED            = 0
};

constexpr float RoomDistance        = 100.0f;
constexpr uint8 MagusCount          = 6;
constexpr uint8 MagusCountPerCall   = 2;
constexpr float ColdflameStep       = 2.5f;

// Her Shadowbat waits above the terrace
Position const ShadowbatLandPosition    = { 3455.0f, -5246.0f, 231.5f, 4.56f };
Position const ShadowbatLeavePosition   = { 3400.0f, -5380.0f, 270.0f, 4.2f };

struct boss_queen_azshara : public BossAI
{
    boss_queen_azshara(Creature* creature) : BossAI(creature, BOSS_QUEEN_AZSHARA),
        _calledMagi(0), _defeatedMagi(0), _strikeCount(0), _strikeTextTimer(0), _defeated(false), _strikeTexts({ SAY_STRUCK_1, SAY_STRUCK_2, SAY_STRUCK_3 }) { }

    void InitializeAI() override
    {
        SetCombatMovement(false);
        BossAI::InitializeAI();
    }

    void Reset() override
    {
        if (_defeated)
            return;

        _Reset();
        _calledMagi = 0;
        _defeatedMagi = 0;
        _strikeCount = 0;
        _strikeTextTimer = 0;
        Trinity::Containers::RandomShuffle(_strikeTexts);
    }

    // Azshara neither fights nor moves herself
    void AttackStart(Unit* /*victim*/) override { }

    void JustEngagedWith(Unit* who) override
    {
        if (_defeated)
            return;

        events.Reset();
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        PickMagi();
        events.ScheduleEvent(EVENT_CHECK_PLAYERS, 1s);
        events.ScheduleEvent(EVENT_CALL_MAGI, 9s);
        events.ScheduleEvent(EVENT_SERVANT_OF_THE_QUEEN, 24s);
        events.ScheduleEvent(EVENT_TOTAL_OBEDIENCE, 46s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_defeated)
            return;

        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        ReleasePlayers();
        ResetMagi();
        _EnterEvadeMode(why);
        _DespawnAtEvade(30s);
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        damage = 0;
        if (!me->IsEngaged() || _defeated || _strikeTextTimer || !attacker || !attacker->IsControlledByPlayer() || _strikeCount >= _strikeTexts.size())
            return;

        Talk(_strikeTexts[_strikeCount]);
        ++_strikeCount;
        _strikeTextTimer = 15 * IN_MILLISECONDS;
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        // Total Obedience has no interrupt flag in the client data, but players are supposed to interrupt it
        if (spellInfo->HasEffect(SPELL_EFFECT_INTERRUPT_CAST))
            if (Spell* spell = me->GetCurrentSpell(CURRENT_GENERIC_SPELL))
                if (spell->GetSpellInfo()->Id == SPELL_TOTAL_OBEDIENCE)
                    me->InterruptSpell(CURRENT_GENERIC_SPELL);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (summon->GetEntry() != NPC_HAND_OF_THE_QUEEN)
            return;

        if (Player* player = ObjectAccessor::GetPlayer(*me, summon->AI()->GetGUID()))
            player->RemoveAurasDueToSpell(SPELL_SERVANT_OF_THE_QUEEN);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_MAGUS_DIED:
                ++_defeatedMagi;
                if (_defeatedMagi >= MagusCount)
                    Defeated();
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        events.Update(diff);
        _strikeTextTimer = _strikeTextTimer > diff ? _strikeTextTimer - diff : 0;

        if (me->HasUnitState(UNIT_STATE_CASTING) && !_defeated)
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_PLAYERS:
                    if (!IsPlayerNearby(RoomDistance))
                    {
                        EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                        return;
                    }
                    events.Repeat(1s);
                    break;
                case EVENT_CALL_MAGI:
                    if (_calledMagi >= _magi.size())
                        break;
                    // The calls do not wait for the death of the previous magi
                    Talk(SAY_CALL_MAGI);
                    events.ScheduleEvent(EVENT_ACTIVATE_MAGI, _calledMagi ? 5s : 8s);
                    events.Repeat(_calledMagi ? 36s : 43s);
                    break;
                case EVENT_ACTIVATE_MAGI:
                    ActivateMagi();
                    break;
                case EVENT_SERVANT_OF_THE_QUEEN:
                    CastServantOfTheQueen();
                    events.Repeat(60s);
                    break;
                case EVENT_TOTAL_OBEDIENCE:
                    Talk(EMOTE_TOTAL_OBEDIENCE);
                    Talk(SAY_TOTAL_OBEDIENCE);
                    DoCastAOE(SPELL_TOTAL_OBEDIENCE);
                    events.Repeat(70s);
                    break;
                case EVENT_OUTRO_1:
                    Talk(SAY_OUTRO_2);
                    if (Creature* shadowbat = GetShadowbat())
                    {
                        shadowbat->setActive(true);
                        shadowbat->GetMotionMaster()->MovePoint(0, ShadowbatLandPosition, false);
                    }
                    events.ScheduleEvent(EVENT_OUTRO_2, 4s);
                    break;
                case EVENT_OUTRO_2:
                    if (Creature* shadowbat = GetShadowbat())
                        shadowbat->AI()->Talk(SAY_SHADOWBAT);
                    events.ScheduleEvent(EVENT_OUTRO_3, 6s);
                    break;
                case EVENT_OUTRO_3:
                    Talk(SAY_OUTRO_3);
                    instance->SetData(DATA_BRONZE_DRAKES, 1);
                    events.ScheduleEvent(EVENT_OUTRO_4, 5s);
                    break;
                case EVENT_OUTRO_4:
                    if (Creature* shadowbat = GetShadowbat())
                    {
                        me->EnterVehicle(shadowbat, 0);
                        shadowbat->GetMotionMaster()->MovePoint(0, ShadowbatLeavePosition, false);
                    }
                    events.ScheduleEvent(EVENT_OUTRO_5, 5s);
                    break;
                case EVENT_OUTRO_5:
                    if (Creature* shadowbat = GetShadowbat())
                        shadowbat->DespawnOrUnsummon(0ms, 7 * 24h);
                    me->DespawnOrUnsummon(0ms, 7 * 24h);
                    return;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }
    }

private:
    bool IsPlayerNearby(float distance) const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDistInMap(me, distance))
                    return true;

        return false;
    }

    std::vector<Creature*> GetMagi() const
    {
        std::vector<Creature*> magi;
        for (uint32 entry : { NPC_ENCHANTED_MAGUS_FIRE, NPC_ENCHANTED_MAGUS_FROST, NPC_ENCHANTED_MAGUS_ARCANE })
        {
            std::vector<Creature*> creatures;
            me->GetCreatureListWithEntryInGrid(creatures, entry, RoomDistance);
            magi.insert(magi.end(), creatures.begin(), creatures.end());
        }

        return magi;
    }

    // Every call sends two magi of different schools
    void PickMagi()
    {
        std::array<GuidVector, 3> magiBySchool;
        for (Creature* magus : GetMagi())
            magiBySchool[magus->GetEntry() - NPC_ENCHANTED_MAGUS_FIRE].push_back(magus->GetGUID());

        std::array<uint8, 3> schools = { 0, 1, 2 };
        Trinity::Containers::RandomShuffle(schools);

        _magi.clear();
        for (std::pair<uint8, uint8> const& call : { std::pair<uint8, uint8>(0, 1), std::pair<uint8, uint8>(2, 0), std::pair<uint8, uint8>(1, 2) })
        {
            for (uint8 index : { call.first, call.second })
            {
                GuidVector& magi = magiBySchool[schools[index]];
                if (magi.empty())
                    continue;

                _magi.push_back(magi.back());
                magi.pop_back();
            }
        }
    }

    Creature* GetShadowbat() const
    {
        return me->FindNearestCreature(NPC_SHADOWBAT_OF_THE_HIGHGUARD, 200.0f);
    }

    void ActivateMagi()
    {
        for (uint8 i = 0; i < MagusCountPerCall && _calledMagi < _magi.size(); ++i, ++_calledMagi)
            if (Creature* magus = ObjectAccessor::GetCreature(*me, _magi[_calledMagi]))
                if (magus->IsAIEnabled())
                    magus->AI()->DoAction(ACTION_ACTIVATE_MAGUS);
    }

    void ResetMagi()
    {
        for (Creature* magus : GetMagi())
        {
            if (!magus->IsAlive())
                magus->Respawn(true);
            else if (magus->IsAIEnabled())
                magus->AI()->DoAction(ACTION_RESET_MAGUS);
        }
    }

    void CastServantOfTheQueen()
    {
        std::vector<Player*> players;
        uint32 playerCount = 0;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (!player || !player->IsAlive() || player->IsGameMaster() || !player->IsWithinDistInMap(me, RoomDistance))
                continue;

            ++playerCount;
            if (!player->IsCharmed() && !player->GetVehicle() && !player->HasAura(SPELL_SERVANT_OF_THE_QUEEN) && !player->HasAura(SPELL_TOTAL_OBEDIENCE))
                players.push_back(player);
        }

        // Never control the last free player
        if (players.empty() || playerCount < 2 || players.size() < 2)
            return;

        Player* player = Trinity::Containers::SelectRandomContainerElement(players);
        Talk(SAY_SERVANT_OF_THE_QUEEN, player);
        if (!me->AddAura(SPELL_SERVANT_OF_THE_QUEEN, player))
            return;

        Position position = player->GetPosition();
        position.m_positionZ += 6.0f;
        if (Creature* hand = me->SummonCreature(NPC_HAND_OF_THE_QUEEN, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 2s))
            hand->AI()->SetGUID(player->GetGUID());
    }

    void ReleasePlayers()
    {
        me->InterruptNonMeleeSpells(true);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_SERVANT_OF_THE_QUEEN);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_TOTAL_OBEDIENCE);
        summons.DespawnAll();
    }

    void Defeated()
    {
        _defeated = true;
        events.Reset();
        ReleasePlayers();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        me->SetImmuneToAll(true, false);
        me->CombatStop(true);
        Talk(SAY_OUTRO_1);

        DoCastAOE(SPELL_ENCOUNTER_CREDIT, true);
        instance->UpdateEncounterStateForSpellCast(SPELL_ENCOUNTER_CREDIT, me);
        instance->SetBossState(BOSS_QUEEN_AZSHARA, DONE);
        events.ScheduleEvent(EVENT_OUTRO_1, 14s);
    }

    GuidVector _magi;
    uint8 _calledMagi;
    uint8 _defeatedMagi;
    uint8 _strikeCount;
    uint32 _strikeTextTimer;
    bool _defeated;
    std::array<uint8, 3> _strikeTexts;
};

struct npc_queen_azshara_enchanted_magus : public ScriptedAI
{
    npc_queen_azshara_enchanted_magus(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _active(false) { }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ACTIVATE_MAGUS:
                _active = true;
                me->RemoveAurasDueToSpell(SPELL_FIRE_CHANNEL);
                me->RemoveAurasDueToSpell(SPELL_FROST_CHANNEL);
                me->RemoveAurasDueToSpell(SPELL_ARCANE_CHANNEL);
                me->SetImmuneToAll(false);
                Talk(SAY_MAGUS_CALLED);
                ScheduleSpells();
                _events.ScheduleEvent(EVENT_SEARCH_TARGET, 1ms);
                break;
            case ACTION_RESET_MAGUS:
                _active = false;
                _events.Reset();
                me->SetImmuneToAll(true);
                ScriptedAI::EnterEvadeMode(EVADE_REASON_OTHER);
                break;
            default:
                break;
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (!_active)
            return;

        if (Creature* azshara = _instance->GetCreature(BOSS_QUEEN_AZSHARA))
            if (azshara->IsAIEnabled())
                azshara->AI()->DoAction(ACTION_MAGUS_DIED);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_active)
        {
            ScriptedAI::EnterEvadeMode(why);
            return;
        }

        // Azshara decides about the end of the fight, just wait for the next target
        me->CombatStop(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        _events.RescheduleEvent(EVENT_SEARCH_TARGET, 1s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_active)
            return;

        _events.Update(diff);
        bool hasVictim = UpdateVictim();

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SEARCH_TARGET:
                    if (!me->GetVictim())
                    {
                        DoZoneInCombat();
                        if (Unit* target = SelectTarget(SELECT_TARGET_MINDISTANCE, 0, RoomDistance, true))
                            AttackStart(target);
                    }
                    _events.Repeat(1s);
                    break;
                case EVENT_FIREBALL:
                    if (hasVictim)
                        DoCastVictim(SPELL_FIREBALL);
                    _events.Repeat(3s);
                    break;
                case EVENT_FIREBOMB:
                    CastOnRandomPlayer(SPELL_FIREBOMB, 45.0f);
                    _events.Repeat(10s, 13s);
                    break;
                case EVENT_BLASTWAVE:
                    if (hasVictim)
                        DoCastSelf(SPELL_BLASTWAVE);
                    _events.Repeat(14s, 17s);
                    break;
                case EVENT_ICE_FLING:
                    if (hasVictim)
                        DoCastAOE(SPELL_ICE_FLING);
                    _events.Repeat(5s, 7s);
                    break;
                case EVENT_COLDFLAME:
                    CastOnRandomPlayer(SPELL_COLDFLAME, 30.0f);
                    _events.Repeat(12s, 15s);
                    break;
                case EVENT_BLADES_OF_ICE:
                    CastOnRandomPlayer(SPELL_BLADES_OF_ICE, 40.0f);
                    _events.Repeat(15s, 18s);
                    break;
                case EVENT_ARCANE_SHOCK:
                    if (hasVictim)
                        DoCastSelf(SPELL_ARCANE_SHOCK);
                    _events.Repeat(15s, 18s);
                    break;
                case EVENT_ARCANE_BOMB:
                    if (hasVictim)
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, RoomDistance, true))
                            me->SummonCreature(NPC_ARCANE_CIRCLE, target->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 8s);
                    _events.Repeat(8s, 10s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (hasVictim)
            DoMeleeAttackIfReady();
    }

private:
    void ScheduleSpells()
    {
        _events.Reset();
        switch (me->GetEntry())
        {
            case NPC_ENCHANTED_MAGUS_FIRE:
                _events.ScheduleEvent(EVENT_FIREBALL, 1s);
                _events.ScheduleEvent(EVENT_FIREBOMB, 6s);
                _events.ScheduleEvent(EVENT_BLASTWAVE, 12s);
                break;
            case NPC_ENCHANTED_MAGUS_FROST:
                _events.ScheduleEvent(EVENT_ICE_FLING, 2s);
                _events.ScheduleEvent(EVENT_COLDFLAME, 6s);
                _events.ScheduleEvent(EVENT_BLADES_OF_ICE, 11s);
                break;
            case NPC_ENCHANTED_MAGUS_ARCANE:
                _events.ScheduleEvent(EVENT_ARCANE_BOMB, 4s);
                _events.ScheduleEvent(EVENT_ARCANE_SHOCK, 10s);
                break;
            default:
                break;
        }
    }

    void CastOnRandomPlayer(uint32 spellId, float range)
    {
        if (!me->GetVictim())
            return;

        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, range, true))
            DoCast(target, spellId);
    }

    InstanceScript* _instance;
    EventMap _events;
    bool _active;
};

// Hovers above the controlled player, destroying it sets the player free
struct npc_queen_azshara_hand_of_the_queen : public NullCreatureAI
{
    npc_queen_azshara_hand_of_the_queen(Creature* creature) : NullCreatureAI(creature), _checkTimer(500) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        me->SetControlled(true, UNIT_STATE_ROOT);
    }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _playerGUID = guid;

        Player* player = ObjectAccessor::GetPlayer(*me, guid);
        if (!player)
            return;

        DoCastSelf(SPELL_PUPPET_CROSS, true);
        me->EnterVehicle(player, 0);
        for (uint32 spellId : { SPELL_PUPPET_STRING_1, SPELL_PUPPET_STRING_2, SPELL_PUPPET_STRING_3, SPELL_PUPPET_STRING_4 })
            DoCast(player, spellId, true);
    }

    ObjectGuid GetGUID(int32 /*id*/) const override
    {
        return _playerGUID;
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 500;
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsAlive() || !player->HasAura(SPELL_SERVANT_OF_THE_QUEEN))
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _playerGUID;
    uint32 _checkTimer;
};

struct npc_queen_azshara_arcane_circle : public NullCreatureAI
{
    npc_queen_azshara_arcane_circle(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetFaction(summoner->GetFaction());
        _events.ScheduleEvent(EVENT_DROP_BOMB, 1500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_DROP_BOMB:
                    DoCastSelf(SPELL_ARCANE_BOMB_VISUAL, true);
                    _events.ScheduleEvent(EVENT_DETONATE, 2s);
                    break;
                case EVENT_DETONATE:
                    DoCastAOE(SPELL_ARCANE_BOMB, true);
                    me->DespawnOrUnsummon(1s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
};

// 102478 - Ice Fling
class spell_queen_azshara_ice_fling : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Trinity::Containers::RandomResize(targets, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_queen_azshara_ice_fling::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 102465 - Coldflame
class spell_queen_azshara_coldflame : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_COLDFLAME_DAMAGE });
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        _origin = GetTarget()->GetPosition();
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        // The flames run in a straight line away from the caster
        float distance = ColdflameStep * aurEff->GetTickNumber();
        Position position = _origin;
        position.m_positionX += distance * std::cos(_origin.GetOrientation());
        position.m_positionY += distance * std::sin(_origin.GetOrientation());
        GetTarget()->UpdateGroundPositionZ(position.GetPositionX(), position.GetPositionY(), position.m_positionZ);
        GetTarget()->CastSpell(position, SPELL_COLDFLAME_DAMAGE, aurEff);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_queen_azshara_coldflame::HandleApply, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic.Register(&spell_queen_azshara_coldflame::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
    }

    Position _origin;
};
}

void AddSC_boss_queen_azshara()
{
    using namespace WellOfEternity;
    using namespace WellOfEternity::QueenAzshara;
    RegisterWellOfEternityCreatureAI(boss_queen_azshara);
    RegisterWellOfEternityCreatureAI(npc_queen_azshara_enchanted_magus);
    RegisterWellOfEternityCreatureAI(npc_queen_azshara_hand_of_the_queen);
    RegisterWellOfEternityCreatureAI(npc_queen_azshara_arcane_circle);
    RegisterSpellScript(spell_queen_azshara_ice_fling);
    RegisterSpellScript(spell_queen_azshara_coldflame);
}
