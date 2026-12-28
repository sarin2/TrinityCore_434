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
#include "AreaBoundary.h"
#include "Creature.h"
#include "CreatureAI.h"
#include "EventMap.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Log.h"
#include "Map.h"
#include "MotionMaster.h"
#include "Player.h"
#include "stratholme.h"
#include "TemporarySummon.h"
#include <array>
#include <bitset>

namespace Stratholme
{
enum InstanceEvents
{
    EVENT_BARON_RUN             = 1,
    EVENT_CHECK_PROGRESS        = 2,
    EVENT_CRYSTALS_DESTROYED    = 3,
    EVENT_RAMSTEIN              = 4,
    EVENT_CLOSE_RAMSTEIN_DOOR   = 5
};

enum StratholmeMisc
{
    SAY_YSIDA_SAVED             = 0,
    SAY_ACOLYTE_CRYSTAL_FALLEN  = 0,
    SAY_SENTRY_INTRO            = 0,
    SAY_ELIGOR_VICTORY          = 0,
    DATA_RELIEF_ARRIVED         = 1,        // smart_scripts of Eligor Dawnbringer and Packmaster Stonebruiser
    RELIEF_AFTER_VICTORY        = 1,
    RELIEF_AFTER_LOADING        = 2,

    SPAWN_ID_ACOLYTE_HERALD     = 53267,    // stands apart from the ziggurats, his yells are heard everywhere

    ZIGGURAT_COUNT              = 3,
    POSTBOX_COUNT               = 6,
    POSTBOXES_FOR_MALOWN        = 3,
    SENTRY_COUNT                = 5,

    RELIEF_BASTION              = 0,        // map summon groups
    RELIEF_SLAUGHTERHOUSE       = 1,
    RELIEF_COUNT                = 2
};

// Seconds
uint32 const ReliefDelay = 6;
uint32 const CrystalRespawnDelay = 7 * DAY;

// Ash'ari Crystals in the order of the ziggurat types (Baroness Anastari, Nerub'enkan, Maleki the Pallid)
Position const ZigguratPos[ZIGGURAT_COUNT] =
{
    { 3847.58f, -3748.46f, 148.2f },
    { 3838.85f, -3500.02f, 144.3f },
    { 4057.59f, -3665.95f, 135.7f }
};

float const ZigguratRadius = 30.0f;

std::array<uint32, POSTBOX_COUNT> const Postboxes = {{ 176346, 176349, 176350, 176351, 176352, 176353 }};

Position const MalownPos[POSTBOX_COUNT] =
{
    { 3684.0f, -3408.5f, 133.1f, 2.4f },
    { 3655.5f, -3170.0f, 127.9f, 2.2f },
    { 3663.5f, -3474.0f, 138.2f, 3.6f },
    { 3645.0f, -3637.5f, 138.4f, 3.7f },
    { 3568.0f, -3350.5f, 130.6f, 3.7f },
    { 3479.5f, -3297.5f, 131.2f, 2.6f }
};

Position const RamsteinPos = { 4032.84f, -3390.24f, 119.73f, 4.71f };

Position const SentryPos[SENTRY_COUNT] =
{
    { 4032.8f, -3392.2f, 119.4f, 4.71f },
    { 4029.6f, -3391.4f, 119.5f, 4.71f },
    { 4036.0f, -3391.4f, 119.5f, 4.71f },
    { 4031.2f, -3394.6f, 118.9f, 4.71f },
    { 4034.4f, -3394.6f, 118.9f, 4.71f }
};

Position const ReliefPos[RELIEF_COUNT] =
{
    { 3425.0f, -3056.0f, 136.8f },
    { 4032.8f, -3404.0f, 116.5f }
};

// Everything behind the portcullis of the Gauntlet
RectangleBoundary const SlaughterSquare(3955.0f, 4135.0f, -3502.0f, -3290.0f);

ObjectData const creatureData[] =
{
    { NPC_HEARTSINGER_FORRESTEN,   BOSS_HEARTHSINGER_FORRESTEN },
    { NPC_TIMMY_THE_CRUEL,         BOSS_TIMMY_THE_CRUEL        },
    { NPC_COMMANDER_MALOR,         BOSS_COMMANDER_MALOR        },
    { NPC_WILLEY_HOPEBREAKER,      BOSS_WILLEY_HOPEBREAKER     },
    { NPC_INSTRUCTOR_GALFORD,      BOSS_INSTRUCTOR_GALFORD     },
    { NPC_BALNAZZAR,               BOSS_BALNAZZAR              },
    { NPC_POSTMASTER_MALOWN,       BOSS_POSTMASTER_MALOWN      },
    { 0,                           0                           }, // END
};

class instance_stratholme : public InstanceMapScript
{
    public:
        instance_stratholme() : InstanceMapScript(StratholmeScriptName, 329) { }

