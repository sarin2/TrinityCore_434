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
#include "GameObject.h"
#include "icecrown_citadel.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuras.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Transport.h"
#include "TransportMgr.h"

namespace IcecrownCitadel::DeathbringerSaurfang
{
enum ScriptTexts
{
    // Deathbringer Saurfang
    SAY_INTRO_ALLIANCE_2            = 0,
    SAY_INTRO_ALLIANCE_3            = 1,
    SAY_INTRO_ALLIANCE_6            = 2,
    SAY_INTRO_ALLIANCE_7            = 3,
    SAY_INTRO_HORDE_2               = 4,
    SAY_INTRO_HORDE_4               = 5,
    SAY_INTRO_HORDE_9               = 6,
    SAY_AGGRO                       = 7,
    SAY_MARK_OF_THE_FALLEN_CHAMPION = 8,
    SAY_BLOOD_BEASTS                = 9,
    SAY_KILL                        = 10,
    SAY_FRENZY                      = 11,
    SAY_BERSERK                     = 12,
    SAY_DEATH                       = 13,
    EMOTE_SCENT_OF_BLOOD            = 14,

    // High Overlord Saurfang
    SAY_INTRO_HORDE_1               = 0,
    SAY_INTRO_HORDE_3               = 1,
    SAY_INTRO_HORDE_5               = 2,
    SAY_INTRO_HORDE_6               = 3,
    SAY_INTRO_HORDE_7               = 4,
    SAY_INTRO_HORDE_8               = 5,
    SAY_OUTRO_ALLIANCE_8            = 6,
    SAY_OUTRO_ALLIANCE_12           = 7, // kneel after WP reached
    SAY_OUTRO_ALLIANCE_13           = 8,
    SAY_OUTRO_ALLIANCE_14           = 9,
    SAY_OUTRO_ALLIANCE_15           = 10,
    SAY_OUTRO_HORDE_1               = 11,
    SAY_OUTRO_HORDE_2               = 12,
    SAY_OUTRO_HORDE_3               = 13,
    SAY_OUTRO_HORDE_4               = 14,
    EMOTE_OUTRO_ALLIANCE_NOD        = 19,

    // Muradin Bronzebeard
    SAY_INTRO_ALLIANCE_1            = 0,
    SAY_INTRO_ALLIANCE_4            = 1,
    SAY_INTRO_ALLIANCE_5            = 2,
    SAY_OUTRO_ALLIANCE_1            = 3,
    SAY_OUTRO_ALLIANCE_2            = 4,
    SAY_OUTRO_ALLIANCE_3            = 5,
    SAY_OUTRO_ALLIANCE_4            = 6,
    SAY_OUTRO_ALLIANCE_5            = 7,
    SAY_OUTRO_ALLIANCE_6            = 8,
    SAY_OUTRO_ALLIANCE_7            = 9,
    SAY_OUTRO_ALLIANCE_9            = 10,
    SAY_OUTRO_ALLIANCE_10           = 11,
    SAY_OUTRO_ALLIANCE_21           = 12,

    // Lady Jaina Proudmoore
    SAY_OUTRO_ALLIANCE_17           = 0,
    SAY_OUTRO_ALLIANCE_19           = 1,
    EMOTE_OUTRO_ALLIANCE_SMILE      = 2,

    // King Varian Wrynn
    SAY_OUTRO_ALLIANCE_11           = 0,
    SAY_OUTRO_ALLIANCE_16           = 1,
    SAY_OUTRO_ALLIANCE_18           = 2,
    SAY_OUTRO_ALLIANCE_20           = 3,
};

enum Spells
{
    // Deathbringer Saurfang
    SPELL_ZERO_POWER                          = 72242,
    SPELL_GRIP_OF_AGONY                       = 70572, // Intro
    SPELL_BLOOD_LINK                          = 72178,
    SPELL_MARK_OF_THE_FALLEN_CHAMPION_S       = 72256,
    SPELL_RUNE_OF_BLOOD_S                     = 72408,

    SPELL_SUMMON_BLOOD_BEAST                  = 72172,
    SPELL_SUMMON_BLOOD_BEAST_25_MAN           = 72356, // Additional cast, does not replace
    SPELL_FRENZY                              = 72737,
    SPELL_BLOOD_NOVA_TRIGGER                  = 72378,
    SPELL_BLOOD_NOVA                          = 72380,
    SPELL_BLOOD_POWER                         = 72371,
    SPELL_BLOOD_LINK_POWER                    = 72195,
    SPELL_BLOOD_LINK_DUMMY                    = 72202,
    SPELL_MARK_OF_THE_FALLEN_CHAMPION         = 72293,
    SPELL_BOILING_BLOOD                       = 72385,
    SPELL_RUNE_OF_BLOOD                       = 72410,

    // Blood Beast
    SPELL_BLOOD_LINK_BEAST                    = 72176,
    SPELL_RESISTANT_SKIN                      = 72723,
    SPELL_SCENT_OF_BLOOD                      = 72769, // Heroic only

    SPELL_RIDE_VEHICLE                        = 70640, // Outro
    SPELL_ACHIEVEMENT                         = 72928,
    SPELL_REMOVE_MARKS_OF_THE_FALLEN_CHAMPION = 72257,
    SPELL_PERMANENT_FEIGN_DEATH               = 70628,
    SPELL_TELEPORT_VISUAL                     = 51347
};

// Helper to get id of the aura on different modes (HasAura(baseId) wont work)
#define BOILING_BLOOD_HELPER RAID_MODE<int32>(72385, 72441, 72442, 72443)

enum EventTypes
{
    EVENT_INTRO_ALLIANCE_1      = 1,
    EVENT_INTRO_ALLIANCE_2      = 2,
    EVENT_INTRO_ALLIANCE_3      = 3,
    EVENT_INTRO_ALLIANCE_4      = 4,
    EVENT_INTRO_ALLIANCE_5      = 5,
    EVENT_INTRO_ALLIANCE_6      = 6,
    EVENT_INTRO_ALLIANCE_7      = 7,

    EVENT_INTRO_HORDE_1         = 8,
    EVENT_INTRO_HORDE_2         = 9,
    EVENT_INTRO_HORDE_3         = 10,
    EVENT_INTRO_HORDE_4         = 11,
    EVENT_INTRO_HORDE_5         = 12,
    EVENT_INTRO_HORDE_6         = 13,
    EVENT_INTRO_HORDE_7         = 14,
    EVENT_INTRO_HORDE_8         = 15,
    EVENT_INTRO_HORDE_9         = 16,

    EVENT_INTRO_FINISH          = 17,

    EVENT_BERSERK               = 18,
    EVENT_SUMMON_BLOOD_BEAST    = 19,
    EVENT_BOILING_BLOOD         = 20,
    EVENT_BLOOD_NOVA            = 21,
    EVENT_RUNE_OF_BLOOD         = 22,
    EVENT_SCENT_OF_BLOOD        = 52,

    EVENT_OUTRO_ALLIANCE_1      = 23,
    EVENT_OUTRO_ALLIANCE_2      = 24,
    EVENT_OUTRO_ALLIANCE_3      = 25,
    EVENT_OUTRO_ALLIANCE_4      = 26,
    EVENT_OUTRO_ALLIANCE_5      = 27,
    EVENT_OUTRO_ALLIANCE_6      = 28,
    EVENT_OUTRO_ALLIANCE_7      = 29,
    EVENT_OUTRO_ALLIANCE_8      = 30,
    EVENT_OUTRO_ALLIANCE_9      = 31,
    EVENT_OUTRO_ALLIANCE_10     = 32,
    EVENT_OUTRO_ALLIANCE_11     = 33,
    EVENT_OUTRO_ALLIANCE_12     = 34,
    EVENT_OUTRO_ALLIANCE_13     = 35,
    EVENT_OUTRO_ALLIANCE_14     = 36,
    EVENT_OUTRO_ALLIANCE_15     = 37,
    EVENT_OUTRO_ALLIANCE_16     = 38,
    EVENT_OUTRO_ALLIANCE_17     = 39,
    EVENT_OUTRO_ALLIANCE_18     = 40,
    EVENT_OUTRO_ALLIANCE_19     = 41,
    EVENT_OUTRO_ALLIANCE_20     = 42,
    EVENT_OUTRO_ALLIANCE_21     = 43,

    EVENT_OUTRO_HORDE_1         = 44,
    EVENT_OUTRO_HORDE_2         = 45,
    EVENT_OUTRO_HORDE_3         = 46,
    EVENT_OUTRO_HORDE_4         = 47,
    EVENT_OUTRO_HORDE_5         = 48,
    EVENT_OUTRO_HORDE_6         = 49,
    EVENT_OUTRO_HORDE_7         = 50,
    EVENT_OUTRO_HORDE_8         = 51,

    // Steps of the Alliance outro without a line of their own
    EVENT_OUTRO_LOOK_OUT        = 53,
    EVENT_OUTRO_MEET            = 54,
    EVENT_OUTRO_ON_BOARD        = 55,
    EVENT_OUTRO_APPROACH        = 56,
    EVENT_OUTRO_RETURN          = 57,
    EVENT_OUTRO_NOD             = 58,
    EVENT_OUTRO_BOARD           = 59,
    EVENT_OUTRO_DEPART          = 60,
    EVENT_OUTRO_SMILE           = 61,
    EVENT_OUTRO_LEAVE           = 62,
    EVENT_OUTRO_DECK            = 63,
    EVENT_OUTRO_REMOVE_ZEPPELIN = 64,

