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
#include "AchievementMgr.h"
#include "CellImpl.h"
#include "CreatureAIImpl.h"
#include "CombatAI.h"
#include "GridNotifiersImpl.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "PhasingHandler.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellMgr.h"
#include "SpellHistory.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace HillsbradFoothills
{
enum PlansVsZombies
{
    // Quest related
    QUEST_BASIC_BOTANY                  = 28733,
    CREDIT_BASIC_BOTANY                 = 49189,

    QUEST_FLOWER_POWER                  = 28617,
    CREDIT_FLOWER_POWER                 = 49542,

    QUEST_GHOULS_HATE_MY_GRAINS         = 28744,
    CREDIT_GHOULS_HATE_MY_GRAINS        = 49553,

    QUEST_SOMEONE_SETUP_THE_PUMPKIN_BOMB = 28747,
    CREDIT_SOMEONE_SETUP_THE_PUMPKIN_BOMB = 49561,

    QUEST_LAWN_OF_THE_DEAD              = 28748,
    CREDIT_LAWN_OF_THE_DEAD             = 49627,

    QUEST_TENDING_THE_GARDEN            = 28751,
    CREDIT_TENDING_THE_GARDEN           = 49626,

    // Brazie Vehicle
    SPELL_PROGRESS_BAR                  = 92259,
    SPELL_50_POWER                      = 91987,
    SPELL_CREATE_LAWMOWER               = 91680,
    SPELL_CREATE_EMPTY_SPOT             = 91676,
    SPELL_CREATE_SPITTER_TARGET         = 91988,
    SPELL_CREATE_GOAL_STALKER           = 91740,
    SPELL_CREATE_BATTERY                = 92816,
    SPELL_CREATE_RANDOM_SUN_POWER       = 91741,
    SPELL_SPITTER_HIGHLIGHT             = 92276,
    SPELL_SUNFLOWER_HIGHLIGHT           = 94032,
    SPELL_EJECT_ALL_PASSENGERS          = 68576,

    SPELL_PLANT_SPITTER                 = 91649,
    SPELL_PLANT_SUNFLOWER               = 91646,
    SPELL_PLANT_FREEZYA                 = 92440,
    SPELL_PLANT_ROCKNUT                 = 91704,
    SPELL_PLANT_STRANGLER_VINE          = 91710,
    SPELL_PLANT_PUMPKIN_BOMB            = 92157,

    // Player Spells
    SPELL_CREATE_BOTANISTS_VEHICLE      = 91683,
    SPELL_CREATE_ZOMBIE                 = 91739,
    SPELL_CREATE_GHOUL                  = 91834,
    SPELL_CREATE_RANDOM_FREEZYA_SACK    = 92435,
    SPELL_GET_FREEZYA_SEEDS             = 92434,
    SPELL_CREATE_ABOMINATION            = 92606,
    SPELL_CREATE_WARDEN_STILLWATER      = 92767,
    SPELL_CREATE_RANDOM_STRANGLER_SEEDS = 92340, // also gives the credit of the first massive wave of "Ghouls Hate My Grains"
    SPELL_GET_STRANGLER_SEEDS           = 92339,

    // Achievements (server side spells)
    SPELL_WAVE_SURVIVED                 = 93700,
    SPELL_ENDLESS_WAVE_SURVIVED         = 93701,
    SPELL_GAME_LOST                     = 91674,

    // Only known from the fail events of the criteria of "Bloom and Doom"
    SPELL_FAIL_NO_ROCKNUTS              = 94518,
    SPELL_FAIL_SUNFLOWERS_ROCKNUTS_PUMPKINS = 94519,
    SPELL_FAIL_SUNFLOWERS_VINES         = 94520,

    NPC_SPITTER_TARGET                  = 49385,
    NPC_EMPTY_SPOT                      = 49190,
    NPC_PLACE_IT_HERE                   = 51098,
    NPC_SOLAR_POWER                     = 49194,
    NPC_SPITTER                         = 49200,
    NPC_SUNFLOWER                       = 49193,
    NPC_ZOMBIE                          = 49209,
    NPC_GHOUL                           = 49232,
    NPC_FREEZYA_SEEDS                   = 49604,
    NPC_FREEZYA                         = 49618,
    NPC_GOAL_STALKER                    = 49210,
    NPC_FERTILITIZE_O_TRON_2000         = 49192,
    NPC_ROCKNUT                         = 49205,
    NPC_STRANGLER_VINE                  = 49207,
    NPC_STRANGLER_VINE_SEEDS            = 49560,
    NPC_PUMPKIN_BOMB                    = 49474,
    NPC_ABOMINATION                     = 49694,
    NPC_WARDEN_STILLWATER               = 49819,

    // Empty Spot
    SPELL_HEALTH_TRIGGER                = 93006,
    SPELL_VENOM_SPIT                    = 91748,
    SPELL_SUNLIGHT                      = 93968,
    SPELL_FREEZYA_BLAST                 = 92441,
    SPELL_PUMPKIN_EXPLOSION             = 92159,

    // Solar Power
    SPELL_GAIN_SOLAR_POWER_SPELLCLICK   = 91687,
    SPELL_GAIN_SOLAR_POWER_ENERGIZE     = 94068,

    // Zombie
    SPELL_ZOMBIE_GROWL                  = 93961,
    // SPELL_HEALTH_TRIGGER                = 93006,
    SPELL_LEAKING_GUTS                  = 93244,
    SPELL_GHOUL_GROWL                   = 93962,
    SPELL_BUCKET_HEAD                   = 93230,
    SPELL_BUCKET                        = 93236,
    SPELL_ABOMINATION_GROWL             = 93963,
    SPELL_BOSS_GROWL                    = 93965,

    // Fertilitize-o-tron 2000
    SPELL_LAWNMOWER_STARTUP_SOUND       = 93969,
    SPELL_DAZED                         = 1604,
    SPELL_PLAGUE_GAS                    = 92084,

    // Texts
    SAY_ANNOUNCE_TUTORIAL_1             = 49559,
    SAY_ANNOUNCE_TUTORIAL_2             = 49553,
    SAY_ANNOUNCE_TUTORIAL_3             = 49558,
    SAY_ANNOUNCE_TUTORIAL_4             = 49552,
    SAY_ANNOUNCE_MASSIVE_WAVE           = 49409,
    SAY_ANNOUNCE_PLANT_SUNFLOWER        = 49566,
    SAY_ANNOUNCE_PLANT_MORE_SUNFLOWERS  = 49567,
    SAY_ANNOUNCE_DROPPED_SEED           = 49685,
    SAY_ANNOUNCE_LEVEL_1_COMPLETE       = 49551,
    SAY_ANNOUNCE_USE_ROCKNUTS           = 49600,
    SAY_ANNOUNCE_LEVEL_2_COMPLETE       = 49678,
    SAY_ANNOUNCE_USE_PUMPKIN_BOMBS      = 49747,
    SAY_ANNOUNCE_BUILD_DEFENSES         = 49984,
    SAY_ANNOUNCE_SLAY_STILLWATER        = 49985,

    SAY_ANNOUNCE_GAINED_FREEZYA_SEEDS   = 0,
    SAY_ANNOUNCE_GAINED_STRANGLER_SEEDS = 1,
    SAY_ANNOUNCE_ZOMBIES_ATE_BRAIN      = 2,

    SAY_STILLWATER_AGGRO                = 0,
    SAY_STILLWATER_DEATH                = 1,

    // Events
    EVENT_SPITTER_HIGHLIGHT             = 1,
    EVENT_SUMMON_SOLAR_POWER            = 2,
    EVENT_CREATE_ZOMBIE                 = 3,
    EVENT_MOVE_TO_GOAL_POSITION         = 4,
    EVENT_CHECK_VICTIM_STATE            = 5,
    EVENT_ANNOUNCE_GOOD_JOB             = 6,
    EVENT_ANNOUNCE_PLACING_SPITTERS     = 7,
    EVENT_ANNOUNCE_MASSIVE_WAVE         = 8,
    EVENT_ANNOUNCE_LEVEL_COMPLETED      = 9,
    EVENT_EJECT_PASSENGER               = 10,
    EVENT_SUNFLOWER_HIGHLIGHT           = 11,
    EVENT_ANNOUNCE_PLANT_MORE_FLOWERS   = 12,
    EVENT_SUNLIGHT                      = 13,
    EVENT_CREATE_GHOUL                  = 14,
    EVENT_KILL_LANE                     = 15,
    EVENT_PLAGUE_GAS                    = 16,
    EVENT_CREATE_ABOMINATION            = 17,
    EVENT_CREATE_STILLWATER             = 18,
    EVENT_STILLWATER_SUPPORT            = 19,
    EVENT_NEXT_WAVE                     = 20,
    EVENT_ANNOUNCE_LEVEL_HINT           = 21,
    EVENT_STRANGLE                      = 22,
    EVENT_PUMPKIN_EXPLODE               = 23,

    // Actions
    ACTION_FIRST_SPITTER_PLANTED        = 1,
    ACTION_FIRST_SUNFLOWER_PLANTED      = 2,
    ACTION_ZOMBIE_DAMAGED               = 3,
    ACTION_ZOMBIE_DIED                  = 4,
    ACTION_GHOUL_DAMAGED                = 5,
    ACTION_QUEST_FAILED                 = 6,
    ACTION_STILLWATER_DIED              = 7,

    // Misc
    SEAT_0                              = 0,

    MAX_TARGET_POSITIONS                = 5,
    MAX_EMPTY_SPOT_POSITIONS            = 40,
    CENTER_ZOMBIE_LANE_INDEX            = 2,

    POINT_GOAL_STALKER                  = 1,
    POINT_SPITTER_TARGET                = 2,

    DATA_CURRENT_ENTRY                  = 1,
    DATA_PLANTED                        = 2, // set with the plant spell, get returns the mask of all plants used so far

    PLANT_MASK_SUNFLOWER                = 0x01,
    PLANT_MASK_SPITTER                  = 0x02,
    PLANT_MASK_FREEZYA                  = 0x04,
    PLANT_MASK_ROCKNUT                  = 0x08,
    PLANT_MASK_STRANGLER_VINE           = 0x10,
    PLANT_MASK_PUMPKIN_BOMB             = 0x20,

    ENDLESS_WAVES_FOR_ACHIEVEMENT       = 15,
    STRANGLER_VINE_DAMAGE               = 100,

    PHASE_ID_QUEST                      = 365,

    // Levels
    LEVEL_TUTORIAL                      = 0,
    LEVEL_1                             = 1,
    LEVEL_2                             = 2,
    LEVEL_3                             = 3,
    LEVEL_BOSS                          = 4,
    LEVEL_REPEATABLE                    = 5,
    LEVEL_ENDLESS                       = 6
};

struct BrazieLevel
{
    uint8 Level;
    uint32 QuestId;
    uint32 CreditEntry;
};

BrazieLevel const BrazieLevels[]
{
    { LEVEL_TUTORIAL,   QUEST_BASIC_BOTANY,                     CREDIT_BASIC_BOTANY                     },
    { LEVEL_1,          QUEST_FLOWER_POWER,                     CREDIT_FLOWER_POWER                     },
    { LEVEL_2,          QUEST_GHOULS_HATE_MY_GRAINS,            CREDIT_GHOULS_HATE_MY_GRAINS            },
    { LEVEL_3,          QUEST_SOMEONE_SETUP_THE_PUMPKIN_BOMB,   CREDIT_SOMEONE_SETUP_THE_PUMPKIN_BOMB   },
    { LEVEL_BOSS,       QUEST_LAWN_OF_THE_DEAD,                 CREDIT_LAWN_OF_THE_DEAD                 },
    { LEVEL_REPEATABLE, QUEST_TENDING_THE_GARDEN,               CREDIT_TENDING_THE_GARDEN               }
};

struct BrazieWave
{
    uint8 Zombies;
    uint8 Ghouls;
    uint8 Abominations;
    bool Massive;
};

// The composition of the waves is an estimate
std::vector<BrazieWave> const BrazieLevel2Waves
{
    { 3, 0, 0, false }, { 4, 1, 0, false }, { 8, 3, 0, true }, { 4, 2, 0, false }, { 8, 5, 0, true }
};

std::vector<BrazieWave> const BrazieLevel3Waves
{
    { 3, 1, 0, false }, { 4, 2, 0, false }, { 8, 4, 1, true }, { 4, 2, 1, false }, { 8, 5, 2, true }
};

std::vector<BrazieWave> const BrazieLevelBossWaves
{
    { 3, 1, 0, false }, { 5, 2, 0, false }
};

std::vector<BrazieWave> const BrazieLevelRepeatableWaves
{
    { 3, 1, 0, false }, { 4, 2, 1, false }, { 9, 4, 1, true }, { 5, 3, 1, false }, { 9, 6, 2, true }
};

inline bool IsBrazieEnemy(uint32 entry)
{
    return entry == NPC_ZOMBIE || entry == NPC_GHOUL || entry == NPC_ABOMINATION || entry == NPC_WARDEN_STILLWATER;
}

Position const LawnMowerPositions[MAX_TARGET_POSITIONS]
{
    { -116.5816f, 237.6823f, 53.2755f },
    { -116.2934f, 228.9896f, 53.2755f },
    { -116.0833f, 220.7691f, 53.2755f },
    { -116.2674f, 213.0243f, 53.2755f },
    { -115.9132f, 204.6198f, 53.2755f }
};

Position const GoalStalkerPositions[MAX_TARGET_POSITIONS]
{
    { -116.5816f, 237.6823f, 53.2755f },
    { -116.2934f, 228.9896f, 53.2755f },
    { -116.0833f, 220.7691f, 53.2755f },
    { -116.2674f, 213.0243f, 53.2755f },
    { -115.9132f, 204.6198f, 53.2755f }
};

Position const SpitterTargetPositions[MAX_TARGET_POSITIONS]
{
    { -39.83333f, 237.441f,  53.27685f },
    { -40.13715f, 229.6163f, 53.33047f },
    { -40.10764f, 221.4618f, 53.27604f },
    { -40.06424f, 212.9444f, 53.3602f  },
    { -40.14236f, 205.0538f, 53.27604f }
};

Position const EmptySpotPositions[MAX_EMPTY_SPOT_POSITIONS]
{
    { -108.7604f, 221.0226f, 53.35883f },
    { -108.3733f, 212.9219f, 53.35883f },
    { -108.3108f, 229.2309f, 53.35883f },
    { -107.9792f, 203.8629f, 53.35883f },
    { -100.1684f, 220.6615f, 53.35883f },
    { -99.92188f, 212.1406f, 53.35883f },
    { -99.9375f,  204.8385f, 53.35883f },
    { -100.0399f, 229.7882f, 53.35883f },
    { -108.5486f, 237.4844f, 53.35883f },
    { -91.59549f, 220.8715f, 53.35883f },
    { -91.51563f, 212.7379f, 53.35883f },
    { -100.3385f, 237.2656f, 53.35883f },
    { -91.68056f, 229.1997f, 53.35883f },
    { -91.32291f, 204.5434f, 53.35883f },
    { -91.77604f, 237.5816f, 53.35883f },
    { -83.93403f, 213.066f,  53.35883f },
    { -83.21354f, 220.8542f, 53.35883f },
    { -83.61459f, 204.592f,  53.35883f },
    { -83.80903f, 229.6788f, 53.35883f },
    { -83.52257f, 237.217f,  53.35883f },
    { -75.24827f, 213.3108f, 53.35883f },
    { -75.00174f, 220.9861f, 53.35883f },
    { -75.34375f, 204.5382f, 53.35883f },
    { -75.25521f, 229.5278f, 53.35883f },
    { -75.10416f, 238.0816f, 53.35883f },
    { -66.7934f,  213.071f,  53.35883f },
    { -66.5469f,  220.747f,  53.35883f },
    { -66.8889f,  204.299f,  53.35883f },
    { -66.8003f,  229.288f,  53.35883f },
    { -66.6493f,  237.842f,  53.35883f },
    { -58.4965f,  212.372f,  53.35883f },
    { -58.25f,    220.047f,  53.35883f },
    { -58.5035f,  228.589f,  53.35883f },
    { -58.592f,   203.599f,  53.35883f },
    { -58.3524f,  237.142f,  53.35883f },
    { -49.6059f,  212.569f,  53.35883f },
    { -49.3594f,  220.245f,  53.35883f },
    { -49.6128f,  228.786f,  53.35883f },
    { -49.7014f,  203.797f,  53.35883f },
    { -49.4618f,  237.34f,   53.35883f }
};

float const EmptySpotOrientation = 6.143559f;
float const LawnmowerOrientation = 6.178465f;
float const SpitterTargetOrientation = 6.232892f;
float const GoalStalkerOrientation = 6.178465f;

Position const SolarPowerJumpPos    = { -64.24827f, 181.3004f, 53.97961f };
Position const FreezyaSeedSummonPos = { -49.3594f,  220.245f,  56.35883f, 0.01745329f };
Position const FreezyaSeedJumpPos   = { -116.2847f, 216.7865f, 53.2755f };

struct npc_brazie_the_bonatist_vehicle : public VehicleAI
{
    npc_brazie_the_bonatist_vehicle(Creature* creature) : VehicleAI(creature), _summons(me), _currentLevel(LEVEL_TUTORIAL),
        _deadZombieCount(0), _damagedZombieCount(0), _damagedGhoulCount(0), _currentStage(0), _currentWave(0), _waveEnemyCount(0), _usedPlantMask(0),
        _timeUntilNextSolarPower(0s) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();

        // Figure out at what level we currently are
        InitializeLevel();

        // Add available plants to vehicle action bar depending on level progress
        SetupActionBar();

        // Start events for each corresponding level
        switch (_currentLevel)
        {
            case LEVEL_TUTORIAL:
                _timeUntilNextSolarPower = 4s;
                _events.ScheduleEvent(EVENT_SPITTER_HIGHLIGHT, 1s);
                _events.ScheduleEvent(EVENT_SUMMON_SOLAR_POWER, 1s);
                break;
            case LEVEL_1:
                _timeUntilNextSolarPower = 5s;
                _events.ScheduleEvent(EVENT_SUNFLOWER_HIGHLIGHT, 1s);
                _events.ScheduleEvent(EVENT_SUMMON_SOLAR_POWER, _timeUntilNextSolarPower + 500ms);
                _events.ScheduleEvent(EVENT_CREATE_ZOMBIE, 41s);
                break;
            default:
                _timeUntilNextSolarPower = 5s;
                _events.ScheduleEvent(EVENT_ANNOUNCE_LEVEL_HINT, 1s);
                _events.ScheduleEvent(EVENT_SUMMON_SOLAR_POWER, _timeUntilNextSolarPower + 500ms);
                _events.ScheduleEvent(EVENT_NEXT_WAVE, 41s);
                break;
        }
    }

    uint32 GetData(uint32 type) const override
    {
        if (type == DATA_PLANTED)
            return _usedPlantMask;

        return 0;
    }

    void SetData(uint32 type, uint32 data) override
    {
        if (type != DATA_PLANTED)
            return;

        uint32 plant = 0;
        switch (data)
        {
            case SPELL_PLANT_SUNFLOWER:
                plant = PLANT_MASK_SUNFLOWER;
                break;
            case SPELL_PLANT_SPITTER:
                plant = PLANT_MASK_SPITTER;
                break;
            case SPELL_PLANT_FREEZYA:
                plant = PLANT_MASK_FREEZYA;
                break;
            case SPELL_PLANT_ROCKNUT:
                plant = PLANT_MASK_ROCKNUT;
                break;
            case SPELL_PLANT_STRANGLER_VINE:
                plant = PLANT_MASK_STRANGLER_VINE;
                break;
            case SPELL_PLANT_PUMPKIN_BOMB:
                plant = PLANT_MASK_PUMPKIN_BOMB;
                break;
            default:
                return;
        }

        _usedPlantMask |= plant;

        // Bloom and Doom: a forbidden plant takes away the waves that have been survived so far
        if (_currentLevel != LEVEL_ENDLESS)
            return;

        if (Player* player = GetPlayer())
        {
            if (!(plant & (PLANT_MASK_SUNFLOWER | PLANT_MASK_STRANGLER_VINE)))
                player->FailAchievementCriteria(AchievementCriteriaFailEvent::BeSpellTarget, SPELL_FAIL_SUNFLOWERS_VINES);
            if (plant & PLANT_MASK_ROCKNUT)
                player->FailAchievementCriteria(AchievementCriteriaFailEvent::BeSpellTarget, SPELL_FAIL_NO_ROCKNUTS);
            if (!(plant & (PLANT_MASK_SUNFLOWER | PLANT_MASK_ROCKNUT | PLANT_MASK_PUMPKIN_BOMB)))
                player->FailAchievementCriteria(AchievementCriteriaFailEvent::BeSpellTarget, SPELL_FAIL_SUNFLOWERS_ROCKNUTS_PUMPKINS);
        }
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);

        switch (summon->GetEntry())
        {
            case NPC_EMPTY_SPOT:
                _spotGUIDs.push_back(summon->GetGUID());
                [[fallthrough]];
            case NPC_GOAL_STALKER:
            case NPC_SPITTER_TARGET:
            case NPC_FERTILITIZE_O_TRON_2000:
                // The board is summoned for 30 minutes only. A long endless game would go on without it and never end
                if (TempSummon* tempSummon = summon->ToTempSummon())
                    tempSummon->SetTempSummonType(TEMPSUMMON_MANUAL_DESPAWN);
                break;
            default:
                break;
        }
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (!passenger || passenger->GetTypeId() != TYPEID_PLAYER)
            return;

        if (apply)
        {
            if (!me->GetCharmerOrOwner())
                return;

            PhasingHandler::AddPhase(passenger, PHASE_ID_QUEST, true);
            passenger->CastSpell(passenger, SPELL_PROGRESS_BAR, true);
            SetupSpawns();
        }
        else // The player does not control the vehicle any longer at this point
        {
            _events.Reset();
            passenger->RemoveAurasDueToSpell(SPELL_PROGRESS_BAR);
            passenger->RemoveAurasDueToSpell(SPELL_CREATE_BOTANISTS_VEHICLE);
            PhasingHandler::RemovePhase(passenger, PHASE_ID_QUEST, true);
            _summons.DespawnAll();
            me->DespawnOrUnsummon(100ms);
        }
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spell) override
    {
        switch (spell->Id)
        {
            case SPELL_GET_FREEZYA_SEEDS:
                me->m_spells[2] = SPELL_PLANT_FREEZYA;
                if (Player* player = caster->ToPlayer())
                {
                    Talk(SAY_ANNOUNCE_GAINED_FREEZYA_SEEDS, player);
                    player->VehicleSpellInitialize();
                }
                break;
            case SPELL_GET_STRANGLER_SEEDS:
                me->m_spells[4] = SPELL_PLANT_STRANGLER_VINE;
                if (Player* player = caster->ToPlayer())
                {
                    Talk(SAY_ANNOUNCE_GAINED_STRANGLER_SEEDS, player);
                    player->VehicleSpellInitialize();
                }
                break;
            default:
                break;
        }
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_FIRST_SPITTER_PLANTED:
                me->RemoveAurasDueToSpell(SPELL_SPITTER_HIGHLIGHT);
                _events.ScheduleEvent(EVENT_CREATE_ZOMBIE, 500ms);
                if (Creature* highlight = me->FindNearestCreature(NPC_PLACE_IT_HERE, 100.0f, true))
                    highlight->DespawnOrUnsummon();
                break;
            case ACTION_FIRST_SUNFLOWER_PLANTED:
                me->RemoveAurasDueToSpell(SPELL_SUNFLOWER_HIGHLIGHT);
                if (Creature* highlight = me->FindNearestCreature(NPC_PLACE_IT_HERE, 100.0f, true))
                    highlight->DespawnOrUnsummon();
                break;
            case ACTION_ZOMBIE_DAMAGED:
                _damagedZombieCount++;
                switch (_currentLevel)
                {
                    case LEVEL_TUTORIAL:
                        if (_currentStage < 2)
                            EnterNextStage();
                        break;
                    case LEVEL_1:
                        if (_currentStage == 0 && _damagedZombieCount == 1)
                            EnterNextStage();
                        if (_currentStage == 1 && _damagedZombieCount == 2)
                            EnterNextStage();
                        break;
                    default:
                        break;
                }
                break;
            case ACTION_ZOMBIE_DIED:
                _deadZombieCount++;
                switch (_currentLevel)
                {
                    case LEVEL_TUTORIAL:
                        if (_deadZombieCount == 3)
                            EnterNextStage();
                        if (_deadZombieCount == 8)
                            EnterNextStage();
                        break;
                    case LEVEL_1:
                        if (_deadZombieCount == 4 && _currentStage == 2)
                            EnterNextStage();
                        if (_deadZombieCount == 11 && _currentStage == 3)
                            EnterNextStage();
                        if (_deadZombieCount == 27 && _currentStage == 4)
                            EnterNextStage();
                        break;
                    default:
                        if (_waveEnemyCount && !--_waveEnemyCount)
                            HandleWaveSurvived();
                        break;
                }
                break;
            case ACTION_STILLWATER_DIED:
                DespawnEnemies();
                FinishLevel();
                break;
            case ACTION_GHOUL_DAMAGED:
                _damagedGhoulCount++;
                switch (_currentLevel)
                {
                    case LEVEL_1:
                        if (_damagedGhoulCount == 1)
                        {
                            if (Player* player = GetPlayer())
                            {
                                player->Whisper(SAY_ANNOUNCE_DROPPED_SEED, player, true);
                                player->CastSpell(player, SPELL_CREATE_RANDOM_FREEZYA_SACK, true);
                            }
                        }
                        break;
                    default:
                        break;
                }
                break;
            case ACTION_QUEST_FAILED:
                if (Player* player = GetPlayer())
                {
                    if (BrazieLevel const* level = GetLevelInfo())
                        player->FailQuest(level->QuestId);
                    player->FailAchievementCriteria(AchievementCriteriaFailEvent::BeSpellTarget, SPELL_GAME_LOST);
                }
                Talk(SAY_ANNOUNCE_ZOMBIES_ATE_BRAIN);
                DespawnEnemies();
                _events.Reset();
                _events.ScheduleEvent(EVENT_EJECT_PASSENGER, 2s + 300ms);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        // The endless mode has no quest of its own. It starts when the daily quest is abandoned while playing
        if (_currentLevel == LEVEL_REPEATABLE)
            if (Player* player = GetPlayer())
                if (player->GetQuestStatus(QUEST_TENDING_THE_GARDEN) == QUEST_STATUS_NONE)
                    EnterEndlessMode();

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SPITTER_HIGHLIGHT:
                case EVENT_SUNFLOWER_HIGHLIGHT:
                {
                    uint32 textId = 0;
                    uint32 spellId = 0;

                    switch (eventId)
                    {
                        case EVENT_SPITTER_HIGHLIGHT:
                            textId = SAY_ANNOUNCE_TUTORIAL_1;
                            spellId = SPELL_SPITTER_HIGHLIGHT;
                            break;
                        case EVENT_SUNFLOWER_HIGHLIGHT:
                            textId = SAY_ANNOUNCE_PLANT_SUNFLOWER;
                            spellId = SPELL_SUNFLOWER_HIGHLIGHT;
                            break;
                        default:
                            break;
                    }

                    if (Player* player = GetPlayer())
                    {
                        player->Whisper(textId, player, true);
                        player->CastSpell(player, spellId, true);
                    }
                    if (eventId == EVENT_SUNFLOWER_HIGHLIGHT)
                        _events.ScheduleEvent(EVENT_ANNOUNCE_PLANT_MORE_FLOWERS, 1s);
                    break;
                }
                case EVENT_SUMMON_SOLAR_POWER:
                {
                    uint8 randomPositionIndex = urand(0, MAX_EMPTY_SPOT_POSITIONS - 1);
                    Position pos = EmptySpotPositions[randomPositionIndex];
                    float angle = frand(0, float(M_PI * 2));
                    float x = pos.GetPositionX() + cos(angle) * 3;
                    float y = pos.GetPositionY() + sin(angle) * 3;

                    if (Player* player = GetPlayer())
                        player->CastSpell(Position{ x, y, pos.GetPositionZ() + 50.0f }, SPELL_CREATE_RANDOM_SUN_POWER, true);

                    switch (_currentLevel)
                    {
                        case LEVEL_TUTORIAL:
                            _events.Repeat(_timeUntilNextSolarPower);
                            break;
                        default:
                            if (_timeUntilNextSolarPower == 5s)
                                _timeUntilNextSolarPower = 10s;
                            else
                                _timeUntilNextSolarPower = 5s;
                            _events.Repeat(_timeUntilNextSolarPower);
                            break;
                    }
                    break;
                }
                case EVENT_CREATE_ZOMBIE:
                case EVENT_CREATE_GHOUL:
                case EVENT_CREATE_ABOMINATION:
                {
                    // The tutorial quest only spawns zombies in the center lane
                    uint8 index = _currentLevel == LEVEL_TUTORIAL ? static_cast<uint8>(CENTER_ZOMBIE_LANE_INDEX) : static_cast<uint8>(urand(0, MAX_TARGET_POSITIONS - 1));
                    Position const& pos = SpitterTargetPositions[index];
                    float angle = pos.GetAngle(GoalStalkerPositions[index]);

                    uint32 spellId = 0;
                    switch (eventId)
                    {
                        case EVENT_CREATE_ZOMBIE:
                            spellId = SPELL_CREATE_ZOMBIE;
                            break;
                        case EVENT_CREATE_GHOUL:
                            spellId = SPELL_CREATE_GHOUL;
                            break;
                        case EVENT_CREATE_ABOMINATION:
                            spellId = SPELL_CREATE_ABOMINATION;
                            break;
                        default:
                            break;
                    }

                    if (Player* player = GetPlayer())
                        player->CastSpell(Position{ pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), angle }, spellId, true);
                    break;
                }
                case EVENT_ANNOUNCE_GOOD_JOB:
                    if (Player* player = GetPlayer())
                        player->Whisper(SAY_ANNOUNCE_TUTORIAL_2, player, true);
                    _events.ScheduleEvent(EVENT_CREATE_ZOMBIE, 1ms);
                    break;
                case EVENT_ANNOUNCE_PLACING_SPITTERS:
                    if (Player* player = GetPlayer())
                        player->Whisper(SAY_ANNOUNCE_TUTORIAL_3, player, true);
                    _events.ScheduleEvent(EVENT_CREATE_ZOMBIE, 1ms);
                    break;
                case EVENT_ANNOUNCE_MASSIVE_WAVE:
                    if (Player* player = GetPlayer())
                        player->Whisper(SAY_ANNOUNCE_MASSIVE_WAVE, player, true);
                    break;
                case EVENT_ANNOUNCE_LEVEL_COMPLETED:
                {
                    if (Player* player = GetPlayer())
                    {
                        uint32 textId = 0;
                        switch (_currentLevel)
                        {
                            case LEVEL_TUTORIAL:
                                textId = SAY_ANNOUNCE_TUTORIAL_4;
                                break;
                            case LEVEL_1:
                                textId = SAY_ANNOUNCE_LEVEL_1_COMPLETE;
                                break;
                            case LEVEL_2:
                                textId = SAY_ANNOUNCE_LEVEL_2_COMPLETE;
                                break;
                            default:
                                break;
                        }

                        if (textId)
                            player->Whisper(textId, player, true);
                        player->RemoveAurasDueToSpell(SPELL_PROGRESS_BAR);
                        if (BrazieLevel const* level = GetLevelInfo())
                            player->KilledMonsterCredit(level->CreditEntry);
                    }
                    break;
                }
                case EVENT_ANNOUNCE_LEVEL_HINT:
                    if (Player* player = GetPlayer())
                    {
                        if (_currentLevel == LEVEL_2)
                            player->Whisper(SAY_ANNOUNCE_USE_ROCKNUTS, player, true);
                        else if (_currentLevel == LEVEL_3)
                            player->Whisper(SAY_ANNOUNCE_USE_PUMPKIN_BOMBS, player, true);
                        else if (_currentLevel == LEVEL_BOSS)
                            player->Whisper(SAY_ANNOUNCE_BUILD_DEFENSES, player, true);
                    }
                    break;
                case EVENT_NEXT_WAVE:
                    StartWave();
                    break;
                case EVENT_CREATE_STILLWATER:
                    if (Player* player = GetPlayer())
                    {
                        player->Whisper(SAY_ANNOUNCE_SLAY_STILLWATER, player, true);
                        player->CastSpell(player, SPELL_CREATE_WARDEN_STILLWATER, true);
                    }
                    _events.ScheduleEvent(EVENT_STILLWATER_SUPPORT, 10s);
                    break;
                case EVENT_STILLWATER_SUPPORT:
                    CreateZombies(2, 1ms, 4s);
                    CreateGhouls(1, 8s, 0s);
                    _events.Repeat(20s);
                    break;
                case EVENT_EJECT_PASSENGER:
                    DoCastSelf(SPELL_EJECT_ALL_PASSENGERS, true);
                    break;
                case EVENT_ANNOUNCE_PLANT_MORE_FLOWERS:
                    if (Player* player = GetPlayer())
                        player->Whisper(SAY_ANNOUNCE_PLANT_MORE_SUNFLOWERS, player, true);
                    break;
                default:
                    break;
            }
        }

    }