        struct instance_stratholme_InstanceMapScript : public InstanceScript
        {
            instance_stratholme_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(MAX_ENCOUNTER);
                LoadObjectData(creatureData, nullptr);

                for (uint8 i = 0; i < MAX_ENCOUNTER_OLD; ++i)
                    EncounterState[i] = NOT_STARTED;

                for (uint8 i = 0; i < 5; ++i)
                    IsSilverHandDead[i] = false;

                _openedPostboxes = 0;
                _malownPostbox = 0;
                _squareGateClosed = false;
                _ramsteinCalled = false;
                _sentriesCalled = false;
                _reliefDelay.fill(0);

                events.ScheduleEvent(EVENT_CHECK_PROGRESS, 1s);
            }

            uint32 EncounterState[MAX_ENCOUNTER_OLD];

            bool IsSilverHandDead[5];

            ObjectGuid serviceEntranceGUID;
            ObjectGuid gauntletGate1GUID;
            ObjectGuid ziggurat1GUID;
            ObjectGuid ziggurat2GUID;
            ObjectGuid ziggurat3GUID;
            ObjectGuid ziggurat4GUID;
            ObjectGuid ziggurat5GUID;
            ObjectGuid portGauntletGUID;
            ObjectGuid portSlaugtherGUID;
            ObjectGuid portElderGUID;
            ObjectGuid ysidaCageGUID;

            ObjectGuid baronGUID;
            ObjectGuid ysidaGUID;
            ObjectGuid ysidaTriggerGUID;
            std::array<ObjectGuid, ZIGGURAT_COUNT> _crystalGUIDs;
            std::array<GuidSet, ZIGGURAT_COUNT> _acolyteGUIDs;
            GuidSet abomnationGUID;
            GuidSet _armyGUIDs;     // Mindless Undead and Black Guard Sentries
            ObjectGuid _ramsteinGUID;
            ObjectGuid _malownGUID;
            std::array<GuidSet, RELIEF_COUNT> _questGiverGUIDs;
            std::array<GuidVector, RELIEF_COUNT> _reliefGUIDs;
            std::array<ObjectGuid, RELIEF_COUNT> _commanderGUIDs;
            std::array<uint32, RELIEF_COUNT> _reliefDelay;
            uint32 _openedPostboxes;
            uint32 _malownPostbox;
            bool _squareGateClosed;
            bool _ramsteinCalled;
            bool _sentriesCalled;
            EventMap events;

            // The ziggurats: IN_PROGRESS = the boss is dead and his ziggurat open, DONE = the acolytes are dead and the crystal has fallen
            bool AreCrystalsDestroyed() const
            {
                return EncounterState[1] == DONE && EncounterState[2] == DONE && EncounterState[3] == DONE;
            }

            bool IsSlaughterSquareOpen() const
            {
                return AreCrystalsDestroyed() || EncounterState[4] == SPECIAL || EncounterState[4] == DONE || EncounterState[5] == DONE;
            }