    // Camp on the rise, both factions
    EVENT_CAMP_TELEPORTERS      = 65,
    EVENT_CAMP_WORKERS          = 66,
    EVENT_CAMP_WORK             = 67,
    EVENT_CAMP_BUILD            = 68,
    EVENT_CAMP_VENDORS          = 69,
    EVENT_CAMP_FACING           = 70
};

enum Phases
{
    PHASE_INTRO_A       = 1,
    PHASE_INTRO_H       = 2,
    PHASE_COMBAT        = 3
};

enum Actions
{
    ACTION_START_EVENT                  = -3781300,
    ACTION_CONTINUE_INTRO               = -3781301,
    ACTION_CHARGE                       = -3781302,
    ACTION_START_OUTRO                  = -3781303,
    ACTION_DESPAWN                      = -3781304,
    ACTION_INTERRUPT_INTRO              = -3781305,
    ACTION_MARK_OF_THE_FALLEN_CHAMPION  = -72293,
};

enum Misc
{
    DATA_MADE_A_MESS                    = 45374613, // 4537, 4613 are achievement IDs

    GOSSIP_MENU_MURADIN_BRONZEBEARD     = 10934,
    GOSSIP_MENU_HIGH_OVERLORD_SAURFANG  = 10952
};

enum MovePoints
{
    POINT_SAURFANG          = 3781300,
    POINT_FIRST_STEP        = 3781301,
    POINT_CHARGE            = 3781302,
    POINT_CHOKE             = 3781303,
    POINT_CORPSE            = 3781304,
    POINT_FINAL             = 3781305,
    POINT_OUTRO             = 3781306,
    POINT_EXIT              = 5,        // waypoint id
};

Position const deathbringerPos = {-496.3542f, 2211.33f, 541.1138f, 0.0f};
Position const firstStepPos = {-541.3177f, 2211.365f, 539.2921f, 0.0f};

Position const chargePos[6] =
{
    {-509.6505f, 2211.377f, 539.2872f, 0.0f}, // High Overlord Saurfang/Muradin Bronzebeard
    {-508.7480f, 2211.897f, 539.2870f, 0.0f}, // front left
    {-509.2929f, 2211.411f, 539.2870f, 0.0f}, // front right
    {-506.6607f, 2211.367f, 539.2870f, 0.0f}, // back middle
    {-506.1137f, 2213.306f, 539.2870f, 0.0f}, // back left
    {-509.0040f, 2211.743f, 539.2870f, 0.0f}  // back right
};

Position const chokePos[6] =
{
    {-514.4834f, 2211.334f, 549.2887f, 0.0f}, // High Overlord Saurfang/Muradin Bronzebeard
    {-510.1081f, 2211.592f, 546.3773f, 0.0f}, // front left
    {-513.3210f, 2211.396f, 551.2882f, 0.0f}, // front right
    {-507.3684f, 2210.353f, 545.7497f, 0.0f}, // back middle
    {-507.0486f, 2212.999f, 545.5512f, 0.0f}, // back left
    {-510.7041f, 2211.069f, 546.5298f, 0.0f}  // back right
};

Position const finalPos = {-563.7552f, 2211.328f, 538.7848f, 0.0f};

// Alliance outro
Position const lookOutPos = {-524.0f, 2228.0f, 539.2920f, 1.57f};
Position const muradinPos = {-529.0f, 2221.0f, 539.2920f, 0.54f};
Position const zeppelinDeckPos = {5.1f, 14.0f, -17.6f, 0.0f}; // relative to the zeppelin
Position const zeppelinRailPos = {-521.8f, 2238.2f, 539.3740f, 4.71f};
Position const overlordPos = {-524.0f, 2224.0f, 539.2920f, 3.68f};
Position const portalPos = {-535.0f, 2226.0f, 539.2920f, 5.90f};
Position const varianPos = {-530.5f, 2225.5f, 539.2920f, 6.05f};
Position const jainaPos = {-532.5f, 2227.5f, 539.2920f, 6.05f};

uint32 const OUTRO_MARINES = 5;
Position const marinePos[OUTRO_MARINES] =
{
    {-531.6f, 2219.5f, 539.2920f, 0.54f},
    {-533.4f, 2222.5f, 539.2920f, 0.54f},
    {-529.8f, 2216.5f, 539.2920f, 0.54f},
    {-528.0f, 2213.5f, 539.2920f, 0.54f},
    {-534.5f, 2218.0f, 539.2920f, 0.54f}
};

// Muradin and his marines take their post at the edge of the rise
Position const muradinDeckPos = {-561.0f, 2211.3f, 539.2910f, 0.0f};
Position const marineDeckPos[OUTRO_MARINES] =
{
    {-562.0f, 2207.2f, 539.2910f, 0.0f},
    {-562.0f, 2209.6f, 539.2910f, 0.0f},
    {-562.0f, 2213.2f, 539.2910f, 0.0f},
    {-562.0f, 2215.4f, 539.2910f, 0.0f},
    {-563.5f, 2211.4f, 539.2910f, 0.0f}
};

// Camp on the rise
uint32 const CAMP_WORKERS = 2;
float const CAMP_WORKER_SPEED = 2.5f;

Position const campTeleporterPos[CAMP_WORKERS] =
{
    {-562.5f, 2220.5f, 539.2910f, 0.0f},
    {-562.5f, 2202.5f, 539.2910f, 0.0f}
};

Position const campWorkerPos[CAMP_WORKERS] =
{
    {-528.0f, 2231.5f, 539.2920f, 2.36f},
    {-523.5f, 2236.0f, 539.2920f, 2.36f}
};

struct CampSpawn
{
    uint32 Entry;
    Position Pos;
};

uint32 const CAMP_VENDORS = 2;

struct CampTemplate
{
    uint32 Teleporter;
    uint32 Worker;
    CampSpawn Vendors[CAMP_VENDORS];
    std::vector<CampSpawn> Objects;
};

CampTemplate const allianceCamp =
{
    GO_ALLIANCE_TELEPORTER_SE, NPC_SE_ALLIANCE_MASON,
    {
        { NPC_SE_BRAZIE_GETZ,      {-526.4f, 2232.4f, 539.2920f, 5.50f} },
        { NPC_SE_SHELY_STEELBOWELS,{-522.0f, 2236.4f, 539.2920f, 5.50f} }
    },
    {
        { GO_ALLIANCE_TENT_SE,     {-529.0f, 2235.0f, 539.2920f, 5.50f} },
        { GO_ALLIANCE_TENT_SE,     {-524.8f, 2239.2f, 539.2920f, 5.50f} },
        { GO_ALLIANCE_BANNER_SE,   {-528.7f, 2238.9f, 539.2920f, 5.50f} },
        { GO_FORGE_SE,             {-521.3f, 2242.7f, 539.2920f, 4.71f} },
        { GO_ANVIL_SE,             {-519.6f, 2240.6f, 539.2920f, 5.50f} }
    }
};

CampTemplate const hordeCamp =
{
    GO_HORDE_TELEPORTER_SE, NPC_SE_WARSONG_PEON,
    {
        { NPC_SE_CANDITH_TOMAS,    {-527.0f, 2229.0f, 539.2920f, 5.50f} },
        { NPC_SE_MORGAN_DAYBLAZE,  {-520.3f, 2235.8f, 539.2920f, 5.50f} }
    },
    {
        { GO_HORDE_TENT_1_SE,      {-531.0f, 2233.0f, 539.2920f, 5.50f} },
        { GO_HORDE_TENT_2_SE,      {-524.5f, 2240.0f, 539.2920f, 5.50f} },
        { GO_FORGE_SE,             {-519.0f, 2244.0f, 539.2920f, 4.71f} },
        { GO_ANVIL_SE,             {-517.3f, 2242.0f, 539.2920f, 5.50f} }
    }
};

// Two workers come out of teleporters at the edge of the rise, build a camp and leave, then the vendors arrive
class RiseCamp
{
    public:
        RiseCamp(Creature* owner, CampTemplate const& camp) : _owner(owner), _camp(camp) { }

        void Start()
        {
            _owner->setActive(true);
            _events.ScheduleEvent(EVENT_CAMP_TELEPORTERS, 7000);
            _events.ScheduleEvent(EVENT_CAMP_WORKERS, 8500);
            _events.ScheduleEvent(EVENT_CAMP_WORK, 29500);
            _events.ScheduleEvent(EVENT_CAMP_BUILD, 40500);
            _events.ScheduleEvent(EVENT_CAMP_VENDORS, 48000);
            _events.ScheduleEvent(EVENT_CAMP_FACING, 71000);
        }

        // The raid comes back after the kill. The camp lies in another grid than its owner and may still be there
        void SummonFinished()
        {
            if (!_owner->FindNearestGameObject(_camp.Teleporter, 100.0f))
                SummonTeleporters();

            if (!_owner->FindNearestGameObject(_camp.Objects.front().Entry, 100.0f))
                SummonObjects();

            for (CampSpawn const& vendor : _camp.Vendors)
                if (!_owner->FindNearestCreature(vendor.Entry, 100.0f))
                    _owner->SummonCreature(vendor.Entry, vendor.Pos);
        }

