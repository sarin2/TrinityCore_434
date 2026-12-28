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
SDName: The_Black_Morass
SD%Complete: 95
SDComment: The appearance of the orcs in the closing scene is an estimate
SDCategory: Caverns of Time, The Black Morass
EndScriptData */

/* ContentData
npc_medivh_bm
npc_time_rift
spell_black_morass_corrupt_medivh
EndContentData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "the_black_morass.h"

namespace TheBlackMorass
{
enum MedivhBm
{
    SAY_ENTER                   = 0,                    //where does this belong?
    SAY_INTRO                   = 1,
    SAY_WEAK75                  = 2,
    SAY_WEAK50                  = 3,
    SAY_WEAK25                  = 4,
    SAY_DEATH                   = 5,
    SAY_WIN                     = 6,
    SAY_ORCS_ENTER              = 7,

    SAY_ORCS_ANSWER             = 0,

    SPELL_CHANNEL               = 31556,
    SPELL_PORTAL_RUNE           = 32570,                      //aura(portal on ground effect)

    SPELL_BLACK_CRYSTAL         = 32563,                      //aura
    SPELL_PORTAL_CRYSTAL        = 32564,                      //summon

    SPELL_BANISH_PURPLE         = 32566,                      //aura
    SPELL_BANISH_GREEN          = 32567,                      //aura

    SPELL_CORRUPT               = 31326,
    SPELL_CORRUPT_AEONUS        = 37853,

    SPELL_RIFT_CHANNEL          = 31387,

    NPC_COUNCIL_ENFORCER        = 17023
};

enum MedivhEvents
{
    EVENT_CHECK_SHIELD          = 1,

    // Closing scene
    EVENT_SAY_WIN,
    EVENT_ORCS_APPEAR,
    EVENT_SAY_ORCS_ENTER,
    EVENT_ORCS_ANSWER,
    EVENT_ORCS_LEAVE
};

struct ShieldWarning
{
    uint32 Percent;
    uint8 TextGroup;
};

ShieldWarning const ShieldWarnings[] =
{
    { 75, SAY_WEAK75 },
    { 50, SAY_WEAK50 },
    { 25, SAY_WEAK25 }
};

// The creatures of the waves in the order of their appearance
struct PortalWave
{
    uint32 PortalMob[4];
};

PortalWave const PortalWaves[] =
{
    { { NPC_INFINITE_ASSASIN,     NPC_INFINITE_WHELP,        NPC_INFINITE_CRONOMANCER, 0                    } },
    { { NPC_INFINITE_EXECUTIONER, NPC_INFINITE_CRONOMANCER,  NPC_INFINITE_WHELP,       NPC_INFINITE_ASSASIN } },
    { { NPC_INFINITE_EXECUTIONER, NPC_INFINITE_VANQUISHER,   NPC_INFINITE_CRONOMANCER, NPC_INFINITE_ASSASIN } }
};

constexpr float CorruptDistance = 25.0f;

constexpr uint32 OrcCount = 5;

Position const DarkPortalPosition = { -2091.0f, 7124.0f, 34.59f, 6.23f };
Position const OrcMeetingPosition = { -2042.0f, 7122.0f, 23.2f,  6.23f };

void SendToMedivh(Creature* creature, Creature* medivh)
{
    Position const pos = medivh->GetFirstCollisionPosition(frand(15.0f, 20.0f), medivh->GetRelativeAngle(creature) + frand(-0.4f, 0.4f));
    creature->SetHomePosition(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), pos.GetAngle(medivh));
    creature->SetWalk(true);
    creature->GetMotionMaster()->MovePoint(0, pos);
}

class npc_medivh_bm : public CreatureScript
{
public:
    npc_medivh_bm() : CreatureScript("npc_medivh_bm") { }

    struct npc_medivh_bmAI : public ScriptedAI
    {
        npc_medivh_bmAI(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _orcs(creature), _warnings(0)
        {
            // His attackers and the portals have to go on when the players are somewhere else
            me->setActive(true);
            // He lies there until he returns
            me->SetCorpseDelay(290);
        }

        void Reset() override
        {
            _events.Reset();
            _orcs.DespawnAll();
            _warnings = 0;

            me->RemoveAurasDueToSpell(SPELL_CHANNEL);
            DoCastSelf(SPELL_PORTAL_RUNE, true);
        }

        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_RESET_EVENT:
                    Reset();
                    break;
                case ACTION_FINISH_EVENT:
                    _events.Reset();
                    me->RemoveAurasDueToSpell(SPELL_CHANNEL);

                    _events.ScheduleEvent(EVENT_SAY_WIN, 9s);
                    // The moments of the orcs are estimates
                    _events.ScheduleEvent(EVENT_ORCS_APPEAR, 30s);
                    _events.ScheduleEvent(EVENT_SAY_ORCS_ENTER, 47s);
                    _events.ScheduleEvent(EVENT_ORCS_ANSWER, 59s);
                    _events.ScheduleEvent(EVENT_ORCS_LEAVE, 63s);
                    break;
                default:
                    break;
            }
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (who->GetTypeId() != TYPEID_PLAYER || !who->IsAlive() || !me->IsWithinDistInMap(who, 10.0f))
                return;

            if (_instance->GetData(DATA_EVENT) != NOT_STARTED)
                return;

            Talk(SAY_INTRO);
            DoCastSelf(SPELL_CHANNEL);
            _instance->SetData(DATA_EVENT, IN_PROGRESS);
            _events.ScheduleEvent(EVENT_CHECK_SHIELD, 1s);
        }

        void AttackStart(Unit* /*who*/) override { }

        void JustEngagedWith(Unit* /*who*/) override { }

        void JustSummoned(Creature* summon) override
        {
            if (summon->GetEntry() == NPC_COUNCIL_ENFORCER)
                _orcs.Summon(summon);
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            _orcs.Despawn(summon);
        }

        void JustDied(Unit* /*killer*/) override
        {
            _events.Reset();
            Talk(SAY_DEATH);
        }

        void UpdateAI(uint32 diff) override
        {
            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_CHECK_SHIELD:
                    {
                        uint32 const shield = _instance->GetData(DATA_SHIELD);
                        if (!shield)
                        {
                            me->KillSelf();
                            return;
                        }

                        uint8 const warnings = _warnings;
                        while (_warnings < std::size(ShieldWarnings) && shield <= ShieldWarnings[_warnings].Percent)
                            ++_warnings;
                        if (_warnings != warnings)
                            Talk(ShieldWarnings[_warnings - 1].TextGroup);

                        AttackShield();
                        _events.Repeat(1s);
                        break;
                    }
                    case EVENT_SAY_WIN:
                        Talk(SAY_WIN);
                        _instance->DoUpdateWorldState(WORLD_STATE_BM, 0);
                        break;
                    case EVENT_ORCS_APPEAR:
                        for (uint32 i = 0; i < OrcCount; ++i)
                        {
                            float const offset = 2.5f * (float(i) - (OrcCount - 1) / 2.0f);
                            Position pos = DarkPortalPosition;
                            pos.m_positionY += offset;
                            if (Creature* orc = me->SummonCreature(NPC_COUNCIL_ENFORCER, pos, TEMPSUMMON_TIMED_DESPAWN, 60000))
                            {
                                orc->SetWalk(true);
                                orc->GetMotionMaster()->MovePoint(0, OrcMeetingPosition.GetPositionX(), OrcMeetingPosition.GetPositionY() + offset, OrcMeetingPosition.GetPositionZ());
                            }
                        }
                        break;
                    case EVENT_SAY_ORCS_ENTER:
                        Talk(SAY_ORCS_ENTER);
                        break;
                    case EVENT_ORCS_ANSWER:
                        if (!_orcs.empty())
                            if (Creature* orc = ObjectAccessor::GetCreature(*me, *_orcs.begin()))
                                orc->AI()->Talk(SAY_ORCS_ANSWER);
                        break;
                    case EVENT_ORCS_LEAVE:
                        for (ObjectGuid const& guid : _orcs)
                            if (Creature* orc = ObjectAccessor::GetCreature(*me, guid))
                            {
                                orc->SetWalk(false);
                                orc->GetMotionMaster()->MovePoint(0, DarkPortalPosition.GetPositionX(), orc->GetPositionY() + 2.0f, DarkPortalPosition.GetPositionZ());
                                orc->DespawnOrUnsummon(8s);
                            }
                        break;
                    default:
                        break;
                }
            }
        }

    private:
        // Everything that is not in a fight comes to him and channels on the shield
        void AttackShield()
        {
            for (uint32 entry : { NPC_INFINITE_ASSASIN, NPC_INFINITE_WHELP, NPC_INFINITE_CRONOMANCER, NPC_INFINITE_EXECUTIONER, NPC_INFINITE_VANQUISHER, NPC_AEONUS })
            {
                std::list<Creature*> attackers;
                me->GetCreatureListWithEntryInGrid(attackers, entry, 250.0f);
                for (Creature* attacker : attackers)
                {
                    if (!attacker->IsAlive() || attacker->IsInCombat() || attacker->isMoving() || attacker->HasUnitState(UNIT_STATE_EVADE | UNIT_STATE_CASTING | UNIT_STATE_LOST_CONTROL | UNIT_STATE_NOT_MOVE))
                        continue;

                    if (attacker->IsWithinDistInMap(me, CorruptDistance))
                        attacker->CastSpell(me, entry == NPC_AEONUS ? SPELL_CORRUPT_AEONUS : SPELL_CORRUPT);
                    else
                        SendToMedivh(attacker, me);
                }
            }
        }

        InstanceScript* _instance;
        EventMap _events;
        SummonList _orcs;
        uint8 _warnings;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetBlackMorassAI<npc_medivh_bmAI>(creature);
    }
};

