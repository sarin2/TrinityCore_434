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


#include "dragon_soul.h"
#include "Containers.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace DragonSoul::Morchok
{
enum Texts
{
    SAY_AGGRO           = 0,
    SAY_DEATH           = 1,
    SAY_SLAY            = 2,
    SAY_EARTHEN_VORTEX  = 3,
    SAY_BLACK_BLOOD     = 4,
    SAY_CRYSTAL         = 5,
    SAY_SPLIT           = 6,
    SAY_ANNOUNCE_CRYSTAL = 7
};

enum Spells
{
    // Morchok and Kohcrom
    SPELL_STOMP                     = 103414,
    SPELL_CRUSH_ARMOR               = 103687,
    SPELL_RESONATING_CRYSTAL        = 103640,
    SPELL_EARTHEN_VORTEX            = 103821,
    SPELL_FALLING_FRAGMENTS         = 103176,
    SPELL_FALLING_FRAGMENTS_MISSILE = 103177,
    SPELL_BLACK_BLOOD_CHANNEL       = 103851,
    SPELL_BLACK_BLOOD_SPLASH        = 103180,
    SPELL_FURIOUS                   = 103846,
    SPELL_SUMMON_KOHCROM            = 109017,
    SPELL_BERSERK                   = 26662,

    // Resonating Crystal
    SPELL_CRYSTAL_PERIODIC          = 103494,
    SPELL_CRYSTAL_EXPLOSION         = 103545,
    SPELL_CRYSTAL_DANGER            = 103534,
    SPELL_CRYSTAL_WARNING           = 103536,
    SPELL_CRYSTAL_SAFE              = 103541
};

enum Events
{
    EVENT_STOMP = 1,
    EVENT_RESONATING_CRYSTAL,
    EVENT_CRUSH_ARMOR,
    EVENT_EARTHEN_VORTEX,
    EVENT_FALLING_FRAGMENTS,
    EVENT_BLACK_BLOOD,
    EVENT_BLACK_BLOOD_END,
    EVENT_BERSERK,
    EVENT_SPLIT_END
};

enum Actions
{
    ACTION_COPY_STOMP = 1,
    ACTION_COPY_CRYSTAL,
    ACTION_COPY_EARTHEN_VORTEX,
    ACTION_COPY_FURIOUS,
    ACTION_COPY_BERSERK
};

enum Misc
{
    KOHCROM_SPLIT_HEALTH_PCT    = 90,
    FURIOUS_HEALTH_PCT          = 20
};

// Morchok uses his abilities in a fixed number between two vortexes
static constexpr uint8 const StompsBeforeFirstVortex    = 3;
static constexpr uint8 const CrystalsBeforeFirstVortex  = 2;
static constexpr uint8 const StompsPerCycle             = 4;
static constexpr uint8 const CrystalsPerCycle           = 3;
static constexpr uint32 const SplitDuration             = 5 * IN_MILLISECONDS;
static constexpr uint32 const SplitAbilityDelay         = 5500;
static constexpr float const SplitDistance              = 15.f; // from the middle of the road
static constexpr float const SplitJumpSpeedZ            = 12.f;
static constexpr float const SplitJumpTime              = 1.24f;
static constexpr float const FragmentMinDistance        = 27.f;
static constexpr float const FragmentMaxDistance        = 33.f;
static constexpr float const CrystalMinDistance         = 15.f;
static constexpr float const CrystalMaxDistance         = 35.f;
static constexpr float const PersonalSpace              = 5.f;

// The blood wells up around Morchok and flows outwards, every splash covers its surroundings for a moment
static constexpr float const BloodRadius                = 50.f;
static constexpr float const BloodSplashSpacing         = 10.f;
static constexpr float const BloodSpeed                 = 8.f;
static constexpr float const BloodShadowWidth           = 8.5f; // half of the clear ground right behind a fragment
static constexpr float const BloodMaxHeightDifference   = 10.f;
static constexpr uint32 const BloodStartDelay           = 1600;
static constexpr uint32 const BloodSplashInterval       = 2 * IN_MILLISECONDS;
static constexpr uint32 const BloodLastSplash           = 13500;
static constexpr uint32 const BloodUpdateInterval       = 200;

// Behavior which is shared by Morchok and his twin
struct boss_morchok_base : public BossAI
{
    boss_morchok_base(Creature* creature) : BossAI(creature, DATA_MORCHOK), _furious(false), _bloodTime(0), _bloodUpdateTimer(0) { }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_PLAYER)
            Talk(SAY_SLAY);
    }

    void UpdateAI(uint32 diff) override
    {
        UpdateBlood(diff);
        BossAI::UpdateAI(diff);
    }