public:
    bool IsSpotFree(Position const pos)
    {
        for (ObjectGuid guid : _spotGUIDs)
        {
            if (Creature* spot = ObjectAccessor::GetCreature(*me, guid))
                if (spot->GetDistance(pos) <= 5.0f)
                    if (spot->IsAIEnabled())
                        if (spot->AI()->GetData(DATA_CURRENT_ENTRY) == NPC_EMPTY_SPOT)
                            return true;
        }

        return false;
    }

private:
    Player* GetPlayer()
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    BrazieLevel const* GetLevelInfo() const
    {
        for (BrazieLevel const& level : BrazieLevels)
            if (level.Level == _currentLevel)
                return &level;

        return nullptr;
    }

    void DespawnEnemies()
    {
        _waveEnemyCount = 0;
        _summons.DespawnEntry(NPC_ZOMBIE);
        _summons.DespawnEntry(NPC_GHOUL);
        _summons.DespawnEntry(NPC_ABOMINATION);
        _summons.DespawnEntry(NPC_WARDEN_STILLWATER);
    }

    void SetupSpawns()
    {
        Unit* charmer = me->GetCharmerOrOwner();
        if (!charmer)
            return;

        for (uint8 i = 0; i < MAX_TARGET_POSITIONS; i++)
        {
            Position pos = LawnMowerPositions[i];
            charmer->CastSpell(Position{ pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), LawnmowerOrientation }, SPELL_CREATE_LAWMOWER, true);

            pos = GoalStalkerPositions[i];
            charmer->CastSpell(Position{ pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), GoalStalkerOrientation }, SPELL_CREATE_GOAL_STALKER, true);

            pos = SpitterTargetPositions[i];
            charmer->CastSpell(Position{ pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), SpitterTargetOrientation }, SPELL_CREATE_SPITTER_TARGET, true);
        }

        for (uint8 i = 0; i < MAX_EMPTY_SPOT_POSITIONS; i++)
        {
            Position pos = EmptySpotPositions[i];
            charmer->CastSpell(Position{ pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), EmptySpotOrientation }, SPELL_CREATE_EMPTY_SPOT, true);
        }
    }

    void InitializeLevel()
    {
        if (Player* player = GetPlayer())
        {
            for (BrazieLevel const& level : BrazieLevels)
            {
                if (player->GetQuestStatus(level.QuestId) == QUEST_STATUS_INCOMPLETE)
                {
                    _currentLevel = level.Level;
                    return;
                }
            }

            if (player->GetQuestStatus(QUEST_LAWN_OF_THE_DEAD) == QUEST_STATUS_REWARDED)
                _currentLevel = LEVEL_ENDLESS;
        }
    }

    void SetupActionBar()
    {
        if (_currentLevel == LEVEL_TUTORIAL)
            me->m_spells[0] = SPELL_PLANT_SPITTER;
        else if (_currentLevel == LEVEL_1)
        {
            me->m_spells[0] = SPELL_PLANT_SUNFLOWER;
            me->m_spells[1] = SPELL_PLANT_SPITTER;
        }
        else
        {
            me->m_spells[0] = SPELL_PLANT_SUNFLOWER;
            me->m_spells[1] = SPELL_PLANT_SPITTER;
            me->m_spells[2] = SPELL_PLANT_FREEZYA;
            me->m_spells[3] = SPELL_PLANT_ROCKNUT;

            // The seeds of the Strangler Vine are dropped after the first massive wave of the second level
            if (_currentLevel != LEVEL_2)
            {
                me->m_spells[4] = SPELL_PLANT_STRANGLER_VINE;
                me->m_spells[5] = SPELL_PLANT_PUMPKIN_BOMB;
            }
        }
    }

    std::vector<BrazieWave> const* GetLevelWaves() const
    {
        switch (_currentLevel)
        {
            case LEVEL_2:
                return &BrazieLevel2Waves;
            case LEVEL_3:
                return &BrazieLevel3Waves;
            case LEVEL_BOSS:
                return &BrazieLevelBossWaves;
            case LEVEL_REPEATABLE:
                return &BrazieLevelRepeatableWaves;
            default:
                return nullptr;
        }
    }

    BrazieWave GetCurrentWave() const
    {
        if (std::vector<BrazieWave> const* waves = GetLevelWaves())
            if (_currentWave < waves->size())
                return (*waves)[_currentWave];

        // Endless mode. Abominations only appear after 15 waves because they cannot be stopped with Sunflowers and Strangler Vines
        uint32 wave = _currentWave + 1;
        return { uint8(std::min<uint32>(3 + wave, 18)), uint8(std::min<uint32>(wave / 2, 12)),
            uint8(wave > ENDLESS_WAVES_FOR_ACHIEVEMENT ? std::min<uint32>(wave - ENDLESS_WAVES_FOR_ACHIEVEMENT, 6) : 0), wave % 5 == 0 };
    }

    void EnterEndlessMode()
    {
        _currentLevel = LEVEL_ENDLESS;
        _currentWave = 0;
        DespawnEnemies();
        _events.CancelEvent(EVENT_CREATE_ZOMBIE);
        _events.CancelEvent(EVENT_CREATE_GHOUL);
        _events.CancelEvent(EVENT_CREATE_ABOMINATION);
        _events.RescheduleEvent(EVENT_NEXT_WAVE, 20s);
    }

    void StartWave()
    {
        BrazieWave const wave = GetCurrentWave();
        Milliseconds const interval = wave.Massive ? 2500ms : 4s;
        uint8 const total = wave.Zombies + wave.Ghouls + wave.Abominations;

        _waveEnemyCount = total;
        if (wave.Massive)
            _events.ScheduleEvent(EVENT_ANNOUNCE_MASSIVE_WAVE, 1ms);

        // Zombies come first, the faster ghouls and the abominations are spread over the rest of the wave
        uint8 position = 0;
        uint8 ghouls = wave.Ghouls;
        uint8 abominations = wave.Abominations;
        for (uint8 zombies = wave.Zombies; zombies || ghouls || abominations; ++position)
        {
            uint32 eventId = EVENT_CREATE_ZOMBIE;
            if (!zombies || (position % 3 == 2 && (ghouls || abominations)))
            {
                if (ghouls >= abominations)
                {
                    eventId = EVENT_CREATE_GHOUL;
                    --ghouls;
                }
                else
                {
                    eventId = EVENT_CREATE_ABOMINATION;
                    --abominations;
                }
            }
            else
                --zombies;

            _events.ScheduleEvent(eventId, 1s + interval * position);
        }
    }

    void HandleWaveSurvived()
    {
        Player* player = GetPlayer();
        if (!player)
            return;

        BrazieWave const wave = GetCurrentWave();
        ++_currentWave;

        if (_currentLevel == LEVEL_ENDLESS)
        {
            player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_ENDLESS_WAVE_SURVIVED);

            // Other than the criteria above these ones have a progress bar and do not fail with a lost game, the waves of several games add up.
            // A wave does not count once a forbidden plant has been used in the game (see achievement_brazie_allowed_plants)
            player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_WAVE_SURVIVED);

            _events.ScheduleEvent(EVENT_NEXT_WAVE, 8s);
            return;
        }

        player->ModifyPower(POWER_ALTERNATE_POWER, 1);

        std::vector<BrazieWave> const* waves = GetLevelWaves();
        if (!waves || _currentWave >= waves->size())
        {
            if (_currentLevel == LEVEL_BOSS)
                _events.ScheduleEvent(EVENT_CREATE_STILLWATER, 5s);
            else
                FinishLevel();
            return;
        }

        if (wave.Massive)
        {
            if (_currentLevel == LEVEL_2)
            {
                player->Whisper(SAY_ANNOUNCE_DROPPED_SEED, player, true);
                player->CastSpell(player, SPELL_CREATE_RANDOM_STRANGLER_SEEDS, true);
            }
            else if (BrazieLevel const* level = GetLevelInfo())
                player->KilledMonsterCredit(level->CreditEntry);
        }

        _events.ScheduleEvent(EVENT_NEXT_WAVE, 8s);
    }

    void EnterNextStage()
    {
        _currentStage++;

        switch (_currentLevel)
        {
            case LEVEL_TUTORIAL:
                if (_currentStage == 1)
                    _events.ScheduleEvent(EVENT_ANNOUNCE_GOOD_JOB, 1ms);
                else if (_currentStage == 2)
                    _events.ScheduleEvent(EVENT_ANNOUNCE_PLACING_SPITTERS, 1ms);
                else if (_currentStage == 3)
                    StartMassiveWave();
                else if (_currentStage == 4)
                {
                    FinishLevel();
                    return;
                }
                break;
            case LEVEL_1:
                if (_currentStage == 1)
                    CreateZombies(2, 5s, 7s);
                else if (_currentStage == 2)
                    CreateZombies(3, 8s, 7s);
                else if (_currentStage == 3)
                {
                    CreateZombies(3, 35s, 5s);
                    CreateGhouls(2, 6s, 39s);
                }
                else if (_currentStage == 4)
                    StartMassiveWave();
                else if (_currentStage == 5)
                {
                    FinishLevel();
                    return;
                }
                break;
            default:
                break;
        }

        if (Player* player = GetPlayer())
            player->ModifyPower(POWER_ALTERNATE_POWER, 1);
    }

    void StartMassiveWave()
    {
        switch (_currentLevel)
        {
            case LEVEL_TUTORIAL:
                _events.ScheduleEvent(EVENT_ANNOUNCE_MASSIVE_WAVE, 1ms);
                CreateZombies(5, 1s + 800ms, 3s);
                break;
            case LEVEL_1:
                _events.ScheduleEvent(EVENT_ANNOUNCE_MASSIVE_WAVE, 500ms);
                CreateZombies(2, 2s, 3s);
                CreateZombies(5, 2s, 3s);
                CreateZombies(1, 20s, 0s);
                CreateZombies(2, 20s, 2s);
                CreateZombies(1, 29s, 0s);
                CreateZombies(1, 29s, 0s);

                CreateGhouls(2, 8s, 3s);
                CreateGhouls(1, 26s, 0s);
                CreateGhouls(1, 26s, 0s);
                break;
            default:
                break;
        }
    }

    void FinishLevel()
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_ANNOUNCE_LEVEL_COMPLETED, 1ms);
        _events.ScheduleEvent(EVENT_EJECT_PASSENGER, 1s + 600ms);
    }

    void CreateZombies(uint8 amount, Milliseconds const& delay, Milliseconds const& repeatTimer)
    {
        for (uint8 i = 0; i < amount; i++)
            _events.ScheduleEvent(EVENT_CREATE_ZOMBIE, delay + (repeatTimer * i));
    }

    void CreateGhouls(uint8 amount, Milliseconds const& delay, Milliseconds const& repeatTimer)
    {
        for (uint8 i = 0; i < amount; i++)
            _events.ScheduleEvent(EVENT_CREATE_GHOUL, delay + (repeatTimer * i));
    }

    EventMap _events;
    SummonList _summons;
    GuidVector _spotGUIDs;
    uint8 _currentLevel;
    uint8 _deadZombieCount;
    uint8 _damagedZombieCount;
    uint8 _damagedGhoulCount;
    uint8 _currentStage;
    uint32 _currentWave;
    uint8 _waveEnemyCount;
    uint8 _usedPlantMask;
    ObjectGuid _playerGUID;
    Seconds _timeUntilNextSolarPower;
};