        void Update(uint32 diff)
        {
            _events.Update(diff);
            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_CAMP_TELEPORTERS:
                        SummonTeleporters();
                        break;
                    case EVENT_CAMP_WORKERS:
                        for (uint32 i = 0; i < CAMP_WORKERS; ++i)
                            if (Creature* worker = _owner->SummonCreature(_camp.Worker, campTeleporterPos[i], TEMPSUMMON_TIMED_DESPAWN, 60000))
                            {
                                _workerGUIDs[i] = worker->GetGUID();
                                worker->SetWalk(true);
                                worker->GetMotionMaster()->MovePoint(POINT_OUTRO, campWorkerPos[i], true, CAMP_WORKER_SPEED);
                            }
                        break;
                    case EVENT_CAMP_WORK:
                        for (uint32 i = 0; i < CAMP_WORKERS; ++i)
                            if (Creature* worker = ObjectAccessor::GetCreature(*_owner, _workerGUIDs[i]))
                            {
                                worker->SetFacingTo(campWorkerPos[i].GetOrientation());
                                worker->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_WORK);
                            }
                        break;
                    case EVENT_CAMP_BUILD:
                        SummonObjects();
                        for (uint32 i = 0; i < CAMP_WORKERS; ++i)
                            if (Creature* worker = ObjectAccessor::GetCreature(*_owner, _workerGUIDs[i]))
                            {
                                worker->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
                                worker->SetWalk(false);
                                worker->GetMotionMaster()->MovePoint(POINT_OUTRO, campTeleporterPos[i]);
                                worker->DespawnOrUnsummon(7000);
                            }
                        break;
                    case EVENT_CAMP_VENDORS:
                        for (uint32 i = 0; i < CAMP_VENDORS; ++i)
                            if (Creature* vendor = _owner->SummonCreature(_camp.Vendors[i].Entry, campTeleporterPos[i]))
                            {
                                _vendorGUIDs[i] = vendor->GetGUID();
                                vendor->SetHomePosition(_camp.Vendors[i].Pos);
                                vendor->SetWalk(true);
                                vendor->GetMotionMaster()->MovePoint(POINT_OUTRO, _camp.Vendors[i].Pos);
                            }
                        break;
                    case EVENT_CAMP_FACING:
                        for (uint32 i = 0; i < CAMP_VENDORS; ++i)
                            if (Creature* vendor = ObjectAccessor::GetCreature(*_owner, _vendorGUIDs[i]))
                                vendor->SetFacingTo(_camp.Vendors[i].Pos.GetOrientation());
                        _owner->setActive(false);
                        break;
                }
            }
        }

    private:
        void SummonObject(uint32 entry, Position const& pos)
        {
            _owner->SummonGameObject(entry, pos, QuaternionData::fromEulerAnglesZYX(pos.GetOrientation(), 0.0f, 0.0f), 0);
        }

        void SummonTeleporters()
        {
            for (Position const& pos : campTeleporterPos)
                SummonObject(_camp.Teleporter, pos);
        }

        void SummonObjects()
        {
            for (CampSpawn const& object : _camp.Objects)
                SummonObject(object.Entry, object.Pos);
        }

        Creature* _owner;
        CampTemplate const& _camp;
        EventMap _events;
        ObjectGuid _workerGUIDs[CAMP_WORKERS];
        ObjectGuid _vendorGUIDs[CAMP_VENDORS];
};

class boss_deathbringer_saurfang : public CreatureScript
{
    public:
        boss_deathbringer_saurfang() : CreatureScript("boss_deathbringer_saurfang") { }

        struct boss_deathbringer_saurfangAI : public BossAI
        {
            boss_deathbringer_saurfangAI(Creature* creature) : BossAI(creature, DATA_DEATHBRINGER_SAURFANG), _introDone(false), _frenzied(false), _dead(false)
            {
                ASSERT(creature->GetVehicleKit()); // we dont actually use it, just check if exists
                _fallenChampionCastCount = 0;
            }

            void Reset() override
            {
                if (_dead)
                    return;
                _Reset();
                events.SetPhase(PHASE_COMBAT);
                _frenzied = false;
                _dead = false;
                me->SetPower(POWER_ENERGY, 0);
                DoCastSelf(SPELL_ZERO_POWER, true);
                DoCastSelf(SPELL_BLOOD_LINK, true);
                DoCastSelf(SPELL_BLOOD_POWER, true);
                DoCastSelf(SPELL_MARK_OF_THE_FALLEN_CHAMPION_S, true);
                DoCastSelf(SPELL_RUNE_OF_BLOOD_S, true);
                me->RemoveAurasDueToSpell(SPELL_BERSERK);
                me->RemoveAurasDueToSpell(SPELL_FRENZY);
            }

            void JustAppeared() override
            {
                BossAI::JustAppeared();
                ResetBloodPower(); // creatures get full power after Reset() when they are created
            }

            void ResetBloodPower()
            {
                me->SetPower(POWER_ENERGY, 0);
                if (Aura* bloodPower = me->GetAura(SPELL_BLOOD_POWER))
                    bloodPower->RecalculateAmountOfEffects();
            }

            void JustEngagedWith(Unit* who) override
            {
                if (_dead)
                    return;

                if (!instance->CheckRequiredBosses(DATA_DEATHBRINGER_SAURFANG, who->ToPlayer()))
                {
                    EnterEvadeMode(EVADE_REASON_OTHER);
                    instance->DoCastSpellOnPlayers(LIGHT_S_HAMMER_TELEPORT);
                    return;
                }

                // oh just screw intro, enter combat - no exploits please
                me->setActive(true);
                DoZoneInCombat();

                events.Reset();
                events.SetPhase(PHASE_COMBAT);
                me->SetImmuneToPC(false);
                if (!_introDone)
                {
                    DoCastSelf(SPELL_GRIP_OF_AGONY);
                    if (Creature* creature = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_SAURFANG_EVENT_NPC)))
                        creature->AI()->DoAction(ACTION_INTERRUPT_INTRO);
                }

                _introDone = true;

                Talk(SAY_AGGRO);
                events.ScheduleEvent(EVENT_SUMMON_BLOOD_BEAST, 40000, 0, PHASE_COMBAT);
                events.ScheduleEvent(EVENT_BERSERK, IsHeroic() ? 360000 : 480000, 0, PHASE_COMBAT);
                events.ScheduleEvent(EVENT_BOILING_BLOOD, 15500, 0, PHASE_COMBAT);
                events.ScheduleEvent(EVENT_BLOOD_NOVA, 17000, 0, PHASE_COMBAT);
                events.ScheduleEvent(EVENT_RUNE_OF_BLOOD, 20000, 0, PHASE_COMBAT);