class npc_time_rift : public CreatureScript
{
public:
    npc_time_rift() : CreatureScript("npc_time_rift") { }

    struct npc_time_riftAI : public ScriptedAI
    {
        npc_time_riftAI(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _waveTimer(15000), _waveIndex(0)
        {
            uint32 const portalCount = _instance->GetData(DATA_PORTAL_COUNT);
            if (portalCount < 6)
                _waveId = 0;
            else if (portalCount <= 12)
                _waveId = 1;
            else
                _waveId = 2;
        }

        void AttackStart(Unit* /*who*/) override { }

        void JustEngagedWith(Unit* /*who*/) override { }

        void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
        {
            _guardGUID = guid;
        }

        void UpdateAI(uint32 diff) override
        {
            // The rift stays open as long as its guard lives
            Creature* guard = ObjectAccessor::GetCreature(*me, _guardGUID);
            if (!guard || !guard->IsAlive())
            {
                me->KillSelf();
                return;
            }

            if (!me->IsNonMeleeSpellCast(false) && !guard->IsInEvadeMode())
                DoCast(guard, SPELL_RIFT_CHANNEL);

            if (_waveTimer <= diff)
            {
                SummonWave();
                _waveTimer = 15000;
            }
            else
                _waveTimer -= diff;
        }

    private:
        void SummonWave()
        {
            PortalWave const& wave = PortalWaves[_waveId];
            if (_waveIndex >= std::size(wave.PortalMob) || !wave.PortalMob[_waveIndex])
                _waveIndex = 0;

            uint32 const entry = wave.PortalMob[_waveIndex++];
            for (uint32 i = 0; i < (entry == NPC_INFINITE_WHELP ? 3u : 1u); ++i)
                SummonAttacker(entry);
        }

        void SummonAttacker(uint32 entry)
        {
            Creature* medivh = _instance->GetCreature(DATA_MEDIVH);
            if (!medivh || !medivh->IsAlive())
                return;

            Position pos = me->GetRandomNearPosition(10.0f);
            // The first rift is not at ground level
            pos.m_positionZ = std::max(me->GetMap()->GetHeight(me->GetPhaseShift(), pos.GetPositionX(), pos.GetPositionY(), MAX_HEIGHT), me->GetMap()->GetWaterLevel(me->GetPhaseShift(), pos.GetPositionX(), pos.GetPositionY()));

            if (Creature* attacker = me->SummonCreature(entry, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30000))
            {
                // They ignore the players until they are attacked
                attacker->setActive(true);
                attacker->SetReactState(REACT_DEFENSIVE);
                SendToMedivh(attacker, medivh);
            }
        }

        InstanceScript* _instance;
        ObjectGuid _guardGUID;
        uint32 _waveTimer;
        uint8 _waveId;
        uint8 _waveIndex;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetBlackMorassAI<npc_time_riftAI>(creature);
    }
};

// 31326, 37853 - Corrupt Medivh
class spell_black_morass_corrupt_medivh : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        if (InstanceScript* instance = GetTarget()->GetInstanceScript())
            instance->SetData(DATA_SHIELD, 1);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_black_morass_corrupt_medivh::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};
}

void AddSC_the_black_morass()
{
    using namespace TheBlackMorass;
    new npc_medivh_bm();
    new npc_time_rift();
    RegisterSpellScript(spell_black_morass_corrupt_medivh);
}
