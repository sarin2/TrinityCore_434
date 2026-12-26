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
 * Events of patch 4.2 in Mount Hyjal and on the Molten Front that decide about these achievements:
 * 5868 And the Meek Shall Inherit Kalimdor, 5869 Infernal Ambassadors,
 * 5871 Master of the Molten Flow, 5873 Ready for Raiding II
 */

#include "ScriptMgr.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace FirelandsInvasion
{
enum Creatures
{
    NPC_CLIMBING_TREE               = 40190,
    NPC_SOFT_TARGET                 = 40242,
    NPC_TREETOP                     = 40250,
    NPC_THOSE_BEARS_CREDIT          = 40284,
    NPC_CORE_HOUND                  = 46910,
    NPC_CHILD_OF_TORTOLLA           = 52177,
    NPC_FLAME_TERROR                = 52219,
    NPC_NEMESIS                     = 52383,
    NPC_GALENGES                    = 52399,
    NPC_SPIRIT_OF_MALORNE_STAG      = 52401,
    NPC_TOOGA                       = 52425,
    NPC_RAGING_INVADER              = 52557,
    NPC_MILLAGAZOR                  = 52649,
    NPC_SOFT_TARGET_FIRELANDS       = 52687,
    NPC_PYRACHNIS                   = 52749,
    NPC_LYLAGAR                     = 52766,
    NPC_CHARRED_FLAMEWAKER          = 52791,
    NPC_BRIMSTONE_DESTROYER         = 52794,
    NPC_ANCIENT_CHARSCALE           = 53055,
    NPC_LYLAGAR_BREATH_LEFT         = 53057,
    NPC_WITHERBRANCH                = 53074,
    NPC_FLAMEWAKER_SHAMAN           = 53093,
    NPC_THISALEE_CROW               = 53481,
    NPC_CINDERWEB_QUEEN             = 53759,
    NPC_ANCIENT_SMOLDERING_BEHEMOTH = 53771,
    NPC_DEVOUT_HARBINGER            = 53834,
    NPC_CREEPING_INFERNO            = 53862,
    NPC_ANCIENT_FIRELORD            = 53864
};

enum Spells
{
    // Criteria spells, the last three do not exist in the client
    SPELL_CREDIT_ANGRY_LITTLE_ACORN     = 100964,
    SPELL_CREDIT_FLAME_WAVE             = 100992,
    SPELL_CREDIT_CHILD_OF_TORTOLLA      = 98102,
    SPELL_CREDIT_GALENGES               = 100979,
    SPELL_CREDIT_HYJAL_BEAR_CUB         = 101181,

    // Lylagar
    SPELL_BREATH_OF_LYLAGAR_LEFT        = 98106,
    SPELL_BREATH_OF_LYLAGAR_LEFT_FIRE   = 98107,
    SPELL_BREATH_OF_LYLAGAR_RIGHT       = 98110,
    SPELL_BREATH_OF_LYLAGAR_RIGHT_FIRE  = 98111,

    // Millagazor
    SPELL_FIREBALL                      = 98711,
    SPELL_GOUT_OF_FLAME                 = 98705,
    SPELL_SHOWER_OF_FLAME               = 98036,

    // Pyrachnis
    SPELL_BOILING_POISON_SHOT           = 97515,
    SPELL_POISON_EXPLOSION              = 97516,

    // Nemesis
    SPELL_MOLTEN_FURY                   = 96917,
    SPELL_TOOGAS_SHELL                  = 96919,

    // Galenges
    SPELL_ANTLERS_OF_MALORNE            = 96960,
    SPELL_POWER_OF_MALORNE_SUMMON_STAG  = 96965,

    // Angry Little Squirrel
    SPELL_ANGRY_LITTLE_ACORN            = 96514,

    // Flamewakers of the Molten Flow
    SPELL_SNATCHED                      = 98169,
    SPELL_FLAME_WAVE_MISSILE            = 98206,
    SPELL_FLAME_WAVE                    = 98210,
    SPELL_FIERCE_BARRAGE                = 98369,
    SPELL_FIERCE_BARRAGE_MISSILE        = 98370,
    SPELL_FIERCE_BARRAGE_SURVIVAL       = 100995,

    // Lieutenants of Flame
    SPELL_SPEAR_THROW                   = 74868,
    SPELL_FLAME_SPOUT                   = 96413,
    SPELL_FLAME_SPIT                    = 99996,
    SPELL_FIERY_BOULDER                 = 100041,
    SPELL_CREEPING_INFERNO_AURA         = 100223,
    SPELL_INCINERATE                    = 100229,
    SPELL_CREEPING_INFERNO              = 100237,
    SPELL_FIRE_TORRENT                  = 100262
};

enum Misc
{
    DATA_SPECIAL_ATTACK_HIT             = 5869,

    ITEM_RESCUED_BEAR_CUB               = 54439,

    TREE_HIGHEST_SEAT                   = 3,

    MENU_TOOGA                          = 12762,

    QUEST_A_RITUAL_OF_FLAME             = 29195,
    QUEST_THE_SANCTUARY_MUST_NOT_FALL   = 29198,
    QUEST_LEYARA                        = 29200,
    QUEST_THROUGH_THE_GATES_OF_HELL     = 29201,
    CREDIT_A_RITUAL_OF_FLAME            = 52863,
    CREDIT_THE_SANCTUARY_MUST_NOT_FALL  = 52845,
    CREDIT_LEYARA                       = 53014,
    CREDIT_FOOTHOLD                     = 53370
};

// Height of the last branch above the foot of a Climbing Tree, taken from the spawns of the cubs
float constexpr TreetopHeight = 25.0f;

// Common part of the elite invaders and the Lieutenants of Flame. Remembers which players were hit by the attack that has to be avoided.
struct FirelandsEliteAI : public ScriptedAI
{
    FirelandsEliteAI(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
        _hitPlayers.clear();
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_SPECIAL_ATTACK_HIT)
            _hitPlayers.insert(guid);
    }

    bool HasHitPlayer(ObjectGuid const& guid) const { return _hitPlayers.find(guid) != _hitPlayers.end(); }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            HandleEvent(eventId);
            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

protected:
    virtual void HandleEvent(uint32 eventId) = 0;

    Player* SelectPlayerInRange(float minRange, float maxRange)
    {
        Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this, minRange, maxRange](Unit* unit)
        {
            return unit && unit->GetTypeId() == TYPEID_PLAYER && (minRange <= 0.0f || !me->IsWithinDistInMap(unit, minRange)) && me->IsWithinDistInMap(unit, maxRange);
        });
        return target ? target->ToPlayer() : nullptr;
    }

    EventMap _events;