            static uint8 GetZiggurat(Creature const* creature)
            {
                for (uint8 i = 0; i < ZIGGURAT_COUNT; ++i)
                    if (creature->GetHomePosition().GetExactDist2d(&ZigguratPos[i]) < ZigguratRadius)
                        return i;

                return ZIGGURAT_COUNT;
            }

            bool IsAnyAlive(GuidSet const& guids) const
            {
                for (ObjectGuid const& guid : guids)
                    if (Creature* creature = instance->GetCreature(guid))
                        if (creature->IsAlive())
                            return true;

                return false;
            }

            bool IsPlayerInSlaughterSquare() const
            {
                for (MapReference const& ref : instance->GetPlayers())
                    if (Player* player = ref.GetSource())
                        if (player->IsAlive() && !player->IsGameMaster() && SlaughterSquare.IsWithinBoundary(player->GetPosition()))
                            return true;

                return false;
            }

            void TalkBaron(uint8 text)
            {
                if (Creature* baron = instance->GetCreature(baronGUID))
                    if (baron->IsAlive())
                        baron->AI()->Talk(text);
            }

            void DestroyCrystal(uint8 ziggurat)
            {
                if (Creature* crystal = instance->GetCreature(_crystalGUIDs[ziggurat]))
                {
                    crystal->SetRespawnDelay(CrystalRespawnDelay);
                    crystal->KillSelf();
                }

                if (Creature* herald = instance->GetCreatureBySpawnId(SPAWN_ID_ACOLYTE_HERALD))
                    if (herald->IsAlive())
                        herald->AI()->Talk(SAY_ACOLYTE_CRYSTAL_FALLEN);

                if (AreCrystalsDestroyed())
                {
                    HandleGameObject(portGauntletGUID, true);
                    HandleGameObject(portSlaugtherGUID, true);
                    events.ScheduleEvent(EVENT_CRYSTALS_DESTROYED, 2s);
                }
            }

            void UpdateZiggurats()
            {
                for (uint8 i = 0; i < ZIGGURAT_COUNT; ++i)
                    if (EncounterState[1 + i] == IN_PROGRESS && instance->IsGridLoaded(ZigguratPos[i]) && !IsAnyAlive(_acolyteGUIDs[i]))
                        SetData(TYPE_BARONESS + i, DONE);
            }

            void UpdateSlaughterSquare()
            {
                if (!instance->IsGridLoaded(RamsteinPos))
                    return;

                bool const isPlayerInside = IsPlayerInSlaughterSquare();

                // Nobody is left behind the portcullis: open the way for the next attempt
                if (_squareGateClosed && !isPlayerInside)
                {
                    _squareGateClosed = false;
                    HandleGameObject(portGauntletGUID, true);
                }

                if (!isPlayerInside || EncounterState[5] == DONE)
                    return;

                switch (EncounterState[4])
                {
                    case NOT_STARTED:
                    case IN_PROGRESS:
                    {
                        Creature* ramstein = instance->GetCreature(_ramsteinGUID);
                        if (!_ramsteinCalled && !(ramstein && ramstein->IsAlive()) && AreCrystalsDestroyed() && !IsAnyAlive(abomnationGUID))
                        {
                            _ramsteinCalled = true;
                            TalkBaron(SAY_EVENT_RAMSTEIN);
                            events.ScheduleEvent(EVENT_RAMSTEIN, 5s);
                        }
                        break;
                    }
                    case SPECIAL:
                        if (IsAnyAlive(_armyGUIDs))
                            break;

                        if (_sentriesCalled)
                        {
                            SetData(TYPE_RAMSTEIN, DONE);
                            break;
                        }

                        _sentriesCalled = true;
                        for (uint8 i = 0; i < SENTRY_COUNT; ++i)
                        {
                            if (Creature* sentry = instance->SummonCreature(NPC_BLACK_GUARD, SentryPos[i]))
                            {
                                if (!i)
                                    sentry->AI()->Talk(SAY_SENTRY_INTRO);
                                sentry->AI()->AttackStart(sentry->SelectNearestPlayer(100.0f));
                            }
                        }
                        break;
                    default:
                        break;
                }
            }