                _fallenChampionCastCount = 0;
                ResetBloodPower();
                instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_MARK_OF_THE_FALLEN_CHAMPION);
                instance->SetBossState(DATA_DEATHBRINGER_SAURFANG, IN_PROGRESS);
            }

            void JustDied(Unit* /*killer*/) override
            {
            }

            void AttackStart(Unit* victim) override
            {
                if (me->IsImmuneToPC())
                    return;

                ScriptedAI::AttackStart(victim);
            }

            void EnterEvadeMode(EvadeReason why) override
            {
                ScriptedAI::EnterEvadeMode(why);
                if (_introDone)
                    me->SetImmuneToPC(false);
            }

            void JustReachedHome() override
            {
                if (_dead)
                    return;
                _JustReachedHome();
                Reset();
                instance->SetBossState(DATA_DEATHBRINGER_SAURFANG, FAIL);
                instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_MARK_OF_THE_FALLEN_CHAMPION);
            }

            void KilledUnit(Unit* victim) override
            {
                if (victim->GetTypeId() == TYPEID_PLAYER)
                    Talk(SAY_KILL);
            }

            void DamageTaken(Unit* /*attacker*/, uint32& damage) override
            {
                if (damage >= me->GetHealth())
                    damage = me->GetHealth() - 1;

                if (!_frenzied && HealthBelowPct(31)) // AT 30%, not below
                {
                    _frenzied = true;
                    DoCastSelf(SPELL_FRENZY, true);
                    Talk(SAY_FRENZY);
                }

                if (!_dead && me->GetHealth()-damage < FightWonValue)
                {
                    _dead = true;
                    _JustDied();
                    _EnterEvadeMode();
                    me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                    me->SetImmuneToPC(true);
                    me->RemoveAurasOnEvade();
                    DoCastAOE(SPELL_REMOVE_MARKS_OF_THE_FALLEN_CHAMPION);
                    DoCastSelf(SPELL_ACHIEVEMENT, true);
                    Talk(SAY_DEATH);
                    DoCastSelf(SPELL_REPUTATION_BOSS_KILL, true);
                    DoCastSelf(SPELL_PERMANENT_FEIGN_DEATH);

                    // his body lies here until the outro is over, he must not come back if the instance unloads before
                    me->SetRespawnTime(me->GetRespawnDelay());
                    me->SaveRespawnTime();

                    if (Creature* creature = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_SAURFANG_EVENT_NPC)))
                        creature->AI()->DoAction(ACTION_START_OUTRO);
                }
            }

            void JustSummoned(Creature* summon) override
            {
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1, 0.0f, true))
                {
                    if (target->GetTransport())
                    {
                        summon->DespawnOrUnsummon(1);
                        EnterEvadeMode(EVADE_REASON_OTHER);
                        return;
                    }

                    summon->AI()->AttackStart(target);
                }

                summon->CastSpell(summon, SPELL_BLOOD_LINK_BEAST, true);
                summon->CastSpell(summon, SPELL_RESISTANT_SKIN, true);
                summons.Summon(summon);
                DoZoneInCombat(summon);
            }

            void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
            {
                summons.Despawn(summon);
            }

            void MovementInform(uint32 type, uint32 id) override
            {
                if (type != POINT_MOTION_TYPE && id != POINT_SAURFANG)
                    return;

                instance->HandleGameObject(instance->GetGuidData(GO_SAURFANG_S_DOOR), false);
            }

            void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
            {
                if (target->GetTransport())
                {
                    EnterEvadeMode(EVADE_REASON_OTHER);
                    return;
                }

                switch (spell->Id)
                {
                    case SPELL_MARK_OF_THE_FALLEN_CHAMPION:
                        Talk(SAY_MARK_OF_THE_FALLEN_CHAMPION);
                        break;
                    case 72255: // Mark of the Fallen Champion, triggered id
                    case 72444:
                    case 72445:
                    case 72446:
                        if (me->GetPower(POWER_ENERGY) != me->GetMaxPower(POWER_ENERGY))
                            target->CastSpell(nullptr, SPELL_BLOOD_LINK_DUMMY, CastSpellExtraArgs(true).AddSpellBP0(1));
                        break;
                    default:
                        break;
                }
            }

            void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
            {
                if (spell->Id == SPELL_BLOOD_LINK_POWER)
                    if (Aura* bloodPower = me->GetAura(SPELL_BLOOD_POWER))
                        bloodPower->RecalculateAmountOfEffects();
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim() && !(events.IsInPhase(PHASE_INTRO_A) || events.IsInPhase(PHASE_INTRO_H)))
                    return;

                events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_INTRO_ALLIANCE_2:
                            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                            me->SetFaction(FACTION_UNDEAD_SCOURGE);
                            Talk(SAY_INTRO_ALLIANCE_2);
                            break;
                        case EVENT_INTRO_ALLIANCE_3:
                            Talk(SAY_INTRO_ALLIANCE_3);
                            break;
                        case EVENT_INTRO_ALLIANCE_6:
                            Talk(SAY_INTRO_ALLIANCE_6);
                            Talk(SAY_INTRO_ALLIANCE_7);
                            DoCastSelf(SPELL_GRIP_OF_AGONY);
                            break;
                        case EVENT_INTRO_HORDE_2:
                            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                            me->SetFaction(FACTION_UNDEAD_SCOURGE);
                            Talk(SAY_INTRO_HORDE_2);
                            break;
                        case EVENT_INTRO_HORDE_4:
                            Talk(SAY_INTRO_HORDE_4);
                            break;
                        case EVENT_INTRO_HORDE_9:
                            DoCastSelf(SPELL_GRIP_OF_AGONY);
                            Talk(SAY_INTRO_HORDE_9);
                            break;
                        case EVENT_INTRO_FINISH:
                            events.SetPhase(PHASE_COMBAT);
                            _introDone = true;
                            me->SetImmuneToPC(false);
                            break;
                        case EVENT_SUMMON_BLOOD_BEAST:
                            for (uint32 i10 = 0; i10 < 2; ++i10)
                                DoCastSelf(SPELL_SUMMON_BLOOD_BEAST + i10);
                            if (Is25ManRaid())
                                for (uint32 i25 = 0; i25 < 3; ++i25)
                                    DoCastSelf(SPELL_SUMMON_BLOOD_BEAST_25_MAN + i25);
                            Talk(SAY_BLOOD_BEASTS);
                            events.ScheduleEvent(EVENT_SUMMON_BLOOD_BEAST, 40000, 0, PHASE_COMBAT);
                            if (IsHeroic())
                                events.ScheduleEvent(EVENT_SCENT_OF_BLOOD, 10000, 0, PHASE_COMBAT);
                            break;
                        case EVENT_BLOOD_NOVA:
                            DoCastAOE(SPELL_BLOOD_NOVA_TRIGGER);
                            events.ScheduleEvent(EVENT_BLOOD_NOVA, urand(20000, 25000), 0, PHASE_COMBAT);
                            break;
                        case EVENT_RUNE_OF_BLOOD:
                            DoCastVictim(SPELL_RUNE_OF_BLOOD);
                            events.ScheduleEvent(EVENT_RUNE_OF_BLOOD, urand(20000, 25000), 0, PHASE_COMBAT);
                            break;
                        case EVENT_BOILING_BLOOD:
                            DoCastSelf(SPELL_BOILING_BLOOD);
                            events.ScheduleEvent(EVENT_BOILING_BLOOD, urand(15000, 20000), 0, PHASE_COMBAT);
                            break;
                        case EVENT_BERSERK:
                            DoCastSelf(SPELL_BERSERK);
                            Talk(SAY_BERSERK);
                            break;
                        case EVENT_SCENT_OF_BLOOD:
                            if (!summons.empty())
                            {
                                Talk(EMOTE_SCENT_OF_BLOOD);
                                DoCastAOE(SPELL_SCENT_OF_BLOOD);
                            }
                            break;
                        default:
                            break;
                    }

                    if (me->HasUnitState(UNIT_STATE_CASTING))
                        return;
                }

                DoMeleeAttackIfReady();
            }

            uint32 GetData(uint32 type) const override
            {
                if (type == DATA_MADE_A_MESS)
                    if (_fallenChampionCastCount < RAID_MODE<uint32>(3, 5, 3, 5))
                        return 1;

                return 0;
            }

            // intro setup
            void DoAction(int32 action) override
            {
                switch (action)
                {
                    case PHASE_INTRO_A:
                    case PHASE_INTRO_H:
                    {
                        // controls what events will execute
                        events.SetPhase(uint32(action));

                        me->SetHomePosition(deathbringerPos.GetPositionX(), deathbringerPos.GetPositionY(), deathbringerPos.GetPositionZ(), me->GetOrientation());
                        me->GetMotionMaster()->MovePoint(POINT_SAURFANG, deathbringerPos.GetPositionX(), deathbringerPos.GetPositionY(), deathbringerPos.GetPositionZ());

                        events.ScheduleEvent(EVENT_INTRO_ALLIANCE_2, 2000, 0, PHASE_INTRO_A);
                        events.ScheduleEvent(EVENT_INTRO_ALLIANCE_3, 19000, 0, PHASE_INTRO_A);

                        events.ScheduleEvent(EVENT_INTRO_HORDE_2, 4300, 0, PHASE_INTRO_H);
                        break;
                    }
                    case ACTION_CONTINUE_INTRO:
                    {
                        if (_introDone)
                            return;

                        events.ScheduleEvent(EVENT_INTRO_ALLIANCE_6, 12500, 0, PHASE_INTRO_A);
                        events.ScheduleEvent(EVENT_INTRO_FINISH, 17500, 0, PHASE_INTRO_A);

                        events.ScheduleEvent(EVENT_INTRO_HORDE_4, 8000, 0, PHASE_INTRO_H);
                        events.ScheduleEvent(EVENT_INTRO_HORDE_9, 58000, 0, PHASE_INTRO_H);
                        events.ScheduleEvent(EVENT_INTRO_FINISH, 68000, 0, PHASE_INTRO_H);
                        break;
                    }
                    case ACTION_MARK_OF_THE_FALLEN_CHAMPION:
                    {
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1, 0.0f, true, true, -SPELL_MARK_OF_THE_FALLEN_CHAMPION))
                        {
                            ++_fallenChampionCastCount;
                            DoCast(target, SPELL_MARK_OF_THE_FALLEN_CHAMPION);
                            ResetBloodPower();
                        }
                        break;
                    }
                    default:
                        break;
                }
            }

            bool CanAIAttack(Unit const* target) const override
            {
                if (target->GetTransport())
                    return false;

                return BossAI::CanAIAttack(target);
            }

            static uint32 const FightWonValue;

        private:
            uint32 _fallenChampionCastCount;
            bool _introDone;
            bool _frenzied;   // faster than iterating all auras to find Frenzy
            bool _dead;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetIcecrownCitadelAI<boss_deathbringer_saurfangAI>(creature);
        }
};

uint32 const boss_deathbringer_saurfang::boss_deathbringer_saurfangAI::FightWonValue = 100000;

static void CarryBody(Creature* deathbringer, Creature* highOverlord)
{
    deathbringer->CastSpell(highOverlord, SPELL_RIDE_VEHICLE, true);  // for the packet logs.
    deathbringer->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
    deathbringer->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_DROWNED);
}

class npc_high_overlord_saurfang_icc : public CreatureScript
{
    public:
        npc_high_overlord_saurfang_icc() : CreatureScript("npc_high_overlord_saurfang_icc") { }

        struct npc_high_overlord_saurfangAI : public ScriptedAI
        {
            npc_high_overlord_saurfangAI(Creature* creature) : ScriptedAI(creature), _camp(creature, hordeCamp)
            {
                ASSERT(creature->GetVehicleKit());
                _instance = me->GetInstanceScript();
            }

            void Reset() override
            {
                _events.Reset();
            }

            void JustAppeared() override
            {
                ScriptedAI::JustAppeared();

                // he also stands at Light's Hammer and comes to the rise in the outro of the Alliance
                if (!me->IsSummon() && me->GetPositionX() < -400.0f && _instance->GetBossState(DATA_DEATHBRINGER_SAURFANG) == DONE)
                {
                    GuardBroadcast([](Creature* guard)
                    {
                        if (!guard->IsSummon())
                            guard->DespawnOrUnsummon();
                    });
                    Leave();
                    _camp.SummonFinished();
                }
            }

            // Nobody sees him any more, but the camp belongs to him
            void Leave()
            {
                me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                me->SetVisible(false);
            }

            bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
            {
                if (menuId == GOSSIP_MENU_HIGH_OVERLORD_SAURFANG)
                {
                    player->PlayerTalkClass->SendCloseGossip();
                    DoAction(ACTION_START_EVENT);
                }
                return false;
            }

            void GuardBroadcast(std::function<void(Creature*)>&& action) const
            {
                std::vector<Creature*> guardList;
                GetCreatureListWithEntryInGrid(guardList, me, NPC_SE_KOR_KRON_REAVER, 100.0f);
                for (Creature* guard : guardList)
                    action(guard);
            }