struct npc_brazie_fertilitize_o_tron_2000 : public ScriptedAI
{
    npc_brazie_fertilitize_o_tron_2000(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetDisplayFromModel(1);

        if (Creature* vehicle = summoner->GetVehicleCreatureBase())
            if (vehicle->IsAIEnabled())
                vehicle->AI()->JustSummoned(me);
    }

    // Engaging starts the lawnmower, so only ghouls that pass the check of AttackStart may do that
    void MoveInLineOfSight(Unit* who) override
    {
        if (!me->IsEngaged() && me->HasReactState(REACT_AGGRESSIVE) && me->CanStartAttack(who, false))
            AttackStart(who);
    }

    void AttackStart(Unit* who) override
    {
        if (me->GetPosition().GetExactDist(who->GetPosition()) > 3.0f)
            return;

        if (Creature* spitterTarget = me->FindNearestCreature(NPC_SPITTER_TARGET, 150.0f, true))
        {
            Position pos = me->GetPosition();
            pos.SetOrientation(pos.GetAngle(spitterTarget));

            if (pos.HasInLine(who, 5.0f, 0.f))
                CreatureAI::AttackStart(who);
        }
    }

    void JustEngagedWith(Unit* who) override
    {
        DoCast(who, SPELL_DAZED, true);
        DoCastSelf(SPELL_LAWNMOWER_STARTUP_SOUND, true);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        _events.ScheduleEvent(EVENT_KILL_LANE, Milliseconds(300));
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        if (id == POINT_SPITTER_TARGET)
            me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
            case EVENT_KILL_LANE:
                if (Creature* spitterTarget = me->FindNearestCreature(NPC_SPITTER_TARGET, 150.0f, true))
                    me->GetMotionMaster()->MovePoint(POINT_SPITTER_TARGET, spitterTarget->GetPosition(), false);
                _events.ScheduleEvent(EVENT_PLAGUE_GAS, Milliseconds(200));
                break;
            case EVENT_PLAGUE_GAS:
                DoCastAOE(SPELL_PLAGUE_GAS, true);
                _events.Repeat(Milliseconds(500));
                break;
            default:
                break;
            }
        }

    }