private:
    GuidSet _hitPlayers;
};

// The breath and the infernos belong to a helper that was summoned by the elite
static void MarkSpecialAttackHit(Unit* attacker, Unit* victim)
{
    if (!attacker || !victim || victim->GetTypeId() != TYPEID_PLAYER)
        return;

    if (TempSummon* summon = attacker->ToTempSummon())
        if (Creature* summoner = summon->GetSummonerCreatureBase())
            attacker = summoner;

    if (Creature* elite = attacker->ToCreature())
        if (elite->IsAIEnabled())
            elite->AI()->SetGUID(victim->GetGUID(), DATA_SPECIAL_ATTACK_HIT);
}

static void CreditTappingPlayers(Creature* creature, uint32 spellId)
{
    std::list<Player*> players;
    creature->GetPlayerListInGrid(players, 100.0f);
    for (Player* player : players)
        if (creature->isTappedBy(player))
            player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, spellId, 0, 0, creature);
}

enum EliteTexts
{
    SAY_LYLAGAR_SUMMONED            = 0,

    SAY_MILLAGAZOR_SUMMONED         = 0,
    SAY_MILLAGAZOR_SHOWER           = 1,
    SAY_MILLAGAZOR_ESCAPE           = 2,
    SAY_MILLAGAZOR_ESCAPE_EMOTE     = 3,

    SAY_PYRACHNIS_POISON            = 0,

    SAY_NEMESIS_MOLTEN_FURY         = 0,

    SAY_GALENGES_SUMMONED           = 0,
    SAY_GALENGES_WEAKENED           = 1,
    SAY_GALENGES_RECOVERED          = 2,
    SAY_GALENGES_TAUNT              = 3
};

enum EliteEvents
{
    EVENT_ATTACK_SUMMONER           = 1,
    EVENT_BREATH_LEFT,
    EVENT_BREATH_RIGHT,
    EVENT_FIREBALL,
    EVENT_GOUT_OF_FLAME,
    EVENT_SHOWER_OF_FLAME,
    EVENT_BOILING_POISON_SHOT,
    EVENT_POISON_EXPLOSION,
    EVENT_MOLTEN_FURY,
    EVENT_SUMMON_STAG,
    EVENT_RECOVERED,
    EVENT_SPECIAL_ATTACK,
    EVENT_INCINERATE,
    EVENT_SUMMON_INFERNO,
    EVENT_FIRE_TORRENT,
    EVENT_FIRE_TORRENT_TICK
};

// 52766 - Lylagar
struct npc_lylagar : public FirelandsEliteAI
{
    npc_lylagar(Creature* creature) : FirelandsEliteAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Talk(SAY_LYLAGAR_SUMMONED);
        if (summoner)
            AttackStart(summoner);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_BREATH_LEFT, 10s);
    }

    void JustSummoned(Creature* summon) override
    {
        summon->SetReactState(REACT_PASSIVE);
        summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
        summon->CastSpell(summon, summon->GetEntry() == NPC_LYLAGAR_BREATH_LEFT ? SPELL_BREATH_OF_LYLAGAR_LEFT_FIRE : SPELL_BREATH_OF_LYLAGAR_RIGHT_FIRE,
            CastSpellExtraArgs(me->GetGUID()));
    }

protected:
    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_BREATH_LEFT:
                DoCastSelf(SPELL_BREATH_OF_LYLAGAR_LEFT);
                _events.ScheduleEvent(EVENT_BREATH_RIGHT, 18s);
                break;
            case EVENT_BREATH_RIGHT:
                DoCastSelf(SPELL_BREATH_OF_LYLAGAR_RIGHT);
                _events.ScheduleEvent(EVENT_BREATH_LEFT, 18s);
                break;
            default:
                break;
        }
    }
};