protected:
    void CastCrystal()
    {
        // The crystal lands near a player who is not in melee range
        Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* unit)
        {
            return unit->GetTypeId() == TYPEID_PLAYER && !me->IsWithinCombatRange(unit, 10.f);
        });

        float angle = target ? me->GetAngle(target) : frand(0.f, float(2 * M_PI));
        float distance = target ? std::clamp(me->GetDistance2d(target), CrystalMinDistance, CrystalMaxDistance) : CrystalMinDistance;
        Position pos = me->GetFirstCollisionPosition(distance, angle - me->GetOrientation());
        me->CastSpell(pos, SPELL_RESONATING_CRYSTAL, true);
    }

    // Both twins jump to their side of the road, Morchok stands on the right and Kohcrom on the left in the direction of the temple
    void JumpToSplitPosition(Position const& roadCenter, float offset)
    {
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->StopMoving();
        me->GetMotionMaster()->Clear();

        Position pos = roadCenter;
        pos.m_positionY += offset;
        me->UpdateAllowedPositionZ(pos.GetPositionX(), pos.GetPositionY(), pos.m_positionZ);
        me->GetMotionMaster()->MoveJump(pos, std::max(5.f, me->GetExactDist2d(&pos) / SplitJumpTime), SplitJumpSpeedZ);
        events.ScheduleEvent(EVENT_SPLIT_END, SplitDuration);
    }

    void StartEarthenVortex()
    {
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->StopMoving();
        me->GetMotionMaster()->Clear();
        events.CancelEvent(EVENT_SPLIT_END);
        DoCastSelf(SPELL_EARTHEN_VORTEX, true);
        events.CancelEvent(EVENT_CRUSH_ARMOR);
        events.ScheduleEvent(EVENT_FALLING_FRAGMENTS, 500ms);
        events.ScheduleEvent(EVENT_BLACK_BLOOD, 5s + 500ms);
    }

    // The ground remains visible behind the fragments
    void PrepareBlood()
    {
        std::vector<GameObject*> fragments;
        me->GetGameObjectListWithEntryInGrid(fragments, GO_MORCHOK_FALLING_FRAGMENT, 100.f);

        _bloodSplashes.clear();
        _bloodTime = 0;
        _bloodUpdateTimer = 0;
        float const rowSpacing = BloodSplashSpacing * std::sqrt(3.f) / 2.f;
        int32 const rows = int32(BloodRadius / rowSpacing);
        int32 const columns = int32(BloodRadius / BloodSplashSpacing) + 1;
        for (int32 row = -rows; row <= rows; ++row)
        {
            for (int32 column = -columns; column <= columns; ++column)
            {
                float const offsetX = (float(column) + (row % 2 ? 0.5f : 0.f)) * BloodSplashSpacing;
                float const offsetY = float(row) * rowSpacing;
                float const distance = std::hypot(offsetX, offsetY);
                if (distance > BloodRadius)
                    continue;

                bool const isCovered = std::any_of(fragments.begin(), fragments.end(), [this, offsetX, offsetY, distance](GameObject const* fragment)
                {
                    float const fragmentX = fragment->GetPositionX() - me->GetPositionX();
                    float const fragmentY = fragment->GetPositionY() - me->GetPositionY();
                    float const fragmentDistance = std::hypot(fragmentX, fragmentY);
                    if (fragmentDistance < 1.f)
                        return false;

                    float const depth = (offsetX * fragmentX + offsetY * fragmentY) / fragmentDistance;
                    float const lateral = std::fabs(offsetX * fragmentY - offsetY * fragmentX) / fragmentDistance;
                    return depth > fragmentDistance && lateral < BloodShadowWidth * distance / fragmentDistance;
                });
                if (isCovered)
                    continue;

                Position pos = me->GetPosition();
                pos.m_positionX += offsetX;
                pos.m_positionY += offsetY;
                pos.m_positionZ += BloodMaxHeightDifference;
                me->UpdateAllowedPositionZ(pos.GetPositionX(), pos.GetPositionY(), pos.m_positionZ);
                if (std::fabs(pos.GetPositionZ() - me->GetPositionZ()) < BloodMaxHeightDifference)
                    _bloodSplashes.push_back({ pos, BloodStartDelay + uint32(distance / BloodSpeed * float(IN_MILLISECONDS)) });
            }
        }
    }

    // Morchok is channeling meanwhile, so this does not use the events
    void UpdateBlood(uint32 diff)
    {
        if (_bloodSplashes.empty())
            return;

        // The splashes end with the channel
        Spell const* channel = me->GetCurrentSpell(CURRENT_CHANNELED_SPELL);
        if (!channel || channel->GetSpellInfo()->Id != SPELL_BLACK_BLOOD_CHANNEL)
        {
            _bloodSplashes.clear();
            return;
        }

        // Two seconds pass until the channel begins
        if (channel->getState() != SPELL_STATE_CHANNELING)
            return;

        _bloodTime += diff;
        _bloodUpdateTimer += diff;
        if (_bloodUpdateTimer < BloodUpdateInterval)
            return;

        _bloodUpdateTimer = 0;
        for (BloodSplash& splash : _bloodSplashes)
        {
            if (splash.Time > _bloodTime || splash.Time > BloodLastSplash)
                continue;

            splash.Time += BloodSplashInterval;
            me->CastSpell(splash.Pos, SPELL_BLACK_BLOOD_SPLASH, true);
        }
    }

    void EndBlackBlood()
    {
        DespawnFragments();
        if (!IsHeroic())
            events.ScheduleEvent(EVENT_CRUSH_ARMOR, 6s);
        ResumeAttack();
    }

    void ResumeAttack()
    {
        me->SetReactState(REACT_AGGRESSIVE);
        if (Unit* victim = SelectTarget(SELECT_TARGET_MAXTHREAT, 0, 0.f, true))
            AttackStart(victim);
    }

    void DespawnFragments(bool includeTwin = false)
    {
        std::vector<GameObject*> fragments;
        me->GetGameObjectListWithEntryInGrid(fragments, GO_MORCHOK_FALLING_FRAGMENT, 100.f);
        for (GameObject* fragment : fragments)
            if (includeTwin || fragment->GetExactDist2d(me) < fragment->GetExactDist2d(GetTwinPosition()))
                fragment->Delete();
    }

    // Returns a position far away when there is no twin
    Position GetTwinPosition() const
    {
        uint32 const twinType = me->GetEntry() == NPC_KOHCROM ? DATA_MORCHOK : DATA_KOHCROM;
        if (Creature* twin = instance->GetCreature(twinType))
            if (twin->IsAlive())
                return twin->GetPosition();

        return { me->GetPositionX() + 1000.f, me->GetPositionY(), me->GetPositionZ() };
    }

    // Returns true when the event has been handled
    bool ExecuteSharedEvent(uint32 eventId)
    {
        switch (eventId)
        {
            case EVENT_CRUSH_ARMOR:
                DoCastVictim(SPELL_CRUSH_ARMOR);
                events.Repeat(6s, 8s);
                return true;
            case EVENT_FALLING_FRAGMENTS:
                DoCastSelf(SPELL_FALLING_FRAGMENTS);
                return true;
            case EVENT_BLACK_BLOOD:
                me->InterruptNonMeleeSpells(true);
                DoCastSelf(SPELL_BLACK_BLOOD_CHANNEL);
                PrepareBlood();
                // 2 seconds of casting and 15 seconds of channeling
                events.ScheduleEvent(EVENT_BLACK_BLOOD_END, 17s + 500ms);
                return true;
            case EVENT_BLACK_BLOOD_END:
                EndBlackBlood();
                return true;
            case EVENT_SPLIT_END:
                ResumeAttack();
                return true;
            default:
                return false;
        }
    }

    struct BloodSplash
    {
        Position Pos;
        uint32 Time; // since the start of the channel
    };

    bool _furious;
    std::vector<BloodSplash> _bloodSplashes;
    uint32 _bloodTime;
    uint32 _bloodUpdateTimer;
};