private:
    EventMap _events;
};

struct npc_brazie_spot : public ScriptedAI
{
    npc_brazie_spot(Creature* creature) : ScriptedAI(creature)
    {
        Initialize();
    }

    void Initialize()
    {
        _currentEntry = me->GetEntry();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (damage >= me->GetHealth())
        {
            damage = 0;
            ClearSpot();
        }
    }

    void ClearSpot()
    {
        ReleaseHeldEnemy();
        me->SetFullHealth();
        me->UpdateEntry(NPC_EMPTY_SPOT);
        _currentEntry = NPC_EMPTY_SPOT;
        me->SetDisplayFromModel(0);
        me->AttackStop();
        me->SetFacingTo(me->GetHomePosition().GetOrientation());
        _events.Reset();
    }

    void ReleaseHeldEnemy()
    {
        if (Creature* enemy = ObjectAccessor::GetCreature(*me, _heldEnemyGUID))
            if (enemy->IsAlive())
                enemy->SetControlled(false, UNIT_STATE_ROOT);
        _heldEnemyGUID.Clear();
    }

    // Closest enemy in the lane of the plant that has not passed it yet
    Creature* FindEnemyInLane(std::initializer_list<uint32> entries, float range) const
    {
        Creature* closest = nullptr;
        for (uint32 entry : entries)
        {
            std::vector<Creature*> enemies;
            me->GetCreatureListWithEntryInGrid(enemies, entry, range);
            for (Creature* enemy : enemies)
                if (enemy->IsAlive() && std::fabs(enemy->GetPositionY() - me->GetPositionY()) < 3.0f && enemy->GetPositionX() > me->GetPositionX() - 2.0f)
                    if (!closest || me->GetExactDist2d(enemy) < me->GetExactDist2d(closest))
                        closest = enemy;
        }

        return closest;
    }