// 52649 - Millagazor
struct npc_millagazor : public FirelandsEliteAI
{
    npc_millagazor(Creature* creature) : FirelandsEliteAI(creature), _escaping(false) { }

    void Reset() override
    {
        FirelandsEliteAI::Reset();
        _escaping = false;
    }

    void IsSummonedBy(Unit* summoner) override
    {
        Talk(SAY_MILLAGAZOR_SUMMONED);
        if (summoner)
            AttackStart(summoner);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_FIREBALL, 2s);
        _events.ScheduleEvent(EVENT_GOUT_OF_FLAME, 6s);
        _events.ScheduleEvent(EVENT_SHOWER_OF_FLAME, 15s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_escaping && me->HealthBelowPctDamaged(30, damage))
        {
            _escaping = true;
            Talk(SAY_MILLAGAZOR_ESCAPE);
            Talk(SAY_MILLAGAZOR_ESCAPE_EMOTE);
        }
    }

protected:
    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_FIREBALL:
                DoCastVictim(SPELL_FIREBALL);
                _events.Repeat(4s);
                break;
            case EVENT_GOUT_OF_FLAME:
                if (Player* target = SelectPlayerInRange(0.0f, 30.0f))
                    DoCast(target, SPELL_GOUT_OF_FLAME);
                _events.Repeat(8s);
                break;
            case EVENT_SHOWER_OF_FLAME:
                if (Player* target = SelectPlayerInRange(0.0f, 30.0f))
                {
                    Talk(SAY_MILLAGAZOR_SHOWER, target);
                    DoCast(target, SPELL_SHOWER_OF_FLAME);
                }
                _events.Repeat(25s);
                break;
            default:
                break;
        }
    }

private:
    bool _escaping;
};

// 52749 - Pyrachnis
struct npc_pyrachnis : public FirelandsEliteAI
{
    npc_pyrachnis(Creature* creature) : FirelandsEliteAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner)
            AttackStart(summoner);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        Talk(SAY_PYRACHNIS_POISON);
        _events.ScheduleEvent(EVENT_BOILING_POISON_SHOT, 2s);
        _events.ScheduleEvent(EVENT_POISON_EXPLOSION, 12s);
    }

protected:
    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_BOILING_POISON_SHOT:
                DoCastVictim(SPELL_BOILING_POISON_SHOT);
                _events.Repeat(4s);
                break;
            case EVENT_POISON_EXPLOSION:
                DoCastSelf(SPELL_POISON_EXPLOSION);
                _events.Repeat(15s);
                break;
            default:
                break;
        }
    }
};

// 52383 - Nemesis
struct npc_nemesis : public FirelandsEliteAI
{
    npc_nemesis(Creature* creature) : FirelandsEliteAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner)
            AttackStart(summoner);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_MOLTEN_FURY, 15s);
    }

protected:
    void HandleEvent(uint32 eventId) override
    {
        if (eventId != EVENT_MOLTEN_FURY)
            return;

        Talk(SAY_NEMESIS_MOLTEN_FURY);
        DoCastSelf(SPELL_MOLTEN_FURY);
        // The shell lasts one second longer than the cast
        if (Creature* tooga = me->FindNearestCreature(NPC_TOOGA, 60.0f))
            tooga->CastSpell(tooga, SPELL_TOOGAS_SHELL, true);
        _events.Repeat(25s);
    }
};

// 52399 - Galenges
struct npc_galenges : public FirelandsEliteAI
{
    npc_galenges(Creature* creature) : FirelandsEliteAI(creature), _weakenedCount(0) { }

    void Reset() override
    {
        FirelandsEliteAI::Reset();
        _weakenedCount = 0;
    }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetImmuneToPC(false);
        Talk(SAY_GALENGES_SUMMONED);
        if (summoner)
            AttackStart(summoner);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        Talk(SAY_GALENGES_TAUNT);
        _events.ScheduleEvent(EVENT_SUMMON_STAG, 15s);
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() != NPC_SPIRIT_OF_MALORNE_STAG)
            return;

        summon->SetReactState(REACT_PASSIVE);
        summon->CastSpell(me, SPELL_ANTLERS_OF_MALORNE, true);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_ANTLERS_OF_MALORNE)
            return;

        ++_weakenedCount;
        Talk(SAY_GALENGES_WEAKENED);
        if (_weakenedCount == 1)
            _events.ScheduleEvent(EVENT_RECOVERED, 10s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (_weakenedCount < 2)
            CreditTappingPlayers(me, SPELL_CREDIT_GALENGES);
    }

protected:
    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_SUMMON_STAG:
                DoCastSelf(SPELL_POWER_OF_MALORNE_SUMMON_STAG, true);
                _events.Repeat(35s);
                break;
            case EVENT_RECOVERED:
                Talk(SAY_GALENGES_RECOVERED);
                break;
            default:
                break;
        }
    }

private:
    uint8 _weakenedCount;
};