struct boss_morchok : public boss_morchok_base
{
    boss_morchok(Creature* creature) : boss_morchok_base(creature), _stomps(0), _crystals(0), _split(false), _copyNextCrystal(true), _copyNextAbility(true) { }

    void Reset() override
    {
        _Reset();
        me->SetUnkillable(false);
        _stomps = StompsBeforeFirstVortex;
        _crystals = CrystalsBeforeFirstVortex;
        _split = false;
        _furious = false;
        _copyNextCrystal = true;
        _copyNextAbility = true;
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->DoUpdateWorldState(WORLD_STATE_ID_DONT_STAND_SO_CLOSE_TO_ME, 0);
        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        if (!IsHeroic())
            events.ScheduleEvent(EVENT_CRUSH_ARMOR, 6s);
        events.ScheduleEvent(EVENT_STOMP, 12s);
        events.ScheduleEvent(EVENT_RESONATING_CRYSTAL, 19s);
        events.ScheduleEvent(EVENT_EARTHEN_VORTEX, 54s, 60s);
        events.ScheduleEvent(EVENT_BERSERK, 7min);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        DespawnFragments(true);
        summons.DespawnAll();
        _EnterEvadeMode();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        instance->SetBossState(DATA_MORCHOK, FAIL);
        _DespawnAtEvade(10s);
    }