    void IsSummonedBy(Unit* summoner) override
    {
        me->m_SightDistance = 150.0f;
        me->m_CombatDistance = 150.0f;

        me->SetDisplayFromModel(0);

        if (Creature* vehicle = summoner->GetVehicleCreatureBase())
            if (vehicle->IsAIEnabled())
                vehicle->AI()->JustSummoned(me);
    }

    // The plants never use the threat list, they look for the closest enemy of their lane on their own
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void AttackStart(Unit* who) override
    {
        if (_currentEntry != NPC_SPITTER && _currentEntry != NPC_FREEZYA)
            return;

        if (!IsBrazieEnemy(who->GetEntry()))
            return;

        if (Creature* spitterTarget = me->FindNearestCreature(NPC_SPITTER_TARGET, 150.0f, true))
        {
            Position pos = me->GetPosition();
            pos.SetOrientation(pos.GetAngle(spitterTarget));

            if (pos.HasInLine(who, 5.0f, 0.f))
            {
                me->SetFacingToObject(spitterTarget);
                me->SetNoCallAssistance(true);
                CreatureAI::AttackStart(who);
            }
        }
    }

    uint32 GetData(uint32 type) const override
    {
        if (type == DATA_CURRENT_ENTRY)
            return _currentEntry;

        return 0;
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
    {
        switch (spell->Id)
        {
            case SPELL_PLANT_SPITTER:
                me->UpdateEntry(NPC_SPITTER);
                _currentEntry = NPC_SPITTER;
                break;
            case SPELL_PLANT_SUNFLOWER:
                me->UpdateEntry(NPC_SUNFLOWER);
                _currentEntry = NPC_SUNFLOWER;
                _events.ScheduleEvent(EVENT_SUNLIGHT, 16s);
                break;
            case SPELL_PLANT_FREEZYA:
                me->UpdateEntry(NPC_FREEZYA);
                _currentEntry = NPC_FREEZYA;
                break;
            case SPELL_PLANT_ROCKNUT:
                me->UpdateEntry(NPC_ROCKNUT);
                _currentEntry = NPC_ROCKNUT;
                break;
            case SPELL_PLANT_STRANGLER_VINE:
                me->UpdateEntry(NPC_STRANGLER_VINE);
                _currentEntry = NPC_STRANGLER_VINE;
                _events.ScheduleEvent(EVENT_STRANGLE, 1s);
                break;
            case SPELL_PLANT_PUMPKIN_BOMB:
                me->UpdateEntry(NPC_PUMPKIN_BOMB);
                _currentEntry = NPC_PUMPKIN_BOMB;
                // The bomb is no mine, it explodes shortly after it has been planted (cast time of the explosion)
                _events.ScheduleEvent(EVENT_PUMPKIN_EXPLODE, 2s);
                break;
            default:
                return;
        }

        me->SetFullHealth(); // The new entry has more health than the empty spot
        me->SetDisplayFromModel(1);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
            case EVENT_SUNLIGHT:
                DoCastSelf(SPELL_SUNLIGHT, true);
                if (TempSummon* summon = me->ToTempSummon())
                {
                    if (Unit* summoner = summon->GetSummoner())
                    {
                        uint8 randomPositionIndex = urand(0, MAX_EMPTY_SPOT_POSITIONS - 1);
                        Position pos = EmptySpotPositions[randomPositionIndex];
                        float angle = frand(0, float(M_PI * 2));
                        float x = pos.GetPositionX() + cos(angle) * 3;
                        float y = pos.GetPositionY() + sin(angle) * 3;

                        summoner->CastSpell(Position{ x, y, pos.GetPositionZ() + 50.0f }, SPELL_CREATE_RANDOM_SUN_POWER, true);
                    }
                }
                _events.Repeat(17s);
                break;
            case EVENT_STRANGLE:
            {
                Creature* enemy = ObjectAccessor::GetCreature(*me, _heldEnemyGUID);
                if (!enemy || !enemy->IsAlive())
                {
                    enemy = FindEnemyInLane({ NPC_ZOMBIE, NPC_GHOUL }, 6.0f);
                    _heldEnemyGUID = enemy ? enemy->GetGUID() : ObjectGuid::Empty;
                    if (enemy)
                        enemy->SetControlled(true, UNIT_STATE_ROOT);
                }

                _events.Repeat(1s);

                if (enemy)
                    Unit::DealDamage(me, enemy, STRANGLER_VINE_DAMAGE, 0, DOT, SPELL_SCHOOL_MASK_NATURE);
                break;
            }
            case EVENT_PUMPKIN_EXPLODE:
                DoCastSelf(SPELL_PUMPKIN_EXPLOSION, true);
                ClearSpot();
                break;
            default:
                break;
            }
        }