            void UpdateMalown()
            {
                if (!_malownPostbox || GetBossState(BOSS_POSTMASTER_MALOWN) == DONE || instance->GetCreature(_malownGUID))
                    return;

                if (instance->IsGridLoaded(MalownPos[_malownPostbox - 1]))
                    instance->SummonCreature(NPC_POSTMASTER_MALOWN, MalownPos[_malownPostbox - 1]);
            }

            // The Argent Crusade takes over the half of the city whose master is dead
            void UpdateRelief(uint8 relief, bool isMasterDead)
            {
                if (!isMasterDead)
                    return;

                bool const isFresh = _reliefDelay[relief] != 0;
                if (isFresh && --_reliefDelay[relief])
                    return;

                for (ObjectGuid const& guid : _questGiverGUIDs[relief])
                    if (Creature* questGiver = instance->GetCreature(guid))
                        questGiver->DespawnOrUnsummon(0, Seconds(CrystalRespawnDelay));
                _questGiverGUIDs[relief].clear();

                if (!instance->IsGridLoaded(ReliefPos[relief]))
                    return;

                if (instance->GetCreature(_commanderGUIDs[relief]))
                    return;

                for (ObjectGuid const& guid : _reliefGUIDs[relief])
                    if (Creature* summon = instance->GetCreature(guid))
                        summon->DespawnOrUnsummon();
                _reliefGUIDs[relief].clear();

                std::list<TempSummon*> summons;
                instance->SummonCreatureGroup(relief, &summons);
                for (TempSummon* summon : summons)
                {
                    _reliefGUIDs[relief].push_back(summon->GetGUID());
                    summon->AI()->SetData(DATA_RELIEF_ARRIVED, isFresh ? RELIEF_AFTER_VICTORY : RELIEF_AFTER_LOADING);
                    if (summon->GetEntry() != NPC_ELIGOR_DAWNBRINGER_BASTION && summon->GetEntry() != NPC_ELIGOR_DAWNBRINGER)
                        continue;

                    _commanderGUIDs[relief] = summon->GetGUID();
                    if (isFresh && relief == RELIEF_SLAUGHTERHOUSE)
                        summon->AI()->Talk(SAY_ELIGOR_VICTORY);
                }
            }

            //if withRestoreTime true, then newState will be ignored and GO should be restored to original state after 10 seconds
            void UpdateGoState(ObjectGuid goGuid, uint32 newState, bool withRestoreTime)
            {
                if (!goGuid)
                    return;

                if (GameObject* go = instance->GetGameObject(goGuid))
                {
                    if (withRestoreTime)
                        go->UseDoorOrButton(10);
                    else
                        go->SetGoState((GOState)newState);
                }
            }

            void OnCreatureCreate(Creature* creature) override
            {
                InstanceScript::OnCreatureCreate(creature);

                switch (creature->GetEntry())
                {
                    case NPC_BARON:
                        baronGUID = creature->GetGUID();
                        break;
                    case NPC_YSIDA_TRIGGER:
                        ysidaTriggerGUID = creature->GetGUID();
                        break;
                    case NPC_CRYSTAL:
                    {
                        uint8 const ziggurat = GetZiggurat(creature);
                        if (ziggurat < ZIGGURAT_COUNT)
                            _crystalGUIDs[ziggurat] = creature->GetGUID();
                        break;
                    }
                    case NPC_THUZADIN_ACOLYTE:
                    {
                        uint8 const ziggurat = GetZiggurat(creature);
                        if (ziggurat < ZIGGURAT_COUNT)
                            _acolyteGUIDs[ziggurat].insert(creature->GetGUID());
                        break;
                    }
                    case NPC_ABOM_BILE:
                    case NPC_ABOM_VENOM:
                        abomnationGUID.insert(creature->GetGUID());
                        break;
                    case NPC_RAMSTEIN:
                        _ramsteinGUID = creature->GetGUID();
                        break;
                    case NPC_MINDLESS_UNDEAD:
                    case NPC_BLACK_GUARD:
                        _armyGUIDs.insert(creature->GetGUID());
                        break;
                    case NPC_POSTMASTER_MALOWN:
                        _malownGUID = creature->GetGUID();
                        break;
                    case NPC_ELIGOR_DAWNBRINGER_BASTION:
                    case NPC_PACKMASTER_STONEBRUISER:
                        if (creature->GetSpawnId())
                            _questGiverGUIDs[RELIEF_BASTION].insert(creature->GetGUID());
                        break;
                    case NPC_ELIGOR_DAWNBRINGER:
                        if (creature->GetSpawnId())
                            _questGiverGUIDs[RELIEF_SLAUGHTERHOUSE].insert(creature->GetGUID());
                        break;
                    case NPC_YSIDA:
                        ysidaGUID = creature->GetGUID();
                        creature->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
                        break;
                }
            }