    void JustDied(Unit* killer) override
    {
        DespawnFragments(true);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        if (Creature* kohcrom = instance->GetCreature(DATA_KOHCROM))
        {
            instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, kohcrom);
            summons.Despawn(kohcrom);
            if (kohcrom->IsAlive())
                kohcrom->KillSelf();
            kohcrom->DespawnOrUnsummon(10s);
        }
        BossAI::JustDied(killer);
        Talk(SAY_DEATH);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (IsHeroic() && !_split && me->HealthBelowPctDamaged(KOHCROM_SPLIT_HEALTH_PCT, damage))
        {
            _split = true;
            Talk(SAY_SPLIT);
            DoCastSelf(SPELL_SUMMON_KOHCROM, true);

            // Morchok does not leave his place during the Black Blood of the Earth
            if (!me->HasReactState(REACT_PASSIVE))
            {
                JumpToSplitPosition(me->GetHomePosition(), -SplitDistance);
                DelayAbilities();
            }
        }

        if (!_furious && me->HealthBelowPctDamaged(FURIOUS_HEALTH_PCT, damage))
        {
            _furious = true;
            DoCastSelf(SPELL_FURIOUS, true);
            CommandKohcrom(ACTION_COPY_FURIOUS);
        }

        // Morchok and Kohcrom share their health
        if (Creature* kohcrom = instance->GetCreature(DATA_KOHCROM))
            if (kohcrom->IsAlive() && me->GetHealth() > damage)
                kohcrom->SetHealth(std::min<uint32>(kohcrom->GetMaxHealth(), me->GetHealth() - damage));
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        switch (summon->GetEntry())
        {
            case NPC_KOHCROM:
                summon->SetMaxHealth(me->GetMaxHealth());
                summon->SetHealth(me->GetHealth());
                DoZoneInCombat(summon);
                break;
            case NPC_RESONATING_CRYSTAL:
                Talk(SAY_ANNOUNCE_CRYSTAL);
                break;
            default:
                break;
        }
    }

    void ExecuteEvent(uint32 eventId) override
    {
        if (ExecuteSharedEvent(eventId))
        {
            if (eventId == EVENT_BLACK_BLOOD)
                Talk(SAY_BLACK_BLOOD);
            else if (eventId == EVENT_BLACK_BLOOD_END)
            {
                _stomps = StompsPerCycle;
                _crystals = CrystalsPerCycle;
                _copyNextCrystal = false;
                _copyNextAbility = true;
                events.ScheduleEvent(EVENT_STOMP, 19s);
                events.ScheduleEvent(EVENT_RESONATING_CRYSTAL, 26s);
                events.ScheduleEvent(EVENT_EARTHEN_VORTEX, 74s);
            }
            return;
        }

        switch (eventId)
        {
            case EVENT_STOMP:
                DoCastSelf(SPELL_STOMP);
                if (_copyNextAbility)
                    CommandKohcrom(ACTION_COPY_STOMP);
                _copyNextAbility = true;
                if (--_stomps)
                    events.Repeat(12s, 14s);
                break;
            case EVENT_RESONATING_CRYSTAL:
                Talk(SAY_CRYSTAL);
                CastCrystal();
                // Kohcrom skips the first crystal of a cycle
                if (_copyNextCrystal && _copyNextAbility)
                    CommandKohcrom(ACTION_COPY_CRYSTAL);
                _copyNextCrystal = true;
                _copyNextAbility = true;
                if (--_crystals)
                    events.Repeat(12s, 14s);
                break;
            case EVENT_EARTHEN_VORTEX:
                events.CancelEvent(EVENT_STOMP);
                events.CancelEvent(EVENT_RESONATING_CRYSTAL);
                Talk(SAY_EARTHEN_VORTEX);
                CommandKohcrom(ACTION_COPY_EARTHEN_VORTEX);
                StartEarthenVortex();
                break;
            case EVENT_BERSERK:
                DoCastSelf(SPELL_BERSERK, true);
                CommandKohcrom(ACTION_COPY_BERSERK);
                break;
            default:
                break;
        }
    }