// 52425 - Tooga
struct npc_tooga_firelands_invasion : public ScriptedAI
{
    npc_tooga_firelands_invasion(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != MENU_TOOGA)
            return false;

        CloseGossipMenuFor(player);
        if (!me->FindNearestCreature(NPC_NEMESIS, 100.0f))
            player->SummonCreature(NPC_NEMESIS, me->GetNearPosition(12.0f, 0.0f), TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 120000);
        return true;
    }
};

// 53055 - Ancient Charscale, 53759 - Cinderweb Queen, 53771 - Ancient Smoldering Behemoth, 53834 - Devout Harbinger, 53864 - Ancient Firelord
struct npc_lieutenant_of_flame : public FirelandsEliteAI
{
    npc_lieutenant_of_flame(Creature* creature) : FirelandsEliteAI(creature), _torrentAngle(0.0f), _torrentTicks(0) { }

    void Reset() override
    {
        FirelandsEliteAI::Reset();
        me->SetControlled(false, UNIT_STATE_ROOT);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // A rooted creature counts as home at the place where it stands
        me->SetControlled(false, UNIT_STATE_ROOT);
        FirelandsEliteAI::EnterEvadeMode(why);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        // Witherbranch holds the lieutenant, Thisalee Crow helps
        if (Creature* witherbranch = me->FindNearestCreature(NPC_WITHERBRANCH, 120.0f))
        {
            if (witherbranch->IsAIEnabled())
                witherbranch->AI()->AttackStart(me);
            AddThreat(witherbranch, 5000000.0f);
        }
        if (Creature* thisalee = me->FindNearestCreature(NPC_THISALEE_CROW, 120.0f))
            if (thisalee->IsAIEnabled())
                thisalee->AI()->AttackStart(me);

        _events.ScheduleEvent(EVENT_SPECIAL_ATTACK, 8s);
        if (me->GetEntry() == NPC_DEVOUT_HARBINGER)
            _events.ScheduleEvent(EVENT_INCINERATE, 3s);
        else if (me->GetEntry() == NPC_ANCIENT_FIRELORD)
            _events.ScheduleEvent(EVENT_FIRE_TORRENT, 20s);
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() != NPC_CREEPING_INFERNO)
            return;

        summon->SetReactState(REACT_PASSIVE);
        summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
        summon->SetSpeedRate(MOVE_RUN, 0.6f);
        summon->CastSpell(summon, SPELL_CREEPING_INFERNO_AURA, true);
        if (Player* target = SelectPlayerInRange(0.0f, 60.0f))
            summon->GetMotionMaster()->MoveFollow(target, 0.0f, 0.0f);
    }

protected:
    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_SPECIAL_ATTACK:
                HandleSpecialAttack();
                break;
            case EVENT_INCINERATE:
                DoCastVictim(SPELL_INCINERATE);
                _events.Repeat(6s);
                break;
            case EVENT_SUMMON_INFERNO:
                if (Player* target = SelectPlayerInRange(0.0f, 60.0f))
                    me->SummonCreature(NPC_CREEPING_INFERNO, target->GetRandomNearPosition(12.0f), TEMPSUMMON_TIMED_DESPAWN, 10000);
                break;
            case EVENT_FIRE_TORRENT:
                // A cone of fire that sweeps over 180 degrees within 12 seconds
                me->SetControlled(true, UNIT_STATE_ROOT);
                _torrentTicks = 12;
                _torrentAngle = me->GetOrientation() + float(M_PI) / 2.0f;
                _events.DelayEvents(12s);
                _events.ScheduleEvent(EVENT_FIRE_TORRENT_TICK, 3s);
                break;
            case EVENT_FIRE_TORRENT_TICK:
            {
                Position dest = me->GetPosition();
                dest.m_positionX += 40.0f * std::cos(_torrentAngle);
                dest.m_positionY += 40.0f * std::sin(_torrentAngle);
                me->CastSpell(dest, SPELL_FIRE_TORRENT, true);
                _torrentAngle -= float(M_PI) / 12.0f;
                if (--_torrentTicks)
                    _events.Repeat(1s);
                else
                {
                    me->SetControlled(false, UNIT_STATE_ROOT);
                    _events.ScheduleEvent(EVENT_FIRE_TORRENT, 25s);
                }
                break;
            }
            default:
                break;
        }
    }

private:
    void HandleSpecialAttack()
    {
        switch (me->GetEntry())
        {
            case NPC_ANCIENT_CHARSCALE:
                if (Player* target = SelectPlayerInRange(8.0f, 40.0f))
                    DoCast(target, SPELL_SPEAR_THROW);
                _events.Repeat(10s);
                break;
            case NPC_CINDERWEB_QUEEN:
                if (Player* target = SelectPlayerInRange(5.0f, 45.0f))
                    DoCast(target, SPELL_FLAME_SPIT);
                _events.Repeat(8s);
                break;
            case NPC_ANCIENT_SMOLDERING_BEHEMOTH:
                if (Player* target = SelectPlayerInRange(5.0f, 45.0f))
                    DoCast(target, SPELL_FIERY_BOULDER);
                _events.Repeat(10s);
                break;
            case NPC_DEVOUT_HARBINGER:
                DoCastSelf(SPELL_CREEPING_INFERNO);
                _events.ScheduleEvent(EVENT_SUMMON_INFERNO, 3s);
                _events.Repeat(18s);
                break;
            case NPC_ANCIENT_FIRELORD:
                if (Player* target = SelectPlayerInRange(0.0f, 30.0f))
                    DoCast(target, SPELL_FLAME_SPOUT);
                _events.Repeat(8s);
                break;
            default:
                break;
        }
    }

    float _torrentAngle;
    uint8 _torrentTicks;
};