            void OnCreatureRemove(Creature* creature) override
            {
                InstanceScript::OnCreatureRemove(creature);

                switch (creature->GetEntry())
                {
                    case NPC_THUZADIN_ACOLYTE:
                        for (GuidSet& acolytes : _acolyteGUIDs)
                            acolytes.erase(creature->GetGUID());
                        break;
                    case NPC_ABOM_BILE:
                    case NPC_ABOM_VENOM:
                        abomnationGUID.erase(creature->GetGUID());
                        break;
                    case NPC_BLACK_GUARD:
                        // Unloaded with their grid: they stand there again for the next attempt
                        if (creature->IsAlive())
                            _sentriesCalled = false;
                        _armyGUIDs.erase(creature->GetGUID());
                        break;
                    case NPC_MINDLESS_UNDEAD:
                        _armyGUIDs.erase(creature->GetGUID());
                        break;
                }
            }

            void OnGameObjectCreate(GameObject* go) override
            {
                switch (go->GetEntry())
                {
                    case GO_SERVICE_ENTRANCE:
                        serviceEntranceGUID = go->GetGUID();
                        break;
                    case GO_GAUNTLET_GATE1:
                        //weird, but unless flag is set, client will not respond as expected. DB bug?
                        go->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_LOCKED);
                        gauntletGate1GUID = go->GetGUID();
                        break;
                    case GO_ZIGGURAT1:
                        ziggurat1GUID = go->GetGUID();
                        if (GetData(TYPE_BARONESS) == IN_PROGRESS || GetData(TYPE_BARONESS) == DONE)
                            HandleGameObject(ObjectGuid::Empty, true, go);
                        break;
                    case GO_ZIGGURAT2:
                        ziggurat2GUID = go->GetGUID();
                        if (GetData(TYPE_NERUB) == IN_PROGRESS || GetData(TYPE_NERUB) == DONE)
                            HandleGameObject(ObjectGuid::Empty, true, go);
                        break;
                    case GO_ZIGGURAT3:
                        ziggurat3GUID = go->GetGUID();
                        if (GetData(TYPE_PALLID) == IN_PROGRESS || GetData(TYPE_PALLID) == DONE)
                            HandleGameObject(ObjectGuid::Empty, true, go);
                        break;
                    case GO_ZIGGURAT4:
                        ziggurat4GUID = go->GetGUID();
                        if (GetData(TYPE_BARON) == DONE || GetData(TYPE_RAMSTEIN) == DONE)
                            HandleGameObject(ObjectGuid::Empty, true, go);
                        break;
                    case GO_ZIGGURAT5:
                        ziggurat5GUID = go->GetGUID();
                        if (GetData(TYPE_BARON) == DONE || GetData(TYPE_RAMSTEIN) == DONE)
                            HandleGameObject(ObjectGuid::Empty, true, go);
                        break;
                    case GO_PORT_GAUNTLET:
                        portGauntletGUID = go->GetGUID();
                        if (IsSlaughterSquareOpen())
                            HandleGameObject(ObjectGuid::Empty, true, go);
                        break;
                    case GO_PORT_SLAUGTHER:
                        portSlaugtherGUID = go->GetGUID();
                        if (IsSlaughterSquareOpen())
                            HandleGameObject(ObjectGuid::Empty, true, go);
                        break;
                    case GO_PORT_ELDERS:
                        portElderGUID = go->GetGUID();
                        break;
                    case GO_YSIDA_CAGE:
                        ysidaCageGUID = go->GetGUID();
                        break;
                    default:
                        for (uint8 i = 0; i < POSTBOX_COUNT; ++i)
                            if (go->GetEntry() == Postboxes[i] && (_openedPostboxes & (1 << i)))
                                go->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                        break;
                }
            }