            void DoAction(int32 action) override
            {
                switch (action)
                {
                    case ACTION_START_EVENT:
                    {
                        // Prevent crashes
                        if (_events.IsInPhase(PHASE_INTRO_A) || _events.IsInPhase(PHASE_INTRO_H))
                            return;

                        std::list<Creature*> guardList;
                        GetCreatureListWithEntryInGrid(guardList, me, NPC_SE_KOR_KRON_REAVER, 20.0f);
                        guardList.sort(Trinity::ObjectDistanceOrderPred(me));
                        uint32 x = 1;
                        for (auto itr = guardList.begin(); itr != guardList.end(); ++x, ++itr)
                            (*itr)->AI()->SetData(0, x);

                        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                        Talk(SAY_INTRO_HORDE_1);
                        _events.SetPhase(PHASE_INTRO_H);
                        _events.ScheduleEvent(EVENT_INTRO_HORDE_3, 23000, 0, PHASE_INTRO_H);
                        _instance->HandleGameObject(_instance->GetGuidData(GO_SAURFANG_S_DOOR), true);
                        if (Creature* deathbringer = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_DEATHBRINGER_SAURFANG)))
                            deathbringer->AI()->DoAction(PHASE_INTRO_H);
                        break;
                    }
                    case ACTION_START_OUTRO:
                    {
                        me->RemoveAurasDueToSpell(SPELL_GRIP_OF_AGONY);
                        me->setActive(true);
                        _events.ScheduleEvent(EVENT_OUTRO_HORDE_1, 9000);    // say
                        _events.ScheduleEvent(EVENT_OUTRO_HORDE_2, 20000);   // move
                        me->SetDisableGravity(false);
                        me->GetMotionMaster()->MoveFall();
                        GuardBroadcast([](Creature* guard)
                        {
                            guard->AI()->DoAction(ACTION_DESPAWN);
                        });
                        break;
                    }
                    case ACTION_INTERRUPT_INTRO:
                    {
                        _events.Reset();
                        GuardBroadcast([](Creature* guard)
                        {
                            guard->AI()->DoAction(ACTION_DESPAWN);
                        });
                        break;
                    }
                    default:
                        break;
                }
            }

            void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
            {
                if (spell->Id == SPELL_GRIP_OF_AGONY)
                {
                    me->SetDisableGravity(true);
                    me->GetMotionMaster()->MovePoint(POINT_CHOKE, chokePos[0]);
                }
            }

            void MovementInform(uint32 type, uint32 id) override
            {
                if (type == POINT_MOTION_TYPE)
                {
                    switch (id)
                    {
                        case POINT_FIRST_STEP:
                            me->SetWalk(false);
                            Talk(SAY_INTRO_HORDE_3);
                            _events.ScheduleEvent(EVENT_INTRO_HORDE_5, 18000, 0, PHASE_INTRO_H);
                            _events.ScheduleEvent(EVENT_INTRO_HORDE_6, 35000, 0, PHASE_INTRO_H);
                            _events.ScheduleEvent(EVENT_INTRO_HORDE_7, 51000, 0, PHASE_INTRO_H);
                            _events.ScheduleEvent(EVENT_INTRO_HORDE_8, 56000, 0, PHASE_INTRO_H);
                            if (Creature* deathbringer = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_DEATHBRINGER_SAURFANG)))
                                deathbringer->AI()->DoAction(ACTION_CONTINUE_INTRO);
                            break;
                        case POINT_CORPSE:
                            if (Creature* deathbringer = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_DEATHBRINGER_SAURFANG)))
                                me->SetFacingToObject(deathbringer);
                            me->SetStandState(UNIT_STAND_STATE_KNEEL);
                            Talk(SAY_OUTRO_HORDE_2);
                            _events.ScheduleEvent(EVENT_OUTRO_HORDE_3, 10000);   // say
                            _events.ScheduleEvent(EVENT_OUTRO_HORDE_4, 18000);   // cast
                            _events.ScheduleEvent(EVENT_OUTRO_HORDE_5, 20000);   // move
                            _events.ScheduleEvent(EVENT_OUTRO_HORDE_6, 44000);   // say
                            _events.ScheduleEvent(EVENT_OUTRO_HORDE_7, 50000);   // leave
                            break;
                        default:
                            break;
                    }
                }
                else if (type == WAYPOINT_MOTION_TYPE && id == POINT_EXIT)
                {
                    std::list<Creature*> guards;
                    GetCreatureListWithEntryInGrid(guards, me, NPC_KOR_KRON_GENERAL, 50.0f);
                    for (std::list<Creature*>::iterator itr = guards.begin(); itr != guards.end(); ++itr)
                        (*itr)->DespawnOrUnsummon();
                    me->DespawnOrUnsummon();
                }
            }

            void UpdateAI(uint32 diff) override
            {
                _events.Update(diff);
                while (uint32 eventId = _events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_INTRO_HORDE_3:
                            me->SetWalk(true);
                            me->GetMotionMaster()->MovePoint(POINT_FIRST_STEP, firstStepPos.GetPositionX(), firstStepPos.GetPositionY(), firstStepPos.GetPositionZ());
                            break;
                        case EVENT_INTRO_HORDE_5:
                            Talk(SAY_INTRO_HORDE_5);
                            break;
                        case EVENT_INTRO_HORDE_6:
                            Talk(SAY_INTRO_HORDE_6);
                            break;
                        case EVENT_INTRO_HORDE_7:
                            Talk(SAY_INTRO_HORDE_7);
                            break;
                        case EVENT_INTRO_HORDE_8:
                            Talk(SAY_INTRO_HORDE_8);
                            GuardBroadcast([](Creature* guard)
                            {
                                guard->AI()->DoAction(ACTION_CHARGE);
                            });
                            me->GetMotionMaster()->MoveCharge(chargePos[0].GetPositionX(), chargePos[0].GetPositionY(), chargePos[0].GetPositionZ(), 8.5f, POINT_CHARGE);
                            break;
                        case EVENT_OUTRO_HORDE_1:   // say
                            Talk(SAY_OUTRO_HORDE_1);
                            break;
                        case EVENT_OUTRO_HORDE_2:   // move
                            if (Creature* deathbringer = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_DEATHBRINGER_SAURFANG)))
                            {
                                float x, y, z;
                                deathbringer->GetClosePoint(x, y, z, deathbringer->GetCombatReach());
                                me->SetWalk(true);
                                me->GetMotionMaster()->MovePoint(POINT_CORPSE, x, y, z);
                            }
                            break;
                        case EVENT_OUTRO_HORDE_3:   // say
                            Talk(SAY_OUTRO_HORDE_3);
                            break;
                        case EVENT_OUTRO_HORDE_4:   // cast
                            me->SetStandState(UNIT_STAND_STATE_STAND);
                            if (Creature* deathbringer = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_DEATHBRINGER_SAURFANG)))
                                CarryBody(deathbringer, me);
                            break;
                        case EVENT_OUTRO_HORDE_5:   // move
                            me->GetMotionMaster()->MovePoint(POINT_FINAL, finalPos);
                            break;
                        case EVENT_OUTRO_HORDE_6:   // say
                            Talk(SAY_OUTRO_HORDE_4);
                            break;
                        case EVENT_OUTRO_HORDE_7:   // leave
                            if (Creature* deathbringer = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_DEATHBRINGER_SAURFANG)))
                                deathbringer->DespawnOrUnsummon();
                            Leave();
                            _camp.Start();
                            break;
                    }
                }

                _camp.Update(diff);
            }

        private:
            EventMap _events;
            InstanceScript* _instance;
            RiseCamp _camp;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetIcecrownCitadelAI<npc_high_overlord_saurfangAI>(creature);
        }
};

class npc_muradin_bronzebeard_icc : public CreatureScript
{
    public:
        npc_muradin_bronzebeard_icc() : CreatureScript("npc_muradin_bronzebeard_icc") { }

        struct npc_muradin_bronzebeard_iccAI : public ScriptedAI
        {
            npc_muradin_bronzebeard_iccAI(Creature* creature) : ScriptedAI(creature), _camp(creature, allianceCamp)
            {
                _instance = me->GetInstanceScript();
            }

            void Reset() override
            {
                _events.Reset();
            }

            void JustAppeared() override
            {
                ScriptedAI::JustAppeared();

                // the raid comes back after the kill
                if (me->GetPositionX() < -400.0f && _instance->GetBossState(DATA_DEATHBRINGER_SAURFANG) == DONE)
                {
                    me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                    me->SetHomePosition(muradinDeckPos);
                    me->NearTeleportTo(muradinDeckPos);
                    GuardBroadcast([](Creature* guard)
                    {
                        if (!guard->IsSummon())
                            guard->DespawnOrUnsummon();
                    });

                    if (!me->FindNearestCreature(NPC_SE_SKYBREAKER_MARINE, 100.0f))
                        for (Position const& pos : marineDeckPos)
                            me->SummonCreature(NPC_SE_SKYBREAKER_MARINE, pos);
                    _camp.SummonFinished();
                }
            }

            bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
            {
                if (menuId == GOSSIP_MENU_MURADIN_BRONZEBEARD)
                {
                    player->PlayerTalkClass->SendCloseGossip();
                    DoAction(ACTION_START_EVENT);
                }
                return false;
            }

            void GuardBroadcast(std::function<void(Creature*)>&& action) const
            {
                std::vector<Creature*> guardList;
                GetCreatureListWithEntryInGrid(guardList, me, NPC_SE_SKYBREAKER_MARINE, 100.0f);
                for (Creature* guard : guardList)
                    action(guard);
            }