// Attacks of the elites that have to be avoided: direct damage
class spell_firelands_elite_special_attack : public SpellScript
{
    void HandleAfterHit()
    {
        if (GetHitDamage() > 0)
            MarkSpecialAttackHit(GetCaster(), GetHitUnit());
    }

    void Register() override
    {
        AfterHit.Register(&spell_firelands_elite_special_attack::HandleAfterHit);
    }
};

// Attacks of the elites that have to be avoided: burning ground
class spell_firelands_elite_special_ground : public AuraScript
{
    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        MarkSpecialAttackHit(GetCaster(), GetTarget());
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_firelands_elite_special_ground::AfterApply, SpellEffIndex(EFFECT_ALL), SPELL_AURA_PERIODIC_DAMAGE, AURA_EFFECT_HANDLE_REAL);
    }
};

// 97498 - Howl for Lylagar, 97012 - Guardian's Staff, 97324 - Quill of the Bird-Queen, 97517 - Emerald of Aessina
class spell_firelands_summon_elite : public SpellScript
{
    void HandleSummon()
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;

        uint32 entry = 0;
        switch (GetSpellInfo()->Id)
        {
            case 97498: entry = NPC_LYLAGAR; break;
            case 97012: entry = NPC_GALENGES; break;
            case 97324: entry = NPC_MILLAGAZOR; break;
            case 97517: entry = NPC_PYRACHNIS; break;
            default: return;
        }

        if (Creature* elite = caster->FindNearestCreature(entry, 100.0f))
        {
            // The emerald also cleanses the poison of Pyrachnis, he has to be killed without that help
            if (entry == NPC_PYRACHNIS && elite->IsAIEnabled())
                elite->AI()->SetGUID(caster->GetGUID(), DATA_SPECIAL_ATTACK_HIT);
            return;
        }

        caster->SummonCreature(entry, caster->GetNearPosition(15.0f, 0.0f), TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 120000);
    }

    void Register() override
    {
        AfterCast.Register(&spell_firelands_summon_elite::HandleSummon);
    }
};

// 52195 - Angry Little Squirrel
struct npc_angry_little_squirrel : public ScriptedAI
{
    npc_angry_little_squirrel(Creature* creature) : ScriptedAI(creature), _throwTimer(2000) { }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_throwTimer > diff)
        {
            _throwTimer -= diff;
            return;
        }

        _throwTimer = urand(3000, 5000);

        for (uint32 entry : { NPC_CHARRED_FLAMEWAKER, NPC_BRIMSTONE_DESTROYER, NPC_RAGING_INVADER, NPC_FLAME_TERROR })
        {
            if (Creature* invader = me->FindNearestCreature(entry, 15.0f))
            {
                me->SetFacingToObject(invader);
                DoCast(invader, SPELL_ANGRY_LITTLE_ACORN);
                return;
            }
        }
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_ANGRY_LITTLE_ACORN || !target)
            return;

        // The area effect of the acorn only reaches friends of the squirrel, and players are not among them
        std::list<Player*> players;
        target->GetPlayerListInGrid(players, 30.0f);
        for (Player* player : players)
            player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_CREDIT_ANGRY_LITTLE_ACORN, 0, 0, me);
    }

private:
    uint32 _throwTimer;
};

// 52177 - Child of Tortolla
struct npc_child_of_tortolla_punt : public ScriptedAI
{
    npc_child_of_tortolla_punt(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _playerGUID.Clear();
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    bool GossipHello(Player* player) override
    {
        CloseGossipMenuFor(player);
        if (!_playerGUID.IsEmpty())
            return true;

        _playerGUID = player->GetGUID();

        // The turtle flies in the direction the player is looking at. A Flame Terror in front of the player attracts it.
        Position dest = me->GetPosition();
        if (Creature* terror = SelectFlameTerror(player))
            dest = terror->GetPosition();
        else
        {
            dest.m_positionX += 25.0f * std::cos(player->GetOrientation());
            dest.m_positionY += 25.0f * std::sin(player->GetOrientation());
            dest.m_positionZ = me->GetMap()->GetWaterOrGroundLevel(me->GetPhaseShift(), dest.GetPositionX(), dest.GetPositionY(), me->GetPositionZ() + 10.0f);
        }

        me->GetMotionMaster()->MoveJump(dest, 18.0f, 10.0f, EVENT_JUMP);
        return true;
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || id != EVENT_JUMP)
            return;

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        {
            if (Creature* terror = me->FindNearestCreature(NPC_FLAME_TERROR, 6.0f))
            {
                player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_CREDIT_CHILD_OF_TORTOLLA, 0, 0, me);
                terror->KillSelf();
            }
            else if (me->GetMap()->IsInWater(me->GetPhaseShift(), me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() - 2.0f)) // it lands on the surface
                player->KilledMonsterCredit(NPC_CHILD_OF_TORTOLLA);
        }