            bool SetBossState(uint32 type, ::EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                if (type == BOSS_BALNAZZAR && state == DONE)
                    _reliefDelay[RELIEF_BASTION] = ReliefDelay;

                return true;
            }

            void SetData(uint32 type, uint32 data) override
            {
                switch (type)
                {
                    case TYPE_BARON_RUN:
                        switch (data)
                        {
                            case IN_PROGRESS:
                                if (EncounterState[0] == IN_PROGRESS || EncounterState[0] == FAIL)
                                    break;
                                EncounterState[0] = data;
                                events.ScheduleEvent(EVENT_BARON_RUN, 2700000);
                                TC_LOG_DEBUG("scripts", "Instance Stratholme: Baron run in progress.");
                                break;
                            case FAIL:
                                DoRemoveAurasDueToSpellOnPlayers(SPELL_BARON_ULTIMATUM);
                                if (Creature* ysida = instance->GetCreature(ysidaGUID))
                                    ysida->CastSpell(ysida, SPELL_PERM_FEIGN_DEATH, true);
                                EncounterState[0] = data;
                                break;
                            case DONE:
                                EncounterState[0] = data;

                                if (Creature* ysida = instance->GetCreature(ysidaGUID))
                                {
                                    if (GameObject* cage = instance->GetGameObject(ysidaCageGUID))
                                        cage->UseDoorOrButton();

                                    float x, y, z;
                                    //! This spell handles the Dead man's plea quest completion
                                    ysida->CastSpell(nullptr, SPELL_YSIDA_SAVED, true);
                                    ysida->SetWalk(true);
                                    ysida->AI()->Talk(SAY_YSIDA_SAVED);
                                    ysida->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
                                    ysida->GetClosePoint(x, y, z, ysida->GetObjectScale() / 3, 4.0f);
                                    ysida->GetMotionMaster()->MovePoint(1, x, y, z);

                                    Map::PlayerList const& players = instance->GetPlayers();

                                    for (auto const& i : players)
                                    {
                                        if (Player* player = i.GetSource())
                                        {
                                            if (player->IsGameMaster())
                                                continue;

                                            //! im not quite sure what this one is supposed to do
                                            //! this is server-side spell
                                            player->CastSpell(ysida, SPELL_YSIDA_CREDIT_EFFECT, true);
                                        }
                                    }
                                }
                                events.CancelEvent(EVENT_BARON_RUN);
                                break;
                        }
                        break;
                    case TYPE_BARONESS:
                    case TYPE_NERUB:
                    case TYPE_PALLID:
                    {
                        uint8 const ziggurat = type - TYPE_BARONESS;
                        if (EncounterState[1 + ziggurat] == DONE)
                            break;

                        EncounterState[1 + ziggurat] = data;
                        if (data == IN_PROGRESS)
                        {
                            HandleGameObject(ziggurat == 0 ? ziggurat1GUID : ziggurat == 1 ? ziggurat2GUID : ziggurat3GUID, true);
                            SaveToDB();
                        }
                        else if (data == DONE)
                            DestroyCrystal(ziggurat);
                        break;
                    }
                    case TYPE_RAMSTEIN:
                        // An abomination which comes back later must not take back the progress
                        if (data == IN_PROGRESS && (EncounterState[4] == SPECIAL || EncounterState[4] == DONE))
                            break;

                        if (data == IN_PROGRESS)
                        {
                            HandleGameObject(portGauntletGUID, false);
                            _squareGateClosed = true;
                        }

                        // Ramstein is dead, the rest of the army comes
                        if (data == SPECIAL)
                            _sentriesCalled = false;

                        if (data == DONE)
                        {
                            HandleGameObject(ziggurat4GUID, true);
                            HandleGameObject(ziggurat5GUID, true);
                            HandleGameObject(portGauntletGUID, true);
                            _squareGateClosed = false;
                            TalkBaron(SAY_EVENT_BARON);
                        }
                        EncounterState[4] = data;
                        if (data == SPECIAL)
                            SaveToDB();
                        break;
                    case TYPE_BARON:
                        if (EncounterState[5] == DONE)
                            break;

                        if (data == IN_PROGRESS)
                        {
                            HandleGameObject(ziggurat4GUID, false);
                            HandleGameObject(ziggurat5GUID, false);
                        }
                        if (data == DONE || data == NOT_STARTED)
                        {
                            HandleGameObject(ziggurat4GUID, true);
                            HandleGameObject(ziggurat5GUID, true);
                        }
                        if (data == DONE)
                        {
                            HandleGameObject(portGauntletGUID, true);
                            _reliefDelay[RELIEF_SLAUGHTERHOUSE] = ReliefDelay;
                            if (GetData(TYPE_BARON_RUN) == IN_PROGRESS)
                                DoRemoveAurasDueToSpellOnPlayers(SPELL_BARON_ULTIMATUM);

                            SetData(TYPE_BARON_RUN, DONE);
                        }
                        EncounterState[5] = data;
                        break;
                    case DATA_POSTBOX:
                        if (!data || data > POSTBOX_COUNT || (_openedPostboxes & (1 << (data - 1))))
                            break;

                        _openedPostboxes |= 1 << (data - 1);
                        if (!_malownPostbox && std::bitset<POSTBOX_COUNT>(_openedPostboxes).count() >= POSTBOXES_FOR_MALOWN)
                            _malownPostbox = data;
                        SaveToDB();
                        break;
                    case TYPE_SH_AELMAR:
                        IsSilverHandDead[0] = (data) ? true : false;
                        break;
                    case TYPE_SH_CATHELA:
                        IsSilverHandDead[1] = (data) ? true : false;
                        break;
                    case TYPE_SH_GREGOR:
                        IsSilverHandDead[2] = (data) ? true : false;
                        break;
                    case TYPE_SH_NEMAS:
                        IsSilverHandDead[3] = (data) ? true : false;
                        break;
                    case TYPE_SH_VICAR:
                        IsSilverHandDead[4] = (data) ? true : false;
                        break;
                }

                if (data == DONE)
                    SaveToDB();
            }