            void DoAction(int32 action) override
            {
                switch (action)
                {
                    case ACTION_START_EVENT:
                    {
                        // Prevent crashes
                        if (_events.IsInPhase(PHASE_INTRO_A) || _events.IsInPhase(PHASE_INTRO_H))
                            return;

                        _events.SetPhase(PHASE_INTRO_A);
                        std::list<Creature*> guardList;
                        GetCreatureListWithEntryInGrid(guardList, me, NPC_SE_SKYBREAKER_MARINE, 20.0f);
                        guardList.sort(Trinity::ObjectDistanceOrderPred(me));
                        uint32 x = 1;
                        for (auto itr = guardList.begin(); itr != guardList.end(); ++x, ++itr)
                            (*itr)->AI()->SetData(0, x);

                        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                        Talk(SAY_INTRO_ALLIANCE_1);
                        _events.ScheduleEvent(EVENT_INTRO_ALLIANCE_4, 25000, 0, PHASE_INTRO_A);
                        _instance->HandleGameObject(_instance->GetGuidData(GO_SAURFANG_S_DOOR), true);
                        if (Creature* deathbringer = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_DEATHBRINGER_SAURFANG)))
                            deathbringer->AI()->DoAction(PHASE_INTRO_A);
                        break;
                    }
                    case ACTION_START_OUTRO:
                    {
                        me->RemoveAurasDueToSpell(SPELL_GRIP_OF_AGONY);
                        me->setActive(true);
                        me->SetDisableGravity(false);
                        me->GetMotionMaster()->MoveFall();
                        GuardBroadcast([](Creature* guard)
                        {
                            guard->AI()->DoAction(ACTION_DESPAWN);
                        });

                        _events.Reset();
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_4, 3500);    // zeppelin
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_1, 6000);    // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_2, 17000);   // say
                        _events.ScheduleEvent(EVENT_OUTRO_LOOK_OUT, 19000);     // move
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_3, 26500);   // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_5, 42000);   // say
                        _events.ScheduleEvent(EVENT_OUTRO_ON_BOARD, 44500);
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_6, 57000);   // jump
                        _events.ScheduleEvent(EVENT_OUTRO_MEET, 58500);         // move
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_7, 65000);   // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_8, 74000);   // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_9, 84000);   // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_10, 94000);  // portal
                        _events.ScheduleEvent(EVENT_OUTRO_APPROACH, 97000);
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_11, 100500); // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_12, 103000); // move
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_13, 126500); // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_14, 132000); // cast
                        _events.ScheduleEvent(EVENT_OUTRO_RETURN, 133000);      // move
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_15, 148000); // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_16, 157500); // say
                        _events.ScheduleEvent(EVENT_OUTRO_NOD, 178000);
                        _events.ScheduleEvent(EVENT_OUTRO_BOARD, 180000);       // move
                        _events.ScheduleEvent(EVENT_OUTRO_DEPART, 188000);
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_17, 189000); // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_18, 193500); // say
                        _events.ScheduleEvent(EVENT_OUTRO_SMILE, 200000);
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_19, 202500); // say
                        _events.ScheduleEvent(EVENT_OUTRO_REMOVE_ZEPPELIN, 208000);
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_20, 212000); // say
                        _events.ScheduleEvent(EVENT_OUTRO_ALLIANCE_21, 225500); // say
                        _events.ScheduleEvent(EVENT_OUTRO_LEAVE, 231000);
                        _events.ScheduleEvent(EVENT_OUTRO_DECK, 238000);
                        break;
                    }
                    case ACTION_INTERRUPT_INTRO:
                        _events.Reset();
                        GuardBroadcast([](Creature* guard)
                        {
                            guard->AI()->DoAction(ACTION_DESPAWN);
                        });
                        break;
                }
            }

            void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
            {
                if (spell->Id == SPELL_GRIP_OF_AGONY)
                {
                    me->SetDisableGravity(true);
                    me->GetMotionMaster()->MovePoint(POINT_CHOKE, chokePos[0]);
                }
            }

            void MovementInform(uint32 type, uint32 id) override
            {
                if (type == POINT_MOTION_TYPE && id == POINT_FIRST_STEP)
                {
                    me->SetWalk(false);
                    Talk(SAY_INTRO_ALLIANCE_4);
                    _events.ScheduleEvent(EVENT_INTRO_ALLIANCE_5, 7000, 0, PHASE_INTRO_A);
                    if (Creature* deathbringer = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_DEATHBRINGER_SAURFANG)))
                        deathbringer->AI()->DoAction(ACTION_CONTINUE_INTRO);
                }
                else if (type == WAYPOINT_MOTION_TYPE && id == POINT_EXIT)
                {
                    std::list<Creature*> guards;
                    GetCreatureListWithEntryInGrid(guards, me, NPC_ALLIANCE_COMMANDER, 50.0f);
                    for (std::list<Creature*>::iterator itr = guards.begin(); itr != guards.end(); ++itr)
                        (*itr)->DespawnOrUnsummon();
                    me->DespawnOrUnsummon();
                }
            }

            void UpdateAI(uint32 diff) override
            {
                _events.Update(diff);
                while (uint32 eventId = _events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_INTRO_ALLIANCE_4:
                            me->SetWalk(true);
                            me->GetMotionMaster()->MovePoint(POINT_FIRST_STEP, firstStepPos.GetPositionX(), firstStepPos.GetPositionY(), firstStepPos.GetPositionZ());
                            break;
                        case EVENT_INTRO_ALLIANCE_5:
                            Talk(SAY_INTRO_ALLIANCE_5);
                            GuardBroadcast([](Creature* guard)
                            {
                                guard->AI()->DoAction(ACTION_CHARGE);
                            });
                            me->GetMotionMaster()->MoveCharge(chargePos[0].GetPositionX(), chargePos[0].GetPositionY(), chargePos[0].GetPositionZ(), 8.5f, POINT_CHARGE);
                            break;
                        case EVENT_OUTRO_ALLIANCE_1:
                            Talk(SAY_OUTRO_ALLIANCE_1);
                            break;
                        case EVENT_OUTRO_ALLIANCE_2:
                            if (Creature* deathbringer = GetDeathbringer())
                                me->SetFacingToObject(deathbringer);
                            Talk(SAY_OUTRO_ALLIANCE_2);
                            break;
                        case EVENT_OUTRO_LOOK_OUT:
                            WalkTo(me, lookOutPos);
                            break;
                        case EVENT_OUTRO_ALLIANCE_3:
                            me->SetFacingTo(lookOutPos.GetOrientation());
                            Talk(SAY_OUTRO_ALLIANCE_3);
                            break;
                        case EVENT_OUTRO_ALLIANCE_4:
                            // the stop on its path is shorter than the talk
                            if (Transport* zeppelin = sTransportMgr->CreateTransport(GO_ZEPPELIN_HORDE_SE, me->GetMap()))
                            {
                                _zeppelinGUID = zeppelin->GetGUID();
                                zeppelin->EnableMovement(false);
                            }
                            break;
                        case EVENT_OUTRO_ALLIANCE_5:
                            Talk(SAY_OUTRO_ALLIANCE_5);
                            WalkTo(me, muradinPos);
                            for (uint32 i = 0; i < OUTRO_MARINES; ++i)
                                if (Creature* marine = me->SummonCreature(NPC_SE_SKYBREAKER_MARINE, finalPos))
                                {
                                    marine->GetMotionMaster()->MovePoint(POINT_OUTRO, marinePos[i]);
                                    _marineGUIDs[i] = marine->GetGUID();
                                }
                            break;
                        case EVENT_OUTRO_ON_BOARD:
                            BoardZeppelin();
                            break;
                        case EVENT_OUTRO_ALLIANCE_6:
                            me->SetFacingTo(muradinPos.GetOrientation());
                            for (uint32 i = 0; i < OUTRO_MARINES; ++i)
                                if (Creature* marine = ObjectAccessor::GetCreature(*me, _marineGUIDs[i]))
                                    marine->SetFacingTo(marinePos[i].GetOrientation());

                            if (Creature* passenger = GetHighOverlord())
                            {
                                Position deck = passenger->GetPosition();
                                passenger->DespawnOrUnsummon();
                                if (Creature* highOverlord = me->SummonCreature(NPC_SE_HIGH_OVERLORD_SAURFANG, deck))
                                {
                                    _highOverlordGUID = highOverlord->GetGUID();
                                    highOverlord->setActive(true);
                                    highOverlord->GetMotionMaster()->MoveJump(zeppelinRailPos, 8.0f, 8.0f);
                                }
                            }
                            break;
                        case EVENT_OUTRO_MEET:
                            WalkTo(GetHighOverlord(), overlordPos);
                            break;
                        case EVENT_OUTRO_ALLIANCE_7:
                            Talk(SAY_OUTRO_ALLIANCE_7);
                            break;
                        case EVENT_OUTRO_ALLIANCE_8:
                            TalkFor(GetHighOverlord(), SAY_OUTRO_ALLIANCE_8);
                            break;
                        case EVENT_OUTRO_ALLIANCE_9:
                            Talk(SAY_OUTRO_ALLIANCE_9);
                            break;
                        case EVENT_OUTRO_ALLIANCE_10:
                            me->SummonGameObject(GO_PORTAL_TO_STORMWIND_SE, portalPos, QuaternionData::fromEulerAnglesZYX(portalPos.GetOrientation(), 0.0f, 0.0f), 8);
                            break;
                        case EVENT_OUTRO_APPROACH:
                            _varianGUID = SummonFromPortal(NPC_SE_KING_VARIAN_WRYNN, varianPos);
                            _jainaGUID = SummonFromPortal(NPC_SE_JAINA_PROUDMOORE, jainaPos);
                            break;
                        case EVENT_OUTRO_ALLIANCE_11:
                            TalkFor(GetCreature(_varianGUID), SAY_OUTRO_ALLIANCE_11);
                            break;
                        case EVENT_OUTRO_ALLIANCE_12:
                            if (Creature* deathbringer = GetDeathbringer())
                                if (Creature* highOverlord = GetHighOverlord())
                                {
                                    Position corpse;
                                    deathbringer->GetClosePoint(corpse.m_positionX, corpse.m_positionY, corpse.m_positionZ, deathbringer->GetCombatReach());
                                    WalkTo(highOverlord, corpse);
                                }
                            break;
                        case EVENT_OUTRO_ALLIANCE_13:
                            if (Creature* highOverlord = GetHighOverlord())
                            {
                                if (Creature* deathbringer = GetDeathbringer())
                                    highOverlord->SetFacingToObject(deathbringer);
                                highOverlord->SetStandState(UNIT_STAND_STATE_KNEEL);
                                highOverlord->AI()->Talk(SAY_OUTRO_ALLIANCE_13);
                            }
                            break;
                        case EVENT_OUTRO_ALLIANCE_14:
                            if (Creature* highOverlord = GetHighOverlord())
                            {
                                highOverlord->SetStandState(UNIT_STAND_STATE_STAND);
                                if (Creature* deathbringer = GetDeathbringer())
                                    CarryBody(deathbringer, highOverlord);
                            }
                            break;
                        case EVENT_OUTRO_RETURN:
                            WalkTo(GetHighOverlord(), overlordPos);
                            break;
                        case EVENT_OUTRO_ALLIANCE_15:
                            if (Creature* highOverlord = GetHighOverlord())
                            {
                                if (Creature* varian = GetCreature(_varianGUID))
                                    highOverlord->SetFacingToObject(varian);
                                highOverlord->AI()->Talk(SAY_OUTRO_ALLIANCE_15);
                            }
                            break;
                        case EVENT_OUTRO_ALLIANCE_16:
                            TalkFor(GetCreature(_varianGUID), SAY_OUTRO_ALLIANCE_16);
                            break;
                        case EVENT_OUTRO_NOD:
                            TalkFor(GetHighOverlord(), EMOTE_OUTRO_ALLIANCE_NOD);
                            break;
                        case EVENT_OUTRO_BOARD:
                            WalkTo(GetHighOverlord(), zeppelinRailPos);
                            break;
                        case EVENT_OUTRO_DEPART:
                            if (Creature* deathbringer = GetDeathbringer())
                                deathbringer->DespawnOrUnsummon();
                            if (Creature* highOverlord = GetHighOverlord())
                                highOverlord->DespawnOrUnsummon();
                            BoardZeppelin();
                            if (Transport* zeppelin = ObjectAccessor::GetTransport(*me, _zeppelinGUID))
                                zeppelin->EnableMovement(true);
                            break;
                        case EVENT_OUTRO_ALLIANCE_17:
                            TalkFor(GetCreature(_jainaGUID), SAY_OUTRO_ALLIANCE_17);
                            break;
                        case EVENT_OUTRO_ALLIANCE_18:
                            if (Creature* varian = GetCreature(_varianGUID))
                            {
                                if (Creature* jaina = GetCreature(_jainaGUID))
                                {
                                    varian->SetFacingToObject(jaina);
                                    jaina->SetFacingToObject(varian);
                                }
                                varian->AI()->Talk(SAY_OUTRO_ALLIANCE_18);
                            }
                            break;
                        case EVENT_OUTRO_SMILE:
                            TalkFor(GetCreature(_jainaGUID), EMOTE_OUTRO_ALLIANCE_SMILE);
                            break;
                        case EVENT_OUTRO_ALLIANCE_19:
                            TalkFor(GetCreature(_jainaGUID), SAY_OUTRO_ALLIANCE_19);
                            break;
                        case EVENT_OUTRO_REMOVE_ZEPPELIN:
                            if (Transport* zeppelin = ObjectAccessor::GetTransport(*me, _zeppelinGUID))
                                zeppelin->AddObjectToRemoveList();
                            break;
                        case EVENT_OUTRO_ALLIANCE_20:
                            if (Creature* varian = GetCreature(_varianGUID))
                            {
                                varian->SetFacingToObject(me);
                                me->SetFacingToObject(varian);
                                varian->AI()->Talk(SAY_OUTRO_ALLIANCE_20);
                            }
                            break;
                        case EVENT_OUTRO_ALLIANCE_21:
                            Talk(SAY_OUTRO_ALLIANCE_21);
                            break;
                        case EVENT_OUTRO_LEAVE:
                            for (ObjectGuid guid : { _varianGUID, _jainaGUID })
                                if (Creature* creature = GetCreature(guid))
                                {
                                    creature->CastSpell(creature, SPELL_TELEPORT_VISUAL, true);
                                    creature->DespawnOrUnsummon(500);
                                }
                            RunTo(me, muradinDeckPos);
                            for (uint32 i = 0; i < OUTRO_MARINES; ++i)
                                RunTo(GetCreature(_marineGUIDs[i]), marineDeckPos[i]);
                            _camp.Start();
                            break;
                        case EVENT_OUTRO_DECK:
                            me->SetFacingTo(muradinDeckPos.GetOrientation());
                            for (uint32 i = 0; i < OUTRO_MARINES; ++i)
                                if (Creature* marine = GetCreature(_marineGUIDs[i]))
                                    marine->SetFacingTo(marineDeckPos[i].GetOrientation());
                            break;
                    }
                }

                _camp.Update(diff);
            }

        private:
            Creature* GetCreature(ObjectGuid guid) const { return ObjectAccessor::GetCreature(*me, guid); }
            Creature* GetHighOverlord() const { return GetCreature(_highOverlordGUID); }
            Creature* GetDeathbringer() const { return GetCreature(_instance->GetGuidData(DATA_DEATHBRINGER_SAURFANG)); }

            static void TalkFor(Creature* creature, uint8 textId)
            {
                if (creature)
                    creature->AI()->Talk(textId);
            }

            static void WalkTo(Creature* creature, Position const& pos)
            {
                if (!creature)
                    return;

                creature->SetWalk(true);
                creature->GetMotionMaster()->MovePoint(POINT_OUTRO, pos);
            }

            static void RunTo(Creature* creature, Position const& pos)
            {
                if (!creature)
                    return;

                creature->SetHomePosition(pos);
                creature->SetWalk(false);
                creature->GetMotionMaster()->MovePoint(POINT_OUTRO, pos);
            }

            // The High Overlord is a passenger while he is on the zeppelin
            void BoardZeppelin()
            {
                if (Transport* zeppelin = ObjectAccessor::GetTransport(*me, _zeppelinGUID))
                    if (Creature* passenger = zeppelin->SummonPassenger(NPC_SE_HIGH_OVERLORD_SAURFANG, zeppelinDeckPos, TEMPSUMMON_MANUAL_DESPAWN))
                        _highOverlordGUID = passenger->GetGUID();
            }

            ObjectGuid SummonFromPortal(uint32 entry, Position const& pos)
            {
                Creature* creature = me->SummonCreature(entry, portalPos);
                if (!creature)
                    return ObjectGuid::Empty;

                creature->setActive(true);
                WalkTo(creature, pos);
                return creature->GetGUID();
            }

            EventMap _events;
            InstanceScript* _instance;
            ObjectGuid _zeppelinGUID;
            ObjectGuid _highOverlordGUID;
            ObjectGuid _varianGUID;
            ObjectGuid _jainaGUID;
            ObjectGuid _marineGUIDs[OUTRO_MARINES];
            RiseCamp _camp;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetIcecrownCitadelAI<npc_muradin_bronzebeard_iccAI>(creature);
        }
};