        me->DespawnOrUnsummon(3s);
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    Creature* SelectFlameTerror(Player* player) const
    {
        std::list<Creature*> terrors;
        me->GetCreatureListWithEntryInGrid(terrors, NPC_FLAME_TERROR, 35.0f);
        for (Creature* terror : terrors)
            if (terror->IsAlive() && player->HasInArc(float(M_PI) / 6.0f, terror) && terror->IsWithinLOSInMap(me))
                return terror;
        return nullptr;
    }

    ObjectGuid _playerGUID;
};

// 74922 - Climb Up
class spell_hyjal_climbing_tree_up : public SpellScript
{
    // The spell also hits the Treetop that sits in the highest seat of every tree
    void HandleClimb(SpellEffIndex /*effIndex*/)
    {
        Unit* tree = GetCaster();
        Unit* passenger = GetHitUnit();
        if (!tree || !passenger || passenger->GetTypeId() != TYPEID_PLAYER || passenger->GetVehicleBase() != tree)
            return;

        int8 const nextSeat = passenger->GetTransSeat() + 1;
        if (nextSeat <= TREE_HIGHEST_SEAT)
        {
            passenger->ChangeSeat(nextSeat);
            return;
        }

        Position top = tree->GetPosition();
        top.m_positionZ += TreetopHeight;
        if (TempSummon* treetop = tree->SummonCreature(NPC_TREETOP, top, TEMPSUMMON_TIMED_DESPAWN, 5 * MINUTE * IN_MILLISECONDS))
        {
            passenger->ExitVehicle();
            treetop->SetDisableGravity(true);
            passenger->EnterVehicle(treetop);
        }
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_hyjal_climbing_tree_up::HandleClimb, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 74974 - Climb Down
class spell_hyjal_climbing_tree_down : public SpellScript
{
    void HandleClimb(SpellEffIndex /*effIndex*/)
    {
        Unit* tree = GetCaster();
        Unit* passenger = GetHitUnit();
        if (!tree || !passenger || passenger->GetTypeId() != TYPEID_PLAYER || passenger->GetVehicleBase() != tree)
            return;

        if (passenger->GetTransSeat() > 0)
            passenger->ChangeSeat(passenger->GetTransSeat() - 1);
        else
            passenger->ExitVehicle();
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_hyjal_climbing_tree_down::HandleClimb, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 75070 - Climb Down (Treetop)
class spell_hyjal_treetop_climb_down : public SpellScript
{
    void HandleClimb()
    {
        Creature* treetop = GetCaster()->ToCreature();
        Vehicle* kit = treetop ? treetop->GetVehicleKit() : nullptr;
        Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
        if (!passenger)
            return;

        Position ground = treetop->GetPosition();
        ground.m_positionZ -= TreetopHeight;
        passenger->ExitVehicle();
        passenger->NearTeleportTo(ground);
        treetop->DespawnOrUnsummon(1s);
    }

    void Register() override
    {
        AfterCast.Register(&spell_hyjal_treetop_climb_down::HandleClimb);
    }
};

// 75139, 97395 - Throw Bear
class spell_hyjal_throw_bear : public SpellScript
{
    Player* GetThrower() const
    {
        Vehicle* kit = GetCaster()->GetVehicleKit();
        Unit* passenger = kit ? kit->GetPassenger(0) : GetCaster();
        return passenger ? passenger->ToPlayer() : nullptr;
    }

    // The reagent of the spell is only asked from players, but the Treetop is the caster
    SpellCastResult CheckCub()
    {
        Player* player = GetThrower();
        if (!player || !player->HasItemCount(ITEM_RESCUED_BEAR_CUB))
            return SPELL_FAILED_REAGENTS;
        return SPELL_CAST_OK;
    }

    void TakeCub()
    {
        if (GetCaster()->GetTypeId() == TYPEID_PLAYER)
            return;

        if (Player* player = GetThrower())
            player->DestroyItemCount(ITEM_RESCUED_BEAR_CUB, 1, true);
    }

    void HandleLanding(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetThrower();
        Creature* target = GetHitCreature();
        if (!player || !target)
            return;

        switch (target->GetEntry())
        {
            case NPC_SOFT_TARGET:
            case NPC_SOFT_TARGET_FIRELANDS:
                player->KilledMonsterCredit(NPC_THOSE_BEARS_CREDIT);
                break;
            case NPC_CORE_HOUND:
                player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_CREDIT_HYJAL_BEAR_CUB, 0, 0, target);
                target->KillSelf();
                break;
            default:
                break;
        }
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_hyjal_throw_bear::CheckCub);
        AfterCast.Register(&spell_hyjal_throw_bear::TakeCub);
        OnEffectHitTarget.Register(&spell_hyjal_throw_bear::HandleLanding, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 208570 - Rappelling Rope
struct go_molten_front_rappelling_rope : public GameObjectAI
{
    go_molten_front_rappelling_rope(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player) override
    {
        // The rope hangs down into the Furnace, 100 yards deep
        player->NearTeleportTo(1174.77f, 525.6f, -39.0f, player->GetOrientation());
        return true;
    }
};

enum FlamewakerEvents
{
    EVENT_FLAME_WAVE                = 1,
    EVENT_FIERCE_BARRAGE,
    EVENT_SNATCH,
    EVENT_RELEASE
};

// 53093 - Flamewaker Shaman, 53143 - Flamewaker Hunter, 53085 - Flamewaker Sentinel
struct FlamewakerAI : public ScriptedAI
{
    FlamewakerAI(Creature* creature, uint32 eventId) : ScriptedAI(creature), _eventId(eventId) { }

    void Reset() override
    {
        _events.Reset();
        // The timed release is gone as well
        me->RemoveAurasDueToSpell(SPELL_SNATCHED);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(_eventId, 4s, 7s);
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
                case EVENT_FLAME_WAVE:
                    DoCastVictim(SPELL_FLAME_WAVE);
                    _events.Repeat(9s, 12s);
                    break;
                case EVENT_FIERCE_BARRAGE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.0f, true))
                        DoCast(target, SPELL_FIERCE_BARRAGE);
                    _events.Repeat(18s, 22s);
                    break;
                case EVENT_SNATCH:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 15.0f, true))
                    {
                        if (!target->GetVehicle())
                        {
                            target->CastSpell(me, SPELL_SNATCHED, true);
                            _events.ScheduleEvent(EVENT_RELEASE, 12s);
                        }
                    }
                    _events.Repeat(25s, 30s);
                    break;
                case EVENT_RELEASE:
                    me->RemoveAurasDueToSpell(SPELL_SNATCHED);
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
    EventMap _events;
    uint32 _eventId;
};

struct npc_flamewaker_shaman_molten_flow : public FlamewakerAI
{
    npc_flamewaker_shaman_molten_flow(Creature* creature) : FlamewakerAI(creature, EVENT_FLAME_WAVE) { }
};

struct npc_flamewaker_hunter_molten_flow : public FlamewakerAI
{
    npc_flamewaker_hunter_molten_flow(Creature* creature) : FlamewakerAI(creature, EVENT_FIERCE_BARRAGE) { }
};

struct npc_flamewaker_sentinel_molten_flow : public FlamewakerAI
{
    npc_flamewaker_sentinel_molten_flow(Creature* creature) : FlamewakerAI(creature, EVENT_SNATCH) { }
};

// 98205 - Flame Wave
class spell_flamewaker_flame_wave : public SpellScript
{
    // The wave rolls back from the player to a Flamewaker Shaman that is close to him
    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Unit* shaman = GetHitUnit())
            GetCaster()->CastSpell(shaman, SPELL_FLAME_WAVE_MISSILE, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_flamewaker_flame_wave::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 98185 - Flame Wave
class spell_flamewaker_flame_wave_damage : public SpellScript
{
    // The wave can also hit dead targets, only the wave that kills the shaman counts
    void HandleBeforeHit()
    {
        // This hook runs for all targets of the wave before the first one is damaged
        if (Creature* shaman = GetHitCreature())
            if (shaman->GetEntry() == NPC_FLAMEWAKER_SHAMAN && shaman->IsAlive())
                _aliveTargets.insert(shaman->GetGUID());
    }

    void HandleAfterHit()
    {
        if (Creature* shaman = GetHitCreature())
            if (!shaman->IsAlive() && _aliveTargets.count(shaman->GetGUID()))
                CreditTappingPlayers(shaman, SPELL_CREDIT_FLAME_WAVE);
    }

    void Register() override
    {
        BeforeHit.Register(&spell_flamewaker_flame_wave_damage::HandleBeforeHit);
        AfterHit.Register(&spell_flamewaker_flame_wave_damage::HandleAfterHit);
    }

private:
    GuidSet _aliveTargets;
};

// 98369 - Fierce Barrage
class spell_flamewaker_fierce_barrage : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        Unit* hunter = GetTarget();
        if (Unit* target = GetBarrageTarget(hunter))
        {
            _targetGUID = target->GetGUID();
            hunter->CastSpell(target->GetPosition(), SPELL_FIERCE_BARRAGE_MISSILE, true);
        }
    }

    // Only a barrage that was fired to its end counts as survived
    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        if (Unit* target = ObjectAccessor::GetUnit(*GetTarget(), _targetGUID))
            target->RemoveAurasDueToSpell(SPELL_FIERCE_BARRAGE_SURVIVAL);
    }