            std::string GetSaveData() override
            {
                OUT_SAVE_INST_DATA;

                std::ostringstream saveStream;
                saveStream << EncounterState[0] << ' ' << EncounterState[1] << ' ' << EncounterState[2] << ' '
                    << EncounterState[3] << ' ' << EncounterState[4] << ' ' << EncounterState[5];

                uint32 defeatedBosses = 0;
                for (uint8 i = 0; i < MAX_ENCOUNTER; ++i)
                    if (GetBossState(i) == DONE)
                        defeatedBosses |= 1 << i;

                saveStream << ' ' << defeatedBosses << ' ' << _openedPostboxes << ' ' << _malownPostbox;

                OUT_SAVE_INST_DATA_COMPLETE;
                return saveStream.str();
            }

            void Load(char const* in) override
            {
                if (!in)
                {
                    OUT_LOAD_INST_DATA_FAIL;
                    return;
                }

                OUT_LOAD_INST_DATA(in);

                std::istringstream loadStream(in);
                loadStream >> EncounterState[0] >> EncounterState[1] >> EncounterState[2] >> EncounterState[3]
                >> EncounterState[4] >> EncounterState[5];

                // Older saves end here
                uint32 defeatedBosses = 0;
                loadStream >> defeatedBosses >> _openedPostboxes >> _malownPostbox;
                if (_malownPostbox > POSTBOX_COUNT)
                    _malownPostbox = 0;

                for (uint8 i = 0; i < MAX_ENCOUNTER; ++i)
                    SetBossState(i, (defeatedBosses & (1 << i)) ? DONE : NOT_STARTED);
                UpdateSpawnGroups();

                // 1, 2 and 3 are kept: the boss is dead, the acolytes of his ziggurat are not
                if (EncounterState[0] == IN_PROGRESS)
                    EncounterState[0] = NOT_STARTED;
                if (EncounterState[4] == IN_PROGRESS)
                    EncounterState[4] = NOT_STARTED;
                if (EncounterState[5] == IN_PROGRESS)
                    EncounterState[5] = NOT_STARTED;

                OUT_LOAD_INST_DATA_COMPLETE;
            }