        if ((_currentEntry != NPC_SPITTER && _currentEntry != NPC_FREEZYA) || !me->isAttackReady())
            return;

        if (!me->GetVictim())
        {
            if (Creature* enemy = FindEnemyInLane({ NPC_ZOMBIE, NPC_GHOUL, NPC_ABOMINATION, NPC_WARDEN_STILLWATER }, 80.0f))
                AttackStart(enemy);

            if (!me->GetVictim())
            {
                me->resetAttackTimer();
                return;
            }
        }

        DoSpellAttackIfReady(_currentEntry == NPC_SPITTER ? SPELL_VENOM_SPIT : SPELL_FREEZYA_BLAST);
    }

private:
    EventMap _events;
    uint32 _currentEntry;
    ObjectGuid _heldEnemyGUID;
};

struct npc_brazie_zombie : public ScriptedAI
{
    npc_brazie_zombie(Creature* creature) : ScriptedAI(creature), _pathIndex(0), _notifiedLowHealth(false)
    {
    }

    void IsSummonedBy(Unit* summoner) override
    {
        me->m_SightDistance = 3.0f;
        me->m_CombatDistance = 3.0f;

        me->SetWalk(true);

        if (Creature* vehicle = summoner->GetVehicleCreatureBase())
            if (vehicle->IsAIEnabled())
                vehicle->AI()->JustSummoned(me);

        for (uint8 i = 0; i < MAX_TARGET_POSITIONS; i++)
            if (me->GetPosition().GetExactDist(SpitterTargetPositions[i]) <= 1.0f)
                _pathIndex = i;

        if (me->GetEntry() == NPC_ZOMBIE)
            DoCastSelf(SPELL_ZOMBIE_GROWL);
        else if (me->GetEntry() == NPC_GHOUL)
        {
            me->SetDisplayFromModel(3);
            DoCastSelf(SPELL_GHOUL_GROWL, true);
            DoCastSelf(SPELL_BUCKET_HEAD, true);
        }
        else if (me->GetEntry() == NPC_ABOMINATION)
            DoCastSelf(SPELL_ABOMINATION_GROWL, true);
        else if (me->GetEntry() == NPC_WARDEN_STILLWATER)
        {
            DoCastSelf(SPELL_BOSS_GROWL, true);
            Talk(SAY_STILLWATER_AGGRO);
        }

        _events.ScheduleEvent(EVENT_MOVE_TO_GOAL_POSITION, 2s + 400ms);
    }