    // The channel has no channel object, its target is only known to the spell
    Unit* GetBarrageTarget(Unit* hunter) const
    {
        if (Unit* target = ObjectAccessor::GetUnit(*hunter, _targetGUID))
            return target;

        if (Spell* spell = hunter->GetCurrentSpell(CURRENT_CHANNELED_SPELL))
            if (spell->GetSpellInfo()->Id == GetId())
                if (Unit* target = ObjectAccessor::GetUnit(*hunter, spell->m_targets.GetUnitTargetGUID()))
                    return target;

        return hunter->GetVictim();
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_flamewaker_fierce_barrage::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
        AfterEffectRemove.Register(&spell_flamewaker_fierce_barrage::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }

    ObjectGuid _targetGUID;
};

// Gives the credit of a quest to everyone who holds it and stays close to the scene until it is over
template<uint32 QuestId, uint32 CreditEntry, uint32 Seconds, uint32 Radius>
struct npc_firelands_invasion_scene : public ScriptedAI
{
    npc_firelands_invasion_scene(Creature* creature) : ScriptedAI(creature), _checkTimer(1000), _elapsed(0) { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, float(Radius));
        players.remove_if([](Player* player) { return !player->IsAlive() || player->GetQuestStatus(QuestId) != QUEST_STATUS_INCOMPLETE; });
        if (players.empty())
        {
            _elapsed = 0;
            return;
        }