private:
    // The first ability after the split takes a while and is not copied by Kohcrom, all the others keep their distance to it
    void DelayAbilities()
    {
        _copyNextAbility = false;

        std::array<uint32, 3> const abilities = { EVENT_STOMP, EVENT_RESONATING_CRYSTAL, EVENT_EARTHEN_VORTEX };
        uint32 next = 0;
        for (uint32 eventId : abilities)
            if (uint32 const time = events.GetNextEventTime(eventId))
                next = next ? std::min(next, time) : time;

        uint32 const earliest = events.GetTimer() + SplitAbilityDelay;
        if (!next || next >= earliest)
            return;

        uint32 const delay = earliest - next;
        for (uint32 eventId : abilities)
            if (uint32 const time = events.GetNextEventTime(eventId))
                events.RescheduleEvent(eventId, time + delay - events.GetTimer());
    }

    void CommandKohcrom(int32 action)
    {
        if (Creature* kohcrom = instance->GetCreature(DATA_KOHCROM))
            if (kohcrom->IsAlive() && kohcrom->IsAIEnabled())
                kohcrom->AI()->DoAction(action);
    }

    uint8 _stomps;
    uint8 _crystals;
    bool _split;
    bool _copyNextCrystal;
    bool _copyNextAbility;
};

struct npc_morchok_kohcrom : public boss_morchok_base
{
    npc_morchok_kohcrom(Creature* creature) : boss_morchok_base(creature) { }