    // The enemies walk down their lane and only stop for plants that pass the check of AttackStart
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void AttackStart(Unit* who) override
    {
        // Just to make sure that a zombie wont call nearby zombies for aid
        if (who->GetDistance(me) > 3.0f)
            return;

        // If we have a plant very close to us we assume that this plant has been added afterwards
        if (me->GetPosition().GetExactDist(who) < 3.0f)
            return;

        // Do not attack plants behind me if they got replanted
        if (!who->isInFront(me, 1.8f))
            return;

        Position pos = me->GetPosition();
        pos.SetOrientation(pos.GetAngle(GoalStalkerPositions[_pathIndex]));

        if (pos.HasInLine(who, 4.8f, 0.f))
        {
            if (Creature* target = who->ToCreature())
            {
                if (target->IsAIEnabled())
                {
                    // Abominations are big enough to walk around the Rocknuts
                    if (me->GetEntry() == NPC_ABOMINATION && target->AI()->GetData(DATA_CURRENT_ENTRY) == NPC_ROCKNUT)
                        return;

                    if (target->AI()->GetData(DATA_CURRENT_ENTRY) != NPC_EMPTY_SPOT || target->GetEntry() == NPC_FERTILITIZE_O_TRON_2000)
                    {
                        me->SetNoCallAssistance(true);
                        me->StopMoving();
                        CreatureAI::AttackStart(who);
                    }
                }
            }
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (me->GetEntry() == NPC_WARDEN_STILLWATER)
            Talk(SAY_STILLWATER_DEATH);

        if (TempSummon* summon = me->ToTempSummon())
            if (Unit* summoner = summon->GetSummoner())
                if (Creature* vehicle = summoner->GetVehicleCreatureBase())
                    if (vehicle->IsAIEnabled())
                        vehicle->AI()->DoAction(me->GetEntry() == NPC_WARDEN_STILLWATER ? ACTION_STILLWATER_DIED : ACTION_ZOMBIE_DIED);

        me->DespawnOrUnsummon(4s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (me->HealthBelowPctDamaged(50, damage) && !_notifiedLowHealth)
        {
            if (me->GetEntry() == NPC_ZOMBIE)
                DoCastSelf(SPELL_LEAKING_GUTS, true);
            else if (me->GetEntry() == NPC_GHOUL)
            {
                me->RemoveAurasDueToSpell(SPELL_BUCKET_HEAD);
                DoCastSelf(SPELL_BUCKET, true);
            }

            if (TempSummon* summon = me->ToTempSummon())
            {
                if (Unit* summoner = summon->GetSummoner())
                {
                    if (Creature* vehicle = summoner->GetVehicleCreatureBase())
                    {
                        if (vehicle->IsAIEnabled())
                        {
                            if (me->GetEntry() == NPC_ZOMBIE)
                                vehicle->AI()->DoAction(ACTION_ZOMBIE_DAMAGED);
                            else if (me->GetEntry() == NPC_GHOUL)
                                vehicle->AI()->DoAction(ACTION_GHOUL_DAMAGED);
                        }
                    }
                }
            }

            _notifiedLowHealth = true;
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        if (id == POINT_GOAL_STALKER)
            if (me->GetPosition().GetExactDist(GoalStalkerPositions[_pathIndex]) <= 0.1f)
                if (TempSummon* summon = me->ToTempSummon())
                    if (Unit* summoner = summon->GetSummoner())
                        if (Creature* vehicle = summoner->GetVehicleCreatureBase())
                            if (vehicle->IsAIEnabled())
                                vehicle->AI()->DoAction(ACTION_QUEST_FAILED);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MOVE_TO_GOAL_POSITION:
                    me->GetMotionMaster()->MovePoint(POINT_GOAL_STALKER, GoalStalkerPositions[_pathIndex], false);
                    _events.ScheduleEvent(EVENT_CHECK_VICTIM_STATE, 1s);
                    break;
                case EVENT_CHECK_VICTIM_STATE:
                    if (Unit* victim = me->GetVictim())
                    {
                        if (Creature* target = victim->ToCreature())
                        {
                            if (target->IsAIEnabled())
                            {
                                if (target->AI()->GetData(DATA_CURRENT_ENTRY) == NPC_EMPTY_SPOT)
                                {
                                    me->AttackStop();
                                    me->SetWalk(true);
                                    me->GetMotionMaster()->MovePoint(POINT_GOAL_STALKER, GoalStalkerPositions[_pathIndex], false);
                                }
                            }
                        }
                    }
                    else
                    {
                        AttackObstacle();
                        if (!me->GetVictim() && !me->isMoving() && !me->HasUnitState(UNIT_STATE_ROOT)) // The victim is gone, e.g. a lawnmower that has driven away
                            me->GetMotionMaster()->MovePoint(POINT_GOAL_STALKER, GoalStalkerPositions[_pathIndex], false);
                    }
                    _events.Repeat(500ms);
                    break;
                default:
                    break;
            }
        }
        DoMeleeAttackIfReady();

    }
private:
    // Attacks the first plant or lawnmower that is in the way
    void AttackObstacle()
    {
        for (uint32 entry : { NPC_SPITTER, NPC_SUNFLOWER, NPC_FREEZYA, NPC_ROCKNUT, NPC_STRANGLER_VINE, NPC_PUMPKIN_BOMB, NPC_FERTILITIZE_O_TRON_2000 })
        {
            std::vector<Creature*> obstacles;
            me->GetCreatureListWithEntryInGrid(obstacles, entry, 10.0f);
            for (Creature* obstacle : obstacles)
            {
                if (!obstacle->IsAlive() || !me->IsValidAttackTarget(obstacle))
                    continue;

                AttackStart(obstacle);
                if (me->GetVictim())
                    return;
            }
        }
    }

    EventMap _events;
    uint8 _pathIndex;
    bool _notifiedLowHealth;
};

struct npc_brazie_vehicle_notifier : public ScriptedAI
{
    npc_brazie_vehicle_notifier(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        switch (me->GetEntry())
        {
        case NPC_SOLAR_POWER:
        case NPC_FREEZYA_SEEDS:
        case NPC_STRANGLER_VINE_SEEDS:
            me->SetDisplayFromModel(1);
            me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
            break;
        case NPC_PLACE_IT_HERE:
            me->Relocate(EmptySpotPositions[0]);
            me->SetDisplayFromModel(1);
            break;
        default:
            me->SetDisplayFromModel(0);
            break;
        }

        if (Creature* vehicle = summoner->GetVehicleCreatureBase())
            if (vehicle->IsAIEnabled())
                vehicle->AI()->JustSummoned(me);
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spell) override
    {
        if (!caster || !caster->IsUnit())
            return;

        switch (spell->Id)
        {
        case SPELL_GAIN_SOLAR_POWER_SPELLCLICK:
            if (Unit* vehicle = caster->ToUnit()->GetVehicleCreatureBase())
                DoCast(vehicle, SPELL_GAIN_SOLAR_POWER_ENERGIZE, true);
            me->GetMotionMaster()->MoveJump(SolarPowerJumpPos, 45.0f, 20.0f);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            me->DespawnOrUnsummon(Seconds(2));
            break;
        case SPELL_GET_FREEZYA_SEEDS:
        case SPELL_GET_STRANGLER_SEEDS:
            me->GetMotionMaster()->MoveJump(FreezyaSeedJumpPos, 45.0f, 20.0f);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            me->DespawnOrUnsummon(Seconds(2));
            break;
        default:
            break;
        }
    }
};

class spell_brazie_summon_plant : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo(
            {
                SPELL_SUNFLOWER_HIGHLIGHT,
                SPELL_SPITTER_HIGHLIGHT
            });
    }

    SpellCastResult CheckLocation()
    {
        if (Creature* creature = GetCaster()->ToCreature())
            if (CAST_AI(npc_brazie_the_bonatist_vehicle,
                creature->AI())->IsSpotFree(GetExplTargetDest()->GetPosition()))
                return SPELL_CAST_OK;

        return SPELL_FAILED_BAD_TARGETS;
    }

    void PreventEffect(SpellEffIndex effIndex)
    {
        PreventHitEffect(effIndex);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (!caster || caster->GetTypeId() != TYPEID_UNIT)
            return;

        Creature* creature = caster->ToCreature();

        if (creature->IsAIEnabled())
        {
            creature->AI()->SetData(DATA_PLANTED, GetSpellInfo()->Id);

            if (creature->HasAura(SPELL_SUNFLOWER_HIGHLIGHT))
                creature->AI()->DoAction(ACTION_FIRST_SUNFLOWER_PLANTED);

            if (creature->HasAura(SPELL_SPITTER_HIGHLIGHT))
                creature->AI()->DoAction(ACTION_FIRST_SPITTER_PLANTED);
        }
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_brazie_summon_plant::CheckLocation);
        OnEffectHitTarget.Register(&spell_brazie_summon_plant::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
        OnEffectHit.Register(&spell_brazie_summon_plant::PreventEffect, EFFECT_0, SPELL_EFFECT_TRANS_DOOR);
    }
};