            uint32 GetData(uint32 type) const override
            {
                  switch (type)
                  {
                      case TYPE_SH_QUEST:
                          if (IsSilverHandDead[0] && IsSilverHandDead[1] && IsSilverHandDead[2] && IsSilverHandDead[3] && IsSilverHandDead[4])
                              return 1;
                          return 0;
                      case TYPE_BARON_RUN:
                          return EncounterState[0];
                      case TYPE_BARONESS:
                          return EncounterState[1];
                      case TYPE_NERUB:
                          return EncounterState[2];
                      case TYPE_PALLID:
                          return EncounterState[3];
                      case TYPE_RAMSTEIN:
                          return EncounterState[4];
                      case TYPE_BARON:
                          return EncounterState[5];
                  }
                  return 0;
            }

            ObjectGuid GetGuidData(uint32 data) const override
            {
                switch (data)
                {
                    case DATA_BARON:
                        return baronGUID;
                    case DATA_YSIDA_TRIGGER:
                        return ysidaTriggerGUID;
                    case NPC_YSIDA:
                        return ysidaGUID;
                }
                return ObjectGuid::Empty;
            }

            void Update(uint32 diff) override
            {
                events.Update(diff);

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_BARON_RUN:
                            if (GetData(TYPE_BARON_RUN) != DONE)
                                SetData(TYPE_BARON_RUN, FAIL);
                            TC_LOG_DEBUG("scripts", "Instance Stratholme: Baron run event reached end. Event has state %u.", GetData(TYPE_BARON_RUN));
                            break;
                        case EVENT_CHECK_PROGRESS:
                            UpdateZiggurats();
                            UpdateSlaughterSquare();
                            UpdateMalown();
                            UpdateRelief(RELIEF_BASTION, GetBossState(BOSS_BALNAZZAR) == DONE);
                            UpdateRelief(RELIEF_SLAUGHTERHOUSE, EncounterState[5] == DONE);
                            events.Repeat(1s);
                            break;
                        case EVENT_CRYSTALS_DESTROYED:
                            TalkBaron(SAY_CRYSTALS_DESTROYED);
                            break;
                        case EVENT_RAMSTEIN:
                            _ramsteinCalled = false;
                            if (!instance->IsGridLoaded(RamsteinPos))
                                break;
                            HandleGameObject(ziggurat4GUID, true);
                            instance->SummonCreature(NPC_RAMSTEIN, RamsteinPos);
                            events.ScheduleEvent(EVENT_CLOSE_RAMSTEIN_DOOR, 10s);
                            break;
                        case EVENT_CLOSE_RAMSTEIN_DOOR:
                            if (EncounterState[4] != DONE && EncounterState[5] != DONE)
                                HandleGameObject(ziggurat4GUID, false);
                            break;
                        default:
                            break;
                    }
                }
            }
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_stratholme_InstanceMapScript(map);
        }
};
}

void AddSC_instance_stratholme()
{
    using namespace Stratholme;
    new instance_stratholme();
}