    // Kohcrom is a part of Morchok's encounter, he must not change the encounter state himself
    void Reset() override
    {
        events.Reset();
        me->SetUnkillable(false);
        _furious = false;
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 2);
        if (Creature* morchok = instance->GetCreature(DATA_MORCHOK))
            JumpToSplitPosition(morchok->GetHomePosition(), SplitDistance);
    }

    void JustEngagedWith(Unit* /*who*/) override { }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (Creature* morchok = instance->GetCreature(DATA_MORCHOK))
            if (morchok->IsAlive() && morchok->IsEngaged() && !morchok->IsInEvadeMode())
                morchok->AI()->EnterEvadeMode(why);
    }

    void JustDied(Unit* /*killer*/) override
    {
        events.Reset();
        summons.DespawnAll();
        DespawnFragments();
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        // The shared health pool is handled by Morchok, who also takes the kill
        Creature* morchok = instance->GetCreature(DATA_MORCHOK);
        if (!morchok || !morchok->IsAlive() || attacker == me)
            return;

        uint32 const dealt = damage;
        damage = 0;
        Unit::DealDamage(attacker, morchok, dealt, 0, SELF_DAMAGE, SPELL_SCHOOL_MASK_NORMAL, nullptr, false);
    }

    void DoAction(int32 action) override
    {
        Milliseconds const delay = GetDifficulty() == RAID_DIFFICULTY_25MAN_HEROIC ? 5s : 6s;
        switch (action)
        {
            case ACTION_COPY_STOMP:
                events.ScheduleEvent(EVENT_STOMP, delay);
                break;
            case ACTION_COPY_CRYSTAL:
                events.ScheduleEvent(EVENT_RESONATING_CRYSTAL, delay);
                break;
            case ACTION_COPY_EARTHEN_VORTEX:
                events.CancelEvent(EVENT_STOMP);
                events.CancelEvent(EVENT_RESONATING_CRYSTAL);
                StartEarthenVortex();
                break;
            case ACTION_COPY_FURIOUS:
                DoCastSelf(SPELL_FURIOUS, true);
                break;
            case ACTION_COPY_BERSERK:
                DoCastSelf(SPELL_BERSERK, true);
                break;
            default:
                break;
        }
    }

    void ExecuteEvent(uint32 eventId) override
    {
        if (ExecuteSharedEvent(eventId))
            return;

        switch (eventId)
        {
            case EVENT_STOMP:
                DoCastSelf(SPELL_STOMP);
                break;
            case EVENT_RESONATING_CRYSTAL:
                CastCrystal();
                break;
            default:
                break;
        }
    }
};

struct npc_morchok_resonating_crystal : public NullCreatureAI
{
    npc_morchok_resonating_crystal(Creature* creature) : NullCreatureAI(creature), _explosionTimer(12 * IN_MILLISECONDS), _exploded(false) { }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_CRYSTAL_PERIODIC);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_exploded)
            return;

        if (_explosionTimer > diff)
        {
            _explosionTimer -= diff;
            return;
        }

        _exploded = true;
        me->RemoveAurasDueToSpell(SPELL_CRYSTAL_PERIODIC);
        ClearMarkers();
        DoCastSelf(SPELL_CRYSTAL_EXPLOSION, true);
        me->DespawnOrUnsummon(1s);
    }

    void LeavingWorld() override
    {
        ClearMarkers();
    }

    // Replaces the marked players, called with every pulse of the crystal
    void UpdateMarkers(std::list<WorldObject*> const& targets)
    {
        GuidSet marked;
        for (WorldObject* object : targets)
        {
            Unit* target = object->ToUnit();
            if (!target)
                continue;

            marked.insert(target->GetGUID());
            uint32 const spellId = GetMarkerSpell(me->GetExactDist2d(target));
            for (uint32 marker : { SPELL_CRYSTAL_SAFE, SPELL_CRYSTAL_WARNING, SPELL_CRYSTAL_DANGER })
                if (marker != spellId)
                    target->RemoveAurasDueToSpell(marker, me->GetGUID());

            if (!target->HasAura(spellId, me->GetGUID()))
                me->CastSpell(target, spellId, true);
        }

        for (ObjectGuid const& guid : _marked)
            if (!marked.count(guid))
                RemoveMarkers(guid);

        _marked = std::move(marked);
    }

private:
    static uint32 GetMarkerSpell(float distance)
    {
        if (distance <= 10.f)
            return SPELL_CRYSTAL_SAFE;

        return distance <= 20.f ? SPELL_CRYSTAL_WARNING : SPELL_CRYSTAL_DANGER;
    }

    void RemoveMarkers(ObjectGuid const& guid)
    {
        if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
            for (uint32 marker : { SPELL_CRYSTAL_SAFE, SPELL_CRYSTAL_WARNING, SPELL_CRYSTAL_DANGER })
                player->RemoveAurasDueToSpell(marker, me->GetGUID());
    }

    void ClearMarkers()
    {
        for (ObjectGuid const& guid : _marked)
            RemoveMarkers(guid);

        _marked.clear();
    }

    GuidSet _marked;
    uint32 _explosionTimer;
    bool _exploded;
};

// 55723 - Earthen Vortex, the visual which holds a player during the pull
struct npc_morchok_earthen_vortex : public NullCreatureAI
{
    npc_morchok_earthen_vortex(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        me->DespawnOrUnsummon(5s);
    }
};