class spell_brazie_highlight : public SpellScript
{
    void SetDest(SpellDestination& dest)
    {
        dest.Relocate(EmptySpotPositions[0]);
    }

    // The aura marks that the first plant is still missing. Its charge would be taken by any other spell, e.g. by the first collected solar power
    void KeepUntilPlanted()
    {
        if (Aura* aura = GetHitAura())
            aura->SetUsingCharges(false);
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_brazie_highlight::SetDest, EFFECT_1, TARGET_DEST_NEARBY_ENTRY);
        AfterHit.Register(&spell_brazie_highlight::KeepUntilPlanted);
    }
};

class spell_brazie_create_random_seed_sack : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_CREATE_RANDOM_FREEZYA_SACK });
    }

    void SetDest(SpellDestination& dest)
    {
        if (GetSpellInfo()->Id == SPELL_CREATE_WARDEN_STILLWATER)
            dest.Relocate(SpitterTargetPositions[CENTER_ZOMBIE_LANE_INDEX]);
        else
            dest.Relocate(FreezyaSeedSummonPos);
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_brazie_create_random_seed_sack::SetDest, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};

class spell_brazie_spit : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo(
            {
                SPELL_VENOM_SPIT,
                SPELL_FREEZYA_BLAST
            });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (targets.empty())
            return;

        if (GetSpellInfo()->Id == SPELL_VENOM_SPIT)
        {
            targets.sort(Trinity::ObjectDistanceOrderPred(GetCaster(), true));
            targets.resize(1);
        }
        else
        {
            std::list<WorldObject*> targetsBackup = targets;
            targetsBackup.remove_if(Trinity::UnitAuraCheck(true, SPELL_FREEZYA_BLAST));
            if (targetsBackup.empty())
            {
                targets.sort(Trinity::ObjectDistanceOrderPred(GetCaster(), true));
                targets.resize(1);
            }
            else
            {
                targets = targetsBackup;
                targets.sort(Trinity::ObjectDistanceOrderPred(GetCaster(), true));
                targets.resize(1);
            }
        }
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_brazie_spit::FilterTargets, EFFECT_ALL, TARGET_UNIT_CONE_CASTER_TO_DEST_ENEMY);
    }
};

// 15941, 16087, 16088 - Survive 15 waves with the given plants only
class achievement_brazie_allowed_plants : public AchievementCriteriaScript
{
public:
    achievement_brazie_allowed_plants(char const* name, uint32 allowedPlants) : AchievementCriteriaScript(name), _allowedPlants(allowedPlants) { }

    bool OnCheck(Player* source, Unit* /*target*/) override
    {
        Creature* vehicle = source->GetVehicleCreatureBase();
        if (!vehicle || vehicle->GetScriptName() != "npc_brazie_the_bonatist_vehicle" || !vehicle->IsAIEnabled())
            return false;

        return !(vehicle->AI()->GetData(DATA_PLANTED) & ~_allowedPlants);
    }

private:
    uint32 _allowedPlants;
};
}

void AddSC_hillsbrad_foothills()
{
    using namespace HillsbradFoothills;
    RegisterCreatureAI(npc_brazie_the_bonatist_vehicle);
    RegisterCreatureAI(npc_brazie_fertilitize_o_tron_2000);
    RegisterCreatureAI(npc_brazie_spot);
    RegisterCreatureAI(npc_brazie_zombie);
    RegisterCreatureAI(npc_brazie_vehicle_notifier);
    RegisterSpellScript(spell_brazie_summon_plant);
    RegisterSpellScript(spell_brazie_highlight);
    RegisterSpellScript(spell_brazie_create_random_seed_sack);
    RegisterSpellScript(spell_brazie_spit);
    new achievement_brazie_allowed_plants("achievement_bloom_and_doom_sunflowers_vines", PLANT_MASK_SUNFLOWER | PLANT_MASK_STRANGLER_VINE);
    new achievement_brazie_allowed_plants("achievement_bloom_and_doom_no_rocknuts", ~uint32(PLANT_MASK_ROCKNUT));
    new achievement_brazie_allowed_plants("achievement_bloom_and_doom_sunflowers_rocknuts_pumpkins", PLANT_MASK_SUNFLOWER | PLANT_MASK_ROCKNUT | PLANT_MASK_PUMPKIN_BOMB);
}