class npc_saurfang_event : public CreatureScript
{
    public:
        npc_saurfang_event() : CreatureScript("npc_saurfang_event") { }

        struct npc_saurfang_eventAI : public ScriptedAI
        {
            npc_saurfang_eventAI(Creature* creature) : ScriptedAI(creature)
            {
                _index = 0;
            }

            void SetData(uint32 type, uint32 data) override
            {
                if (!(!type && data && data < 6))
                    return;
                _index = data;
            }

            void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
            {
                if (spell->Id == SPELL_GRIP_OF_AGONY)
                {
                    me->SetDisableGravity(true);
                    me->GetMotionMaster()->MovePoint(POINT_CHOKE, chokePos[_index]);
                }
            }

            void DoAction(int32 action) override
            {
                if (action == ACTION_CHARGE && _index)
                    me->GetMotionMaster()->MoveCharge(chargePos[_index].GetPositionX(), chargePos[_index].GetPositionY(), chargePos[_index].GetPositionZ(), 13.0f, POINT_CHARGE);
                else if (action == ACTION_DESPAWN)
                    me->DespawnOrUnsummon();
            }

        private:
            uint32 _index;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetIcecrownCitadelAI<npc_saurfang_eventAI>(creature);
        }
};

class spell_deathbringer_blood_link : public SpellScriptLoader
{
    public:
        spell_deathbringer_blood_link() : SpellScriptLoader("spell_deathbringer_blood_link") { }

        class spell_deathbringer_blood_link_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_BLOOD_LINK_POWER, SPELL_BLOOD_POWER });
            }

            void HandleDummy(SpellEffIndex /*effIndex*/)
            {
                GetHitUnit()->CastSpell(GetHitUnit(), SPELL_BLOOD_LINK_POWER, CastSpellExtraArgs(true).AddSpellBP0(GetEffectValue()));
                PreventHitDefaultEffect(EFFECT_0);
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_deathbringer_blood_link_SpellScript::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_deathbringer_blood_link_SpellScript();
        }
};

class spell_deathbringer_blood_link_aura : public SpellScriptLoader
{
    public:
        spell_deathbringer_blood_link_aura() : SpellScriptLoader("spell_deathbringer_blood_link_aura") { }