// 103414, 108571, 109033, 109034 - Stomp
class spell_morchok_stomp : public SpellScript
{
    void CountTargets(std::list<WorldObject*>& targets)
    {
        _targetCount = uint32(targets.size());
        _doubleTargets.clear();

        Unit* victim = GetCaster()->GetVictim();
        if (victim)
            _doubleTargets.insert(victim->GetGUID());

        // The closest player beside the current target takes double damage as well
        std::list<WorldObject*> others = targets;
        others.remove(victim);
        if (others.empty())
            return;

        others.sort(Trinity::ObjectDistanceOrderPred(GetCaster()));
        _doubleTargets.insert(others.front()->GetGUID());
    }

    void SplitDamage(SpellEffIndex /*effIndex*/)
    {
        uint32 const shares = std::max<uint32>(1, _targetCount + uint32(_doubleTargets.size()));
        int32 damage = GetHitDamage() / int32(shares);
        if (_doubleTargets.count(GetHitUnit()->GetGUID()))
            damage *= 2;

        SetHitDamage(damage);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_morchok_stomp::CountTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_morchok_stomp::SplitDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }

    uint32 _targetCount = 0;
    GuidSet _doubleTargets;
};

static void SelectCrystalTargets(Unit* crystal, std::list<WorldObject*>& targets)
{
    uint32 const maxTargets = crystal->GetMap()->Is25ManRaid() ? 7 : 3;
    targets.sort(Trinity::ObjectDistanceOrderPred(crystal));
    if (targets.size() > maxTargets)
        targets.resize(maxTargets);
}

// 103528, 104573 - Resonating Crystal target selection
class spell_morchok_resonating_crystal_targeting : public SpellScript
{
    void MarkTargets(std::list<WorldObject*>& targets)
    {
        SelectCrystalTargets(GetCaster(), targets);
        if (Creature* crystal = GetCaster()->ToCreature())
            if (npc_morchok_resonating_crystal* ai = CAST_AI(npc_morchok_resonating_crystal, crystal->AI()))
                ai->UpdateMarkers(targets);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_morchok_resonating_crystal_targeting::MarkTargets, EFFECT_1, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};

// 103545, 108572, 110040, 110041 - Resonating Crystal
class spell_morchok_resonating_crystal_explosion : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        SelectCrystalTargets(GetCaster(), targets);
        _targetCount = uint32(targets.size());
    }

    void SplitDamage(SpellEffIndex /*effIndex*/)
    {
        if (!_targetCount)
            return;

        // The damage grows with the distance to the crystal
        float const distance = GetCaster()->GetExactDist2d(GetHitUnit());
        SetHitDamage(int32(float(GetHitDamage()) / float(_targetCount) * (1.f + distance / 10.f)));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_morchok_resonating_crystal_explosion::FilterTargets, EFFECT_ALL, TARGET_UNIT_DEST_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_morchok_resonating_crystal_explosion::SplitDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }

    uint32 _targetCount = 0;
};

// 103821, 110045, 110046, 110047 - Earthen Vortex
class spell_morchok_earthen_vortex : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        InstanceScript* instance = caster->GetInstanceScript();
        if (!instance)
            return;

        // Each twin pulls in the players who are closer to him
        Creature* twin = instance->GetCreature(caster->GetEntry() == NPC_KOHCROM ? DATA_MORCHOK : DATA_KOHCROM);
        if (!twin || !twin->IsAlive())
            return;

        targets.remove_if([caster, twin](WorldObject* target)
        {
            return target->GetExactDist2d(twin) < target->GetExactDist2d(caster);
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_morchok_earthen_vortex::FilterTargets, EFFECT_ALL, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};

// 103176 - Falling Fragments
class spell_morchok_falling_fragments : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        // Two fragments next to each other with every tick, together they form a ring with gaps around the boss
        Unit* target = GetTarget();
        float const angle = _angle + float(_count++) * 3.f * float(M_PI) / 5.f + frand(-0.1f, 0.1f);
        float const distance = frand(FragmentMinDistance, FragmentMaxDistance);
        for (float offset : { -0.08f, 0.08f })
        {
            // The fragments which are already standing must not stop the next ones
            Position pos = target->GetPosition();
            pos.m_positionX += std::cos(angle + offset) * distance;
            pos.m_positionY += std::sin(angle + offset) * distance;
            pos.m_positionZ += 10.f;
            target->UpdateAllowedPositionZ(pos.GetPositionX(), pos.GetPositionY(), pos.m_positionZ);
            target->CastSpell(pos, SPELL_FALLING_FRAGMENTS_MISSILE, true);
        }
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_morchok_falling_fragments::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }

    float _angle = frand(0.f, float(2 * M_PI));
    uint32 _count = 0;
};