        if (++_elapsed < Seconds)
            return;

        _elapsed = 0;
        for (Player* player : players)
            player->KilledMonsterCredit(CreditEntry);
    }

private:
    uint32 _checkTimer;
    uint32 _elapsed;
};

using npc_a_ritual_of_flame_event = npc_firelands_invasion_scene<QUEST_A_RITUAL_OF_FLAME, CREDIT_A_RITUAL_OF_FLAME, 90, 60>;
using npc_the_sanctuary_must_not_fall_event = npc_firelands_invasion_scene<QUEST_THE_SANCTUARY_MUST_NOT_FALL, CREDIT_THE_SANCTUARY_MUST_NOT_FALL, 120, 60>;
using npc_leyara_firelands_invasion = npc_firelands_invasion_scene<QUEST_LEYARA, CREDIT_LEYARA, 3, 15>;
using npc_molten_front_foothold_credit = npc_firelands_invasion_scene<QUEST_THROUGH_THE_GATES_OF_HELL, CREDIT_FOOTHOLD, 3, 60>;

// Criteria 17829, 17831, 17832, 17834, 17840 to 17844: kill an elite without being hit by its special attack
class achievement_firelands_elite_unharmed : public AchievementCriteriaScript
{
public:
    achievement_firelands_elite_unharmed() : AchievementCriteriaScript("achievement_firelands_elite_unharmed") { }

    bool OnCheck(Player* source, Unit* target) override
    {
        Creature* elite = target ? target->ToCreature() : nullptr;
        if (!source || !elite || !elite->IsAIEnabled())
            return false;

        FirelandsEliteAI const* eliteAI = dynamic_cast<FirelandsEliteAI const*>(elite->AI());
        return eliteAI && !eliteAI->HasHitPlayer(source->GetGUID());
    }
};

// Criterion 17836: the sentinel has to carry someone else
class achievement_flamewaker_sentinel_carries_ally : public AchievementCriteriaScript
{
public:
    achievement_flamewaker_sentinel_carries_ally() : AchievementCriteriaScript("achievement_flamewaker_sentinel_carries_ally") { }

    bool OnCheck(Player* source, Unit* target) override
    {
        return source && target && source->GetVehicleBase() != target;
    }
};
}

void AddSC_mount_hyjal_firelands_invasion()
{
    using namespace FirelandsInvasion;
    RegisterCreatureAI(npc_lylagar);
    RegisterCreatureAI(npc_millagazor);
    RegisterCreatureAI(npc_pyrachnis);
    RegisterCreatureAI(npc_nemesis);
    RegisterCreatureAI(npc_galenges);
    RegisterCreatureAI(npc_tooga_firelands_invasion);
    RegisterCreatureAI(npc_lieutenant_of_flame);
    RegisterSpellScript(spell_firelands_elite_special_attack);
    RegisterSpellScript(spell_firelands_elite_special_ground);
    RegisterSpellScript(spell_firelands_summon_elite);
    RegisterCreatureAI(npc_angry_little_squirrel);
    RegisterCreatureAI(npc_child_of_tortolla_punt);
    RegisterSpellScript(spell_hyjal_climbing_tree_up);
    RegisterSpellScript(spell_hyjal_climbing_tree_down);
    RegisterSpellScript(spell_hyjal_treetop_climb_down);
    RegisterSpellScript(spell_hyjal_throw_bear);
    RegisterGameObjectAI(go_molten_front_rappelling_rope);
    RegisterCreatureAI(npc_flamewaker_shaman_molten_flow);
    RegisterCreatureAI(npc_flamewaker_hunter_molten_flow);
    RegisterCreatureAI(npc_flamewaker_sentinel_molten_flow);
    RegisterSpellScript(spell_flamewaker_flame_wave);
    RegisterSpellScript(spell_flamewaker_flame_wave_damage);
    RegisterSpellScript(spell_flamewaker_fierce_barrage);
    RegisterCreatureAI(npc_a_ritual_of_flame_event);
    RegisterCreatureAI(npc_the_sanctuary_must_not_fall_event);
    RegisterCreatureAI(npc_leyara_firelands_invasion);
    RegisterCreatureAI(npc_molten_front_foothold_credit);
    new achievement_firelands_elite_unharmed();
    new achievement_flamewaker_sentinel_carries_ally();
}