        class spell_deathbringer_blood_link_AuraScript : public AuraScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_MARK_OF_THE_FALLEN_CHAMPION });
            }

            void HandlePeriodicTick(AuraEffect const* /*aurEff*/)
            {
                PreventDefaultAction();
                if (GetUnitOwner()->GetPowerType() == POWER_ENERGY && GetUnitOwner()->GetPower(POWER_ENERGY) == GetUnitOwner()->GetMaxPower(POWER_ENERGY))
                    if (Creature* saurfang = GetUnitOwner()->ToCreature())
                        saurfang->AI()->DoAction(ACTION_MARK_OF_THE_FALLEN_CHAMPION);
            }

            void Register() override
            {
                OnEffectPeriodic.Register(&spell_deathbringer_blood_link_AuraScript::HandlePeriodicTick, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_deathbringer_blood_link_AuraScript();
        }
};

class spell_deathbringer_blood_power : public SpellScriptLoader
{
    public:
        spell_deathbringer_blood_power() : SpellScriptLoader("spell_deathbringer_blood_power") { }

        class spell_deathbringer_blood_power_SpellScript : public SpellScript
        {
            void ModAuraValue()
            {
                if (Aura* aura = GetHitAura())
                    aura->RecalculateAmountOfEffects();
            }

            void Register() override
            {
                AfterHit.Register(&spell_deathbringer_blood_power_SpellScript::ModAuraValue);
            }
        };

        class spell_deathbringer_blood_power_AuraScript : public AuraScript
        {
            void RecalculateHook(AuraEffect const* /*aurEffect*/, int32& amount, bool& canBeRecalculated)
            {
                amount = int32(GetUnitOwner()->GetPower(POWER_ENERGY));
                canBeRecalculated = true;
            }

            void Register() override
            {
                DoEffectCalcAmount.Register(&spell_deathbringer_blood_power_AuraScript::RecalculateHook, EFFECT_0, SPELL_AURA_MOD_SCALE);
                DoEffectCalcAmount.Register(&spell_deathbringer_blood_power_AuraScript::RecalculateHook, EFFECT_1, SPELL_AURA_MOD_DAMAGE_PERCENT_DONE);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_deathbringer_blood_power_SpellScript();
        }

        AuraScript* GetAuraScript() const override
        {
            return new spell_deathbringer_blood_power_AuraScript();
        }
};

class spell_deathbringer_rune_of_blood : public SpellScriptLoader
{
    public:
        spell_deathbringer_rune_of_blood() : SpellScriptLoader("spell_deathbringer_rune_of_blood") { }

        class spell_deathbringer_rune_of_blood_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_BLOOD_LINK_DUMMY });
            }

            void HandleScript(SpellEffIndex effIndex)
            {
                PreventHitDefaultEffect(effIndex);  // make this the default handler
                GetHitUnit()->CastSpell(nullptr, SPELL_BLOOD_LINK_DUMMY, CastSpellExtraArgs(true).AddSpellBP0(1));
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_deathbringer_rune_of_blood_SpellScript::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_deathbringer_rune_of_blood_SpellScript();
        }
};

// 72176 - Blood Beast's Blood Link
class spell_deathbringer_blood_beast_blood_link : public SpellScriptLoader
{
    public:
        spell_deathbringer_blood_beast_blood_link() : SpellScriptLoader("spell_deathbringer_blood_beast_blood_link") { }

        class spell_deathbringer_blood_beast_blood_link_AuraScript : public AuraScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_BLOOD_LINK_DUMMY });
            }

            void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
            {
                PreventDefaultAction();
                eventInfo.GetProcTarget()->CastSpell(nullptr, SPELL_BLOOD_LINK_DUMMY, CastSpellExtraArgs(aurEff).AddSpellBP0(3));
            }

            void Register() override
            {
                OnEffectProc.Register(&spell_deathbringer_blood_beast_blood_link_AuraScript::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_deathbringer_blood_beast_blood_link_AuraScript();
        }
};

class spell_deathbringer_blood_nova : public SpellScriptLoader
{
    public:
        spell_deathbringer_blood_nova() : SpellScriptLoader("spell_deathbringer_blood_nova") { }

        class spell_deathbringer_blood_nova_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_BLOOD_LINK_DUMMY });
            }

            void HandleScript(SpellEffIndex effIndex)
            {
                PreventHitDefaultEffect(effIndex);  // make this the default handler
                GetHitUnit()->CastSpell(nullptr, SPELL_BLOOD_LINK_DUMMY, CastSpellExtraArgs(true).AddSpellBP0(2));
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_deathbringer_blood_nova_SpellScript::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_deathbringer_blood_nova_SpellScript();
        }
};

class spell_deathbringer_blood_nova_targeting : public SpellScriptLoader
{
    public:
        spell_deathbringer_blood_nova_targeting() : SpellScriptLoader("spell_deathbringer_blood_nova_targeting") { }

        class spell_deathbringer_blood_nova_targeting_SpellScript : public SpellScript
        {
            void FilterTargetsInitial(std::list<WorldObject*>& targets)
            {
                if (targets.empty())
                    return;

                // select one random target, preferring ranged targets
                uint32 targetsAtRange = 0;
                uint32 const minTargets = uint32(GetCaster()->GetMap()->Is25ManRaid() ? 10 : 4);
                targets.sort(Trinity::ObjectDistanceOrderPred(GetCaster(), false));

                // get target count at range
                for (std::list<WorldObject*>::iterator itr = targets.begin(); itr != targets.end(); ++itr, ++targetsAtRange)
                    if ((*itr)->GetDistance(GetCaster()) < 12.0f)
                        break;

                // If not enough ranged targets are present just select anyone
                if (targetsAtRange < minTargets)
                    targetsAtRange = uint32(targets.size());

                std::list<WorldObject*>::const_iterator itr = targets.begin();
                std::advance(itr, urand(0, targetsAtRange - 1));
                target = *itr;
                targets.clear();
                targets.push_back(target);
            }

            // use the same target for first and second effect
            void FilterTargetsSubsequent(std::list<WorldObject*>& unitList)
            {
                unitList.clear();
                if (!target)
                    return;

                unitList.push_back(target);
            }

            void HandleForceCast(SpellEffIndex /*effIndex*/)
            {
                GetCaster()->CastSpell(GetHitUnit(), uint32(GetEffectValue()), TRIGGERED_FULL_MASK);
            }

            void Register() override
            {
                OnObjectAreaTargetSelect.Register(&spell_deathbringer_blood_nova_targeting_SpellScript::FilterTargetsInitial, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
                OnObjectAreaTargetSelect.Register(&spell_deathbringer_blood_nova_targeting_SpellScript::FilterTargetsSubsequent, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
                OnEffectHitTarget.Register(&spell_deathbringer_blood_nova_targeting_SpellScript::HandleForceCast, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
            }

            WorldObject* target = nullptr;
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_deathbringer_blood_nova_targeting_SpellScript();
        }
};

class spell_deathbringer_boiling_blood : public SpellScriptLoader
{
    public:
        spell_deathbringer_boiling_blood() : SpellScriptLoader("spell_deathbringer_boiling_blood") { }

        class spell_deathbringer_boiling_blood_SpellScript : public SpellScript
        {
            bool Load() override
            {
                return GetCaster()->GetTypeId() == TYPEID_UNIT;
            }

            void FilterTargets(std::list<WorldObject*>& targets)
            {
                targets.remove(GetCaster()->GetVictim());
                if (targets.empty())
                    return;

                Trinity::Containers::RandomResize(targets, GetCaster()->GetMap()->Is25ManRaid() ? 3 : 1);
            }

            void Register() override
            {
                OnObjectAreaTargetSelect.Register(&spell_deathbringer_boiling_blood_SpellScript::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_deathbringer_boiling_blood_SpellScript();
        }
};

class spell_deathbringer_remove_marks : public SpellScriptLoader
{
    public:
        spell_deathbringer_remove_marks() : SpellScriptLoader("spell_deathbringer_remove_marks") { }

        class spell_deathbringer_remove_marks_SpellScript : public SpellScript
        {
            void HandleScript(SpellEffIndex effIndex)
            {
                PreventHitDefaultEffect(effIndex);
                GetHitUnit()->RemoveAurasDueToSpell(uint32(GetEffectValue()));
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_deathbringer_remove_marks_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_deathbringer_remove_marks_SpellScript();
        }
};

class achievement_ive_gone_and_made_a_mess : public AchievementCriteriaScript
{
    public:
        achievement_ive_gone_and_made_a_mess() : AchievementCriteriaScript("achievement_ive_gone_and_made_a_mess") { }

        bool OnCheck(Player* /*source*/, Unit* target) override
        {
            if (target)
                if (Creature* saurfang = target->ToCreature())
                    if (saurfang->AI()->GetData(DATA_MADE_A_MESS))
                        return true;

            return false;
        }
};
}

void AddSC_boss_deathbringer_saurfang()
{
    using namespace IcecrownCitadel;
    using namespace IcecrownCitadel::DeathbringerSaurfang;
    new boss_deathbringer_saurfang();
    new npc_high_overlord_saurfang_icc();
    new npc_muradin_bronzebeard_icc();
    new npc_saurfang_event();
    new spell_deathbringer_blood_link();
    new spell_deathbringer_blood_link_aura();
    new spell_deathbringer_blood_power();
    new spell_deathbringer_rune_of_blood();
    new spell_deathbringer_blood_beast_blood_link();
    new spell_deathbringer_blood_nova();
    new spell_deathbringer_blood_nova_targeting();
    new spell_deathbringer_boiling_blood();
    new spell_deathbringer_remove_marks();
    new achievement_ive_gone_and_made_a_mess();
}