// 103180 - Black Blood of the Earth
class spell_morchok_black_blood_splash : public SpellScript
{
    void SelectDestination(SpellDestination& dest)
    {
        // Every splash has its own place
        if (WorldLocation const* destination = GetExplTargetDest())
            dest.Relocate(*destination);
    }

    void HandleLaunch(SpellEffIndex effIndex)
    {
        // The triggered spell does not exist in the client, only the visual is needed
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_morchok_black_blood_splash::SelectDestination, EFFECT_0, TARGET_DEST_DEST_RANDOM);
        OnEffectLaunch.Register(&spell_morchok_black_blood_splash::HandleLaunch, EFFECT_0, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// 103785, 108570, 110287, 110288 - Black Blood of the Earth
class spell_morchok_black_blood_of_the_earth : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        std::vector<GameObject*> fragments;
        caster->GetGameObjectListWithEntryInGrid(fragments, GO_MORCHOK_FALLING_FRAGMENT, 100.f);

        targets.remove_if([caster, &fragments](WorldObject* target)
        {
            return std::any_of(fragments.begin(), fragments.end(), [caster, target](GameObject* fragment)
            {
                // Players who stand behind a fragment are out of the blood's reach
                float const fragmentDistance = caster->GetExactDist2d(fragment);
                return caster->GetExactDist2d(target) > fragmentDistance && fragment->IsInBetween(caster, target, 3.f);
            });
        });
    }

    // Achievement "Don't Stand So Close to Me": the blood pulses every second as long as Morchok is channeling
    void CheckDistances()
    {
        InstanceScript* instance = GetCaster()->GetInstanceScript();
        if (!instance)
            return;

        std::vector<Player*> players;
        instance->instance->DoOnPlayers([&players](Player* player)
        {
            if (player->IsAlive() && !player->IsGameMaster())
                players.push_back(player);
        });

        // Two players are too close to each other in a raid of 10 players, three in a raid of 25 players
        int32 const allowedNeighbors = instance->instance->Is25ManRaid() ? 1 : 0;
        for (Player const* player : players)
        {
            if (std::count_if(players.begin(), players.end(), [player](Player const* other) { return other != player && player->GetExactDist2d(other) < PersonalSpace; }) > allowedNeighbors)
            {
                instance->DoUpdateWorldState(WORLD_STATE_ID_DONT_STAND_SO_CLOSE_TO_ME, 1);
                return;
            }
        }
    }

    void Register() override
    {
        AfterCast.Register(&spell_morchok_black_blood_of_the_earth::CheckDistances);
        OnObjectAreaTargetSelect.Register(&spell_morchok_black_blood_of_the_earth::FilterTargets, EFFECT_ALL, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};
}

void AddSC_boss_morchok()
{
    using namespace DragonSoul;
    using namespace DragonSoul::Morchok;
    RegisterDragonSoulCreatureAI(boss_morchok);
    RegisterDragonSoulCreatureAI(npc_morchok_kohcrom);
    RegisterDragonSoulCreatureAI(npc_morchok_resonating_crystal);
    RegisterDragonSoulCreatureAI(npc_morchok_earthen_vortex);
    RegisterSpellScript(spell_morchok_stomp);
    RegisterSpellScript(spell_morchok_resonating_crystal_targeting);
    RegisterSpellScript(spell_morchok_resonating_crystal_explosion);
    RegisterSpellScript(spell_morchok_earthen_vortex);
    RegisterSpellScript(spell_morchok_falling_fragments);
    RegisterSpellScript(spell_morchok_black_blood_splash);
    RegisterSpellScript(spell_morchok_black_blood_of_the_earth);
}
