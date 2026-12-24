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
 * Quest line of the legendary staff "Dragonwrath, Tarecgosa's Rest" (71086)
 *
 * The parts of the quest line which take place in dungeons are found in
 * Kalimdor/Firelands/firelands_legendary.cpp and Northrend/Nexus/Nexus/nexus_through_a_glass_darkly.cpp
 */

#include "ScriptMgr.h"
#include "Chat.h"
#include "GameObject.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSplineInit.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "QuestDef.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "WorldSession.h"

namespace DragonwrathTarecgosasRest
{
enum Quests
{
    QUEST_A_WRINKLE_IN_TIME                 = 29134,
    QUEST_ON_A_WING_AND_A_PRAYER            = 29193,
    QUEST_THROUGH_A_GLASS_DARKLY            = 29194,
    QUEST_ACTIONABLE_INTELLIGENCE           = 29225,
    QUEST_EMERGENCY_EXTRACTION              = 29240,
    QUEST_AT_ONE                            = 29269,
    QUEST_TIME_GROWS_SHORT                  = 29270,
    QUEST_ALIGNMENT                         = 29285,
    QUEST_HEART_OF_FLAME_ALLIANCE           = 29307,
    QUEST_HEART_OF_FLAME_HORDE              = 29308,
    QUEST_THE_STUFF_OF_LEGENDS_HORDE        = 29309,
    QUEST_THE_STUFF_OF_LEGENDS_ALLIANCE     = 29312
};

enum Creatures
{
    // Quest givers
    NPC_ANACHRONOS                          = 15192,
    NPC_KALECGOS_AMBER_LEDGE                = 53009,
    NPC_KALECGOS_AFTER_AMBUSH               = 53149,
    NPC_KALECGOS_COUNCIL                    = 53215,
    NPC_HALLEGOSA_HORDE                     = 53371,
    NPC_HALLEGOSA_ALLIANCE                  = 53466,

    // Directors of the private scenes
    NPC_VISION_CAMERA                       = 52605,
    NPC_TARECGOSA_INTRO                     = 52832,
    NPC_KALECGOS_AMBUSH                     = 53164,
    NPC_ESSENCE_EFFECT_VEHICLE              = 53182,
    NPC_KALECGOS_ALIGNMENT                  = 53227,

    // Actors
    NPC_PORTAL_BUNNY                        = 53059,
    NPC_TWILIGHT_BOMB_BUNNY                 = 53060,
    NPC_TARECGOSA_DRAGON                    = 53147,
    NPC_TWILIGHT_SPELLWEAVER                = 53159,
    NPC_TWILIGHT_WYRMKIN                    = 53160,
    NPC_BLUE_DRAGON_COUNCIL                 = 53242,
    NPC_ARYGOS                              = 53252,
    NPC_BLUE_DRAGON_CEREMONY                = 53394,
    NPC_KALECGOS_CEREMONY                   = 53392,
    NPC_DRAGON_DISC                         = 53241,
    NPC_TARECGOSA_AVATAR                    = 53766,

    // Kill credits which are not given by the creature itself
    CREDIT_FUTURE_WITNESSED                 = 52605,
    CREDIT_TIMELESS_EYE                     = 52832,
    CREDIT_ACCOMPANIED_KALECGOS             = 53047,
    CREDIT_BONDED_WITH_TARECGOSA            = 53182,
    CREDIT_ASCENSION_WITNESSED              = 53227,
    CREDIT_CEREMONY_WITNESSED               = 53715
};

enum GameObjects
{
    GO_AZEROTH                              = 208952
};

enum Spells
{
    // A Wrinkle in Time
    SPELL_VISION_SCREEN_EFFECT              = 97715,
    SPELL_AZEROTH_BLAZE                     = 97546,

    // Emergency Extraction
    SPELL_FADE_TO_BLACK                     = 100139,
    SPELL_TWILIGHT_PORTAL                   = 98109,
    SPELL_TWILIGHT_BEAM                     = 98138,
    SPELL_KALECGOS_BEAM_IMPACT              = 98173,
    SPELL_ARCANE_BOMB_ORB                   = 98196,
    SPELL_TARECGOSA_ATTACK                  = 98273,
    SPELL_BOMB_EXPLOSION                    = 98278,

    // At One
    SPELL_ESSENCE_OF_TARECGOSA              = 98439,

    // Alignment
    SPELL_TRANSFORM_TARECGOSA               = 98610,
    SPELL_ALIGNMENT_SKYBOX                  = 98599,
    SPELL_DRAGON_ESSENCE                    = 98437,
    SPELL_KALECGOS_CHANNEL                  = 98603,
    SPELL_TRANSFORM_KALECGOS                = 98612,

    // The Stuff of Legends
    SPELL_TARECGOSA_AVATAR_BEAM             = 99003,

    // Items
    SPELL_SMOULDERING                       = 101093,
    SPELL_WHISPER_TIMER_BRANCH              = 100786,
    SPELL_WHISPER_TIMER_RUNESTAFF           = 100874,
    SPELL_WHISPER_TIMER_DRAGONWRATH         = 101154,
    SPELL_MASTER_WHISPER_BRANCH             = 100785,
    SPELL_MASTER_WHISPER_RUNESTAFF          = 100873,
    SPELL_MASTER_WHISPER_DRAGONWRATH        = 101151
};

enum Texts
{
    // Anachronos
    TEXT_ANACHRONOS_LISTEN_WELL             = 51325,
    TEXT_ANACHRONOS_COUNTLESS_THREADS       = 51326,
    TEXT_ANACHRONOS_WARDENS_OF_TIME         = 51327,
    TEXT_ANACHRONOS_DISRUPTIONS             = 51328,
    TEXT_ANACHRONOS_RECENT_EVENT            = 51329,
    TEXT_ANACHRONOS_UNAVOIDABLE_OUTCOME     = 51330,
    TEXT_ANACHRONOS_AZEROTH_WILL_BURN       = 51331,
    TEXT_ANACHRONOS_DETAILS                 = 51332,
    TEXT_ANACHRONOS_MORTAL_DRUID            = 51333,
    TEXT_ANACHRONOS_MORTAL_MAGE             = 51334,
    TEXT_ANACHRONOS_MORTAL_PRIEST           = 51335,
    TEXT_ANACHRONOS_MORTAL_SHAMAN           = 51336,
    TEXT_ANACHRONOS_MORTAL_WARLOCK          = 51337,
    TEXT_ANACHRONOS_ARE_YOU_THE_MORTAL      = 51338,

    // Tarecgosa
    TEXT_TARECGOSA_WHAT_FOOLISHNESS         = 51459,
    TEXT_TARECGOSA_YOU_THERE                = 51460,
    TEXT_TARECGOSA_NO_PLACE_FOR_MORTALS     = 51461,
    TEXT_TARECGOSA_FLEE_AT_ONCE             = 51462,

    // Ambush
    TEXT_KALECGOS_TARECGOSA                 = 51663,
    TEXT_TWILIGHT_ASPECT_SELECTED           = 51689,
    TEXT_TWILIGHT_NO_PLACE_FOR_YOU          = 51690,
    TEXT_TWILIGHT_DISMISSED                 = 51691,

    // Alignment
    TEXT_ARYGOS_WE_GATHER                   = 51780,
    TEXT_KALECGOS_BROTHERS_SISTERS          = 51821,

    // The Stuff of Legends
    TEXT_HALLEGOSA_FOLLOW_ME                = 51884,
    TEXT_HALLEGOSA_STAND_UPON_DISC          = 51892,
    TEXT_KALECGOS_WELCOME_FRIEND            = 51897,
    TEXT_KALECGOS_CONGRATULATED             = 51898,
    TEXT_KALECGOS_PRAISE_ALONE              = 51899,
    TEXT_KALECGOS_WE_OWE_YOU                = 51900,
    TEXT_KALECGOS_PRESENT_STAFF             = 51901,
    TEXT_KALECGOS_PERMANENT_HOME            = 51924,
    TEXT_KALECGOS_COMFORT                   = 51961,
    TEXT_KALECGOS_WE_THANK_YOU              = 51962,
    TEXT_KALECGOS_LIVE_ON_FOREVER           = 51882
};

enum Sounds
{
    SOUND_ANACHRONOS_VISION_1               = 24822,
    SOUND_ANACHRONOS_VISION_2               = 24823,
    SOUND_ANACHRONOS_VISION_3               = 24824,
    SOUND_ANACHRONOS_VISION_4               = 24825,
    SOUND_ANACHRONOS_VISION_5               = 24826,
    SOUND_ANACHRONOS_VISION_6               = 24827,
    SOUND_ANACHRONOS_VISION_7               = 24829,
    SOUND_ANACHRONOS_VISION_8               = 24830,
    SOUND_ARYGOS_ECLIPSE_1                  = 24834,
    SOUND_KALECGOS_AMBUSH_1                 = 24860,
    SOUND_KALECGOS_AMBUSH_2                 = 24861,
    SOUND_KALECGOS_AMBUSH_3                 = 24862,
    SOUND_KALECGOS_AMBUSH_WRITHE            = 24864,
    SOUND_KALECGOS_ECLIPSE_1                = 24866,
    SOUND_TWILIGHT_AMBUSH_1                 = 24894,
    SOUND_TWILIGHT_AMBUSH_2                 = 24895,
    SOUND_TARECGOSA_AMBUSH_1                = 24976,
    SOUND_TARECGOSA_AMBUSH_2                = 24977,
    SOUND_TARECGOSA_INTRO_1                 = 24978,
    SOUND_TARECGOSA_INTRO_2                 = 24979,
    SOUND_TARECGOSA_INTRO_3                 = 24980,
    SOUND_TARECGOSA_INTRO_4                 = 24981,
    SOUND_TARECGOSA_WHISPER_A_1             = 25007,
    SOUND_TARECGOSA_WHISPER_A_11            = 25017,
    SOUND_TARECGOSA_WHISPER_B_1             = 25018,
    SOUND_TARECGOSA_WHISPER_B_8             = 25025
};

Position const AzerothGlobePosition         = { -8461.0f, -4231.0f, -209.0f, 4.3f };
Position const TarecgosaIntroFlightStart    = { 3872.0f, 6652.0f, 218.0f, 5.40f };
Position const TarecgosaIntroLanding        = { 3920.0f, 6595.0f, 168.9f, 5.74f };

// The council of the blue dragonflight gathers in a circle around this point
Position const CouncilCenter                = { 3690.0f, 7280.0f, 214.5f, 0.0f };

Position const AmbushPortalPositions[] =
{
    { 3978.0f, 6777.0f, 158.0f, 5.50f },
    { 4002.0f, 6777.0f, 161.0f, 3.93f },
    { 4002.0f, 6753.0f, 160.0f, 2.36f },
    { 3978.0f, 6753.0f, 156.5f, 0.79f }
};

// ------------------------------------------------------------------------------------------------------------
// Scenes which are only visible for a single player. The scene is owned by its director, a private summon which
// starts the scene as soon as the player is close and cancels it when the player leaves, dies or drops the quest.
// ------------------------------------------------------------------------------------------------------------
struct dragonwrath_private_scene : public ScriptedAI
{
    dragonwrath_private_scene(Creature* creature, uint32 questId, float maxDistance) : ScriptedAI(creature), _summons(creature), _questId(questId),
        _maxDistance(maxDistance), _waitTime(0), _started(false), _finished(false)
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*target*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_finished)
            return;

        Player* player = GetSceneOwner();
        if (!player || !player->IsAlive() || player->GetQuestStatus(_questId) != QUEST_STATUS_INCOMPLETE)
        {
            EndScene();
            return;
        }

        bool const inRange = me->GetHomePosition().GetExactDist(player) <= _maxDistance;
        if (!_started)
        {
            // The player might still be on the way, teleports are not processed immediately
            if (inRange && !player->IsBeingTeleported())
            {
                _started = true;
                StartScene(player);
            }
            else if ((_waitTime += diff) >= 20 * IN_MILLISECONDS)
                EndScene();
            return;
        }

        if (!inRange)
        {
            EndScene();
            return;
        }

        _scheduler.Update(diff);
    }

protected:
    virtual void StartScene(Player* player) = 0;
    virtual void CleanUp(Player* /*player*/) { }

    Player* GetSceneOwner() const
    {
        return ObjectAccessor::GetPlayer(*me, me->GetPrivateObjectOwner());
    }

    // The action is executed the given time after the scene has started
    template <typename Action>
    void At(Milliseconds time, Action&& action)
    {
        _scheduler.Schedule(time, [this, action = std::forward<Action>(action)](TaskContext /*context*/)
        {
            if (Player* player = GetSceneOwner())
                action(player);
        });
    }

    // Must be the last step of a scene, the changed quest status usually also changes the phase of the player
    void CompleteScene(Player* player, uint32 credit)
    {
        player->KilledMonsterCredit(credit);
        EndScene();
    }

    void EndScene()
    {
        _finished = true;
        _scheduler.CancelAll();
        if (Player* player = GetSceneOwner())
            CleanUp(player);
        _summons.DespawnAll();
        me->DespawnOrUnsummon(1ms);
    }

    // Only the owner of the scene is able to hear the text
    void Speak(Unit* speaker, Player* player, uint32 textId, uint32 soundId = 0) const
    {
        if (!speaker)
            return;

        if (BroadcastText const* text = sObjectMgr->GetBroadcastText(textId))
        {
            LocaleConstant const locale = player->GetSession()->GetSessionDbLocaleIndex();
            WorldPacket data;
            ChatHandler::BuildChatPacket(data, CHAT_MSG_MONSTER_SAY, LANG_UNIVERSAL, speaker, player, text->GetText(locale, speaker->getGender()), 0, "", locale);
            player->SendDirectMessage(&data);

            if (!soundId)
                soundId = text->SoundEntriesID;
        }

        if (soundId)
            speaker->PlayDirectSound(soundId, player);
    }

    Creature* SummonActor(uint32 entry, Position const& position, bool flying = false)
    {
        Creature* actor = me->SummonCreature(entry, position, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, me->GetPrivateObjectOwner());
        if (!actor)
            return nullptr;

        actor->SetReactState(REACT_PASSIVE);
        actor->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        if (flying)
        {
            actor->SetCanFly(true);
            actor->SetDisableGravity(true);
        }

        return actor;
    }

    Creature* GetActor(ObjectGuid guid) const
    {
        return ObjectAccessor::GetCreature(*me, guid);
    }

    // Returns a point on the ground
    Position GetGroundPosition(float x, float y, float z, float orientation) const
    {
        me->UpdateGroundPositionZ(x, y, z);
        return { x, y, z, orientation };
    }

    SummonList _summons;
    TaskScheduler _scheduler;

private:
    uint32 _questId;
    float _maxDistance;
    uint32 _waitTime;
    bool _started;
    bool _finished;
};

// 52605 - Anachronos Vision Camera Bunny. A Wrinkle in Time
struct npc_dragonwrath_vision_of_the_future : public dragonwrath_private_scene
{
    npc_dragonwrath_vision_of_the_future(Creature* creature) : dragonwrath_private_scene(creature, QUEST_A_WRINKLE_IN_TIME, 40.0f) { }

    void StartScene(Player* player) override
    {
        // The spell itself is restricted to an area which does not exist here
        me->AddAura(SPELL_VISION_SCREEN_EFFECT, player);
        if (GameObject* azeroth = me->SummonGameObject(GO_AZEROTH, AzerothGlobePosition, QuaternionData(), 0))
        {
            azeroth->SetPrivateObjectOwner(player->GetGUID());
            azeroth->UpdateObjectVisibility();
            _azerothGUID = azeroth->GetGUID();
        }

        Line(2s,  TEXT_ANACHRONOS_LISTEN_WELL,          SOUND_ANACHRONOS_VISION_1);
        Line(6s,  TEXT_ANACHRONOS_COUNTLESS_THREADS,    SOUND_ANACHRONOS_VISION_2);
        Line(12s, TEXT_ANACHRONOS_WARDENS_OF_TIME,      SOUND_ANACHRONOS_VISION_3);
        Line(20s, TEXT_ANACHRONOS_DISRUPTIONS,          SOUND_ANACHRONOS_VISION_4);
        Line(27s, TEXT_ANACHRONOS_RECENT_EVENT,         SOUND_ANACHRONOS_VISION_5);
        Line(35s, TEXT_ANACHRONOS_UNAVOIDABLE_OUTCOME,  SOUND_ANACHRONOS_VISION_6);
        Line(39s, TEXT_ANACHRONOS_AZEROTH_WILL_BURN,    SOUND_ANACHRONOS_VISION_7);
        At(39s, [this](Player* /*player*/) { DoCastSelf(SPELL_AZEROTH_BLAZE, true); });
        Line(45s, TEXT_ANACHRONOS_DETAILS,              SOUND_ANACHRONOS_VISION_8);

        uint32 classText = 0;
        switch (player->getClass())
        {
            case CLASS_DRUID:
                classText = TEXT_ANACHRONOS_MORTAL_DRUID;
                break;
            case CLASS_MAGE:
                classText = TEXT_ANACHRONOS_MORTAL_MAGE;
                break;
            case CLASS_PRIEST:
                classText = TEXT_ANACHRONOS_MORTAL_PRIEST;
                break;
            case CLASS_SHAMAN:
                classText = TEXT_ANACHRONOS_MORTAL_SHAMAN;
                break;
            case CLASS_WARLOCK:
                classText = TEXT_ANACHRONOS_MORTAL_WARLOCK;
                break;
            default:
                break;
        }

        if (classText)
            Line(52s, classText, 0);
        Line(58s, TEXT_ANACHRONOS_ARE_YOU_THE_MORTAL, 0);
        At(63s, [this](Player* player) { CompleteScene(player, CREDIT_FUTURE_WITNESSED); });
    }

    void CleanUp(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_VISION_SCREEN_EFFECT);
        if (GameObject* azeroth = ObjectAccessor::GetGameObject(*me, _azerothGUID))
            azeroth->Delete();
    }

private:
    void Line(Milliseconds time, uint32 textId, uint32 soundId)
    {
        At(time, [this, textId, soundId](Player* player)
        {
            // The words are spoken by the quest giver himself
            Speak(me->FindNearestCreature(NPC_ANACHRONOS, 60.0f), player, textId, soundId);
        });
    }

    ObjectGuid _azerothGUID;
};

// 52833 - Tarecgosa Intro Camera Bunny. Waits in Coldarra for the players who carry the Timeless Eye
struct npc_dragonwrath_coldarra_watcher : public ScriptedAI
{
    npc_dragonwrath_coldarra_watcher(Creature* creature) : ScriptedAI(creature), _checkTimer(1000)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 45.0f);
        for (Player* player : players)
        {
            if (!player->IsAlive() || player->IsBeingTeleported() || player->GetQuestStatus(QUEST_ON_A_WING_AND_A_PRAYER) != QUEST_STATUS_INCOMPLETE)
                continue;

            ObjectGuid& sceneGUID = _scenes[player->GetGUID()];
            if (ObjectAccessor::GetCreature(*me, sceneGUID))
                continue;

            if (Creature* tarecgosa = me->SummonCreature(NPC_TARECGOSA_INTRO, TarecgosaIntroFlightStart, TEMPSUMMON_TIMED_DESPAWN, 2 * MINUTE * IN_MILLISECONDS, 0, player->GetGUID()))
                sceneGUID = tarecgosa->GetGUID();
        }
    }

private:
    uint32 _checkTimer;
    std::unordered_map<ObjectGuid, ObjectGuid> _scenes;
};

// 52832 - Tarecgosa. On a Wing and a Prayer
struct npc_dragonwrath_tarecgosa_intro : public dragonwrath_private_scene
{
    npc_dragonwrath_tarecgosa_intro(Creature* creature) : dragonwrath_private_scene(creature, QUEST_ON_A_WING_AND_A_PRAYER, 160.0f) { }

    void StartScene(Player* /*player*/) override
    {
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->GetMotionMaster()->MovePoint(0, { TarecgosaIntroLanding.GetPositionX(), TarecgosaIntroLanding.GetPositionY(), TarecgosaIntroLanding.GetPositionZ() + 5.0f }, false, 18.0f);

        At(1s, [this](Player* player) { Speak(me, player, TEXT_TARECGOSA_WHAT_FOOLISHNESS, SOUND_TARECGOSA_INTRO_1); });
        At(5s, [this](Player* /*player*/)
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveLand(0, TarecgosaIntroLanding, 4.0f);
        });
        At(7s, [this](Player* player)
        {
            me->SetCanFly(false);
            me->SetDisableGravity(false);
            me->SetFacingToObject(player);
            Speak(me, player, TEXT_TARECGOSA_YOU_THERE, SOUND_TARECGOSA_INTRO_2);
        });
        At(12s, [this](Player* player) { Speak(me, player, TEXT_TARECGOSA_NO_PLACE_FOR_MORTALS, SOUND_TARECGOSA_INTRO_3); });
        At(17s, [this](Player* player) { Speak(me, player, TEXT_TARECGOSA_FLEE_AT_ONCE, SOUND_TARECGOSA_INTRO_4); });
        // Afterwards the quest giver, who stands at the same position, becomes visible
        At(21s, [this](Player* /*player*/) { me->SetFacingTo(TarecgosaIntroLanding.GetOrientation()); });
        At(22s, [this](Player* player) { CompleteScene(player, CREDIT_TIMELESS_EYE); });
    }
};

// 53164 - Kalecgos. Emergency Extraction
struct npc_dragonwrath_ambush : public dragonwrath_private_scene
{
    npc_dragonwrath_ambush(Creature* creature) : dragonwrath_private_scene(creature, QUEST_EMERGENCY_EXTRACTION, 60.0f) { }

    void StartScene(Player* player) override
    {
        me->SetFacingToObject(player);
        me->PlayDirectSound(SOUND_KALECGOS_AMBUSH_1, player);

        At(4s, [this](Player* /*player*/)
        {
            for (Position const& portal : AmbushPortalPositions)
                if (Creature* bunny = SummonActor(NPC_PORTAL_BUNNY, GetGroundPosition(portal.GetPositionX(), portal.GetPositionY(), portal.GetPositionZ(), portal.GetOrientation())))
                {
                    _portalGUIDs.push_back(bunny->GetGUID());
                    bunny->CastSpell(bunny, SPELL_TWILIGHT_PORTAL, true);
                }
        });

        At(6s, [this](Player* player)
        {
            me->PlayDirectSound(SOUND_KALECGOS_AMBUSH_2, player);
            for (uint8 i = 0; i < std::size(AmbushPortalPositions); ++i)
            {
                Position const& portal = AmbushPortalPositions[i];
                // The commander of the ambush is the first wyrmkin
                uint32 const entry = i == 0 ? NPC_TWILIGHT_WYRMKIN : NPC_TWILIGHT_SPELLWEAVER;
                Position const start = GetGroundPosition(portal.GetPositionX(), portal.GetPositionY(), portal.GetPositionZ(), portal.GetOrientation());
                if (Creature* attacker = SummonActor(entry, start))
                {
                    _attackerGUIDs.push_back(attacker->GetGUID());
                    float const x = (portal.GetPositionX() + me->GetPositionX()) / 2.0f;
                    float const y = (portal.GetPositionY() + me->GetPositionY()) / 2.0f;
                    attacker->GetMotionMaster()->MovePoint(0, GetGroundPosition(x, y, me->GetPositionZ(), portal.GetOrientation()), false);
                }
            }
        });

        At(10s, [this](Player* player)
        {
            for (size_t i = 0; i < _attackerGUIDs.size(); ++i)
            {
                Creature* attacker = GetActor(_attackerGUIDs[i]);
                if (!attacker)
                    continue;

                attacker->SetFacingToObject(me);
                if (i != 0)
                    attacker->CastSpell(me, SPELL_TWILIGHT_BEAM, true);
            }

            DoCastSelf(SPELL_KALECGOS_BEAM_IMPACT, true);
            me->SetStandState(UNIT_STAND_STATE_KNEEL);
            me->PlayDirectSound(SOUND_KALECGOS_AMBUSH_WRITHE, player);
        });

        At(13s, [this](Player* player) { Speak(GetCommander(), player, TEXT_TWILIGHT_ASPECT_SELECTED, SOUND_TWILIGHT_AMBUSH_1); });
        At(19s, [this](Player* player) { Speak(GetCommander(), player, TEXT_TWILIGHT_NO_PLACE_FOR_YOU, SOUND_TWILIGHT_AMBUSH_2); });
        At(23s, [this](Player* player)
        {
            Speak(GetCommander(), player, TEXT_TWILIGHT_DISMISSED);
            if (Creature* commander = GetCommander())
            {
                Position position = commander->GetPosition();
                position.m_positionZ += 6.0f;
                if (Creature* bomb = SummonActor(NPC_TWILIGHT_BOMB_BUNNY, position, true))
                {
                    _bombGUID = bomb->GetGUID();
                    bomb->CastSpell(bomb, SPELL_ARCANE_BOMB_ORB, true);
                }
            }
        });

        At(25s, [this](Player* player)
        {
            Creature* commander = GetCommander();
            if (!commander)
                return;

            Position start = commander->GetPosition();
            start.m_positionX -= 50.0f;
            start.m_positionY += 40.0f;
            start.m_positionZ += 35.0f;
            start.SetOrientation(start.GetAngle(commander));
            if (Creature* tarecgosa = SummonActor(NPC_TARECGOSA_DRAGON, start, true))
            {
                _tarecgosaGUID = tarecgosa->GetGUID();
                tarecgosa->PlayDirectSound(SOUND_TARECGOSA_AMBUSH_1, player);
                Position target = commander->GetPosition();
                target.m_positionZ += 4.0f;
                tarecgosa->GetMotionMaster()->MovePoint(0, target, false, 24.0f);
            }
        });

        At(28500ms, [this](Player* player)
        {
            if (Creature* tarecgosa = GetActor(_tarecgosaGUID))
            {
                tarecgosa->CastSpell(tarecgosa, SPELL_TARECGOSA_ATTACK, true);
                tarecgosa->PlayDirectSound(SOUND_TARECGOSA_AMBUSH_2, player);
            }

            if (Creature* bomb = GetActor(_bombGUID))
            {
                bomb->RemoveAurasDueToSpell(SPELL_ARCANE_BOMB_ORB);
                bomb->CastSpell(bomb, SPELL_BOMB_EXPLOSION, true);
            }

            me->RemoveAurasDueToSpell(SPELL_TWILIGHT_BEAM);
            me->RemoveAurasDueToSpell(SPELL_KALECGOS_BEAM_IMPACT);
            for (ObjectGuid const& guid : _attackerGUIDs)
            {
                Creature* attacker = GetActor(guid);
                if (!attacker)
                    continue;

                // The commander dies in the explosion, the survivors flee through the portals
                if (attacker->GetEntry() == NPC_TWILIGHT_WYRMKIN)
                    attacker->KillSelf();
                else
                {
                    Position const portal = attacker->GetHomePosition();
                    attacker->SetWalk(false);
                    attacker->GetMotionMaster()->MovePoint(0, portal, false);
                    attacker->DespawnOrUnsummon(Milliseconds(uint32(attacker->GetExactDist(portal) / attacker->GetSpeed(MOVE_RUN) * 1000.0f)));
                }
            }
        });

        At(30s, [this](Player* player)
        {
            me->SetStandState(UNIT_STAND_STATE_STAND);
            if (Creature* tarecgosa = GetActor(_tarecgosaGUID))
            {
                tarecgosa->GetMotionMaster()->Clear();
                tarecgosa->SetCanFly(false);
                tarecgosa->SetDisableGravity(false);
                tarecgosa->GetMotionMaster()->MoveFall();
                me->SetFacingToObject(tarecgosa);
            }
            Speak(me, player, TEXT_KALECGOS_TARECGOSA, SOUND_KALECGOS_AMBUSH_3);
        });

        At(31500ms, [this](Player* /*player*/)
        {
            for (ObjectGuid const& guid : _portalGUIDs)
                if (Creature* bunny = GetActor(guid))
                    bunny->DespawnOrUnsummon();
            if (Creature* tarecgosa = GetActor(_tarecgosaGUID))
                tarecgosa->SetStandState(UNIT_STAND_STATE_DEAD);
        });

        At(38s, [this](Player* player) { CompleteScene(player, CREDIT_ACCOMPANIED_KALECGOS); });
    }

private:
    Creature* GetCommander() const
    {
        return _attackerGUIDs.empty() ? nullptr : GetActor(_attackerGUIDs.front());
    }

    GuidVector _attackerGUIDs;
    GuidVector _portalGUIDs;
    ObjectGuid _tarecgosaGUID;
    ObjectGuid _bombGUID;
};

// 53182 - Effect Vehicle. At One
struct npc_dragonwrath_at_one : public dragonwrath_private_scene
{
    npc_dragonwrath_at_one(Creature* creature) : dragonwrath_private_scene(creature, QUEST_AT_ONE, 50.0f) { }

    void StartScene(Player* player) override
    {
        me->SetFacingToObject(player);
        At(1s, [this](Player* /*player*/) { DoCastSelf(SPELL_ESSENCE_OF_TARECGOSA, true); });
        At(13s, [this](Player* player) { CompleteScene(player, CREDIT_BONDED_WITH_TARECGOSA); });
    }
};

// 53227 - Kalecgos. Alignment
struct npc_dragonwrath_alignment : public dragonwrath_private_scene
{
    npc_dragonwrath_alignment(Creature* creature) : dragonwrath_private_scene(creature, QUEST_ALIGNMENT, 70.0f) { }

    void StartScene(Player* player) override
    {
        // The player takes the place of Tarecgosa. The duration is limited so that nobody can get stuck in her shape
        for (uint32 spellId : { SPELL_TRANSFORM_TARECGOSA, SPELL_ALIGNMENT_SKYBOX })
        {
            player->CastSpell(player, spellId, true);
            if (Aura* aura = player->GetAura(spellId))
            {
                aura->SetMaxDuration(4 * MINUTE * IN_MILLISECONDS);
                aura->SetDuration(4 * MINUTE * IN_MILLISECONDS);
            }
        }

        me->SetFacingToObject(player);
        if (Creature* arygos = SummonActor(NPC_ARYGOS, GetCouncilPosition(0.0f, 20.0f)))
            _arygosGUID = arygos->GetGUID();
        for (uint8 i = 0; i < 4; ++i)
            if (Creature* dragon = SummonActor(NPC_BLUE_DRAGON_COUNCIL, GetCouncilPosition(float(M_PI) * (0.35f + 0.2f * (i % 2)) * (i < 2 ? 1.0f : -1.0f), 20.0f)))
                _dragonGUIDs.push_back(dragon->GetGUID());

        // Arygos is the first one to speak. The voice of the last line does not exist
        Milliseconds time = 4s;
        static constexpr Milliseconds ArygosDurations[] = { 5s, 5s, 5s, 5s, 4s, 6s, 6s, 5s, 8s, 5s, 10s, 4s };
        for (uint32 i = 0; i < std::size(ArygosDurations); ++i)
        {
            At(time, [this, i](Player* player)
            {
                Speak(GetActor(_arygosGUID), player, TEXT_ARYGOS_WE_GATHER + i, i < 11 ? SOUND_ARYGOS_ECLIPSE_1 + i : 0);
            });
            time += ArygosDurations[i];
        }

        time += 2s;
        static constexpr Milliseconds KalecgosDurations[] = { 5s, 4s, 6s, 4s, 5s, 7s, 9s, 7s };
        for (uint32 i = 0; i < std::size(KalecgosDurations); ++i)
        {
            At(time, [this, i](Player* player)
            {
                Speak(me, player, TEXT_KALECGOS_BROTHERS_SISTERS + i, SOUND_KALECGOS_ECLIPSE_1 + i);
            });
            time += KalecgosDurations[i];
        }

        // The members of the flight cast their votes one after another
        for (uint32 i = 0; i < 4; ++i)
        {
            At(time, [this, i](Player* /*player*/)
            {
                if (i < _dragonGUIDs.size())
                    if (Creature* dragon = GetActor(_dragonGUIDs[i]))
                        dragon->CastSpell(dragon, SPELL_DRAGON_ESSENCE, true);
            });
            time += 1500ms;
        }

        At(time, [this](Player* /*player*/) { DoCastSelf(SPELL_KALECGOS_CHANNEL, true); });
        At(time + 5s, [this](Player* /*player*/)
        {
            me->InterruptNonMeleeSpells(true);
            me->RemoveAurasDueToSpell(SPELL_KALECGOS_CHANNEL);
            DoCastSelf(SPELL_TRANSFORM_KALECGOS, true);
        });
        At(time + 8s, [this](Player* /*player*/)
        {
            if (Creature* arygos = GetActor(_arygosGUID))
            {
                arygos->SetCanFly(true);
                arygos->SetDisableGravity(true);
                Position position = arygos->GetPosition();
                position.m_positionZ += 10.0f;
                arygos->GetMotionMaster()->MoveTakeoff(0, position, 7.0f);
            }
        });
        // He is still on the way when the scene ends
        At(time + 9500ms, [this](Player* /*player*/)
        {
            if (Creature* arygos = GetActor(_arygosGUID))
                arygos->GetMotionMaster()->MovePoint(0, { arygos->GetPositionX() + 53.0f, arygos->GetPositionY() - 119.0f, arygos->GetPositionZ() + 50.0f }, false, 22.0f);
        });
        At(time + 15s, [this](Player* player) { CompleteScene(player, CREDIT_ASCENSION_WITNESSED); });
    }

    void CleanUp(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_TRANSFORM_TARECGOSA);
        player->RemoveAurasDueToSpell(SPELL_ALIGNMENT_SKYBOX);
    }

private:
    Position GetCouncilPosition(float angle, float distance) const
    {
        return GetGroundPosition(CouncilCenter.GetPositionX() + distance * std::cos(angle), CouncilCenter.GetPositionY() + distance * std::sin(angle),
            CouncilCenter.GetPositionZ() + 3.0f, Position::NormalizeOrientation(angle + float(M_PI)));
    }

    ObjectGuid _arygosGUID;
    GuidVector _dragonGUIDs;
};

struct SceneInfo
{
    uint32 QuestGiver;
    uint32 Quest;
    uint32 Director;
    Position DirectorPosition;
    // The player is being teleported to the scene if this is set
    Position PlayerPosition;
};

SceneInfo const Scenes[] =
{
    { NPC_ANACHRONOS,            QUEST_A_WRINKLE_IN_TIME,    NPC_VISION_CAMERA,          AzerothGlobePosition,                   { } },
    { NPC_KALECGOS_AMBER_LEDGE,  QUEST_EMERGENCY_EXTRACTION, NPC_KALECGOS_AMBUSH,        { 3990.0f, 6765.0f, 158.7f, 0.80f },    { 3997.0f, 6772.0f, 160.3f, 3.93f } },
    { NPC_KALECGOS_AFTER_AMBUSH, QUEST_AT_ONE,               NPC_ESSENCE_EFFECT_VEHICLE, { 3990.0f, 6765.0f, 158.7f, 2.18f },    { } },
    { NPC_KALECGOS_COUNCIL,      QUEST_ALIGNMENT,            NPC_KALECGOS_ALIGNMENT,     { 3690.0f, 7280.0f, 214.5f, 3.14f },    { 3674.0f, 7280.0f, 218.2f, 0.0f } }
};

// 15192 - Anachronos
// 53009, 53149, 53215 - Kalecgos
struct npc_dragonwrath_quest_giver : public ScriptedAI
{
    npc_dragonwrath_quest_giver(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        for (SceneInfo const& scene : Scenes)
        {
            // The option is only offered to players on the quest
            if (scene.QuestGiver != me->GetEntry() || player->GetQuestStatus(scene.Quest) != QUEST_STATUS_INCOMPLETE)
                continue;

            CloseGossipMenuFor(player);
            if (ObjectAccessor::GetCreature(*me, _scenes[player->GetGUID()]))
                return true;

            if (Creature* director = me->SummonCreature(scene.Director, scene.DirectorPosition, TEMPSUMMON_TIMED_DESPAWN, 5 * MINUTE * IN_MILLISECONDS, 0, player->GetGUID()))
            {
                _scenes[player->GetGUID()] = director->GetGUID();
                if (scene.PlayerPosition.IsPositionValid() && scene.PlayerPosition.GetPositionX() != 0.0f)
                {
                    player->CastSpell(player, SPELL_FADE_TO_BLACK, true);
                    player->NearTeleportTo(scene.PlayerPosition);
                }
            }
            return true;
        }

        return false;
    }

private:
    std::unordered_map<ObjectGuid, ObjectGuid> _scenes;
};

struct CeremonyFlight
{
    Position Destination;
    // Turns the direction from which the dragon arrives, there are buildings and trees on the straight way. In degrees
    float ApproachAngle;

    // The dragons use the same route when they leave
    Position GetPointOnRoute(float progress) const
    {
        float const angle = Destination.GetOrientation() + float(M_PI) + ApproachAngle * float(M_PI) / 180.0f;
        return { Destination.GetPositionX() + 75.0f * progress * std::cos(angle), Destination.GetPositionY() + 75.0f * progress * std::sin(angle), Destination.GetPositionZ() + 56.0f * progress };
    }
};

struct CeremonyInfo
{
    uint32 Entry;
    uint32 Quest;
    Position DiscPosition;
    CeremonyFlight Kalecgos;
    std::array<CeremonyFlight, 4> Dragons;
};

CeremonyInfo const Ceremonies[] =
{
    {
        NPC_HALLEGOSA_ALLIANCE, QUEST_THE_STUFF_OF_LEGENDS_ALLIANCE, { -8652.0f, 752.0f, 97.1f, 5.66f }, { { -8638.0f, 742.0f, 117.0f, 2.52f }, 45.0f },
        { {
            { { -8628.1f, 753.8f, 117.1f, 3.22f }, 0.0f }, { { -8636.6f, 770.4f, 117.1f, 4.02f }, 0.0f },
            { { -8646.1f, 728.7f, 129.1f, 1.82f }, 0.0f }, { { -8675.5f, 747.0f, 129.1f, 0.22f }, 0.0f }
        } }
    },
    {
        NPC_HALLEGOSA_HORDE, QUEST_THE_STUFF_OF_LEGENDS_HORDE, { 1596.0f, -4362.0f, 21.2f, 2.43f }, { { 1582.0f, -4350.0f, 36.0f, 5.57f }, 90.0f },
        { {
            { { 1572.0f, -4361.7f, 41.2f, 6.27f }, 45.0f }, { { 1579.1f, -4379.0f, 41.2f, 0.79f }, 0.0f },
            { { 1592.2f, -4338.3f, 41.2f, 4.87f }, -45.0f }, { { 1610.4f, -4342.8f, 47.2f, 4.07f }, 30.0f }
        } }
    }
};

// 53371, 53466 - Hallegosa
// The ceremony is public, all players nearby are able to watch it
struct npc_dragonwrath_hallegosa : public ScriptedAI
{
    npc_dragonwrath_hallegosa(Creature* creature) : ScriptedAI(creature), _summons(creature), _running(false) { }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CeremonyInfo const* ceremony = GetCeremony();
        if (!ceremony || player->GetQuestStatus(ceremony->Quest) != QUEST_STATUS_INCOMPLETE)
            return false;

        CloseGossipMenuFor(player);
        if (!_running)
            StartCeremony(player, *ceremony);
        return true;
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    CeremonyInfo const* GetCeremony() const
    {
        for (CeremonyInfo const& ceremony : Ceremonies)
            if (ceremony.Entry == me->GetEntry())
                return &ceremony;
        return nullptr;
    }

    template <typename Action>
    void At(Milliseconds time, Action&& action)
    {
        _scheduler.Schedule(time, [action = std::forward<Action>(action)](TaskContext /*context*/) { action(); });
    }

    // Returns the time which is needed for the way
    Milliseconds WalkTo(Position const& position)
    {
        me->SetWalk(true);
        me->GetMotionMaster()->MovePoint(0, position);
        return Milliseconds(uint32(me->GetExactDist2d(position) / me->GetSpeed(MOVE_WALK) * 1000.0f)) + 1s;
    }

    void Speak(ObjectGuid speakerGUID, uint32 textId)
    {
        Creature* speaker = ObjectAccessor::GetCreature(*me, speakerGUID);
        BroadcastText const* text = sObjectMgr->GetBroadcastText(textId);
        if (!speaker || !text)
            return;

        speaker->Say(textId, ObjectAccessor::GetPlayer(*me, _playerGUID));
        if (text->SoundEntriesID)
            speaker->PlayDirectSound(text->SoundEntriesID);
    }

    Creature* SummonDragon(uint32 entry, CeremonyFlight const& flight)
    {
        Position const& destination = flight.Destination;
        Position start = flight.GetPointOnRoute(1.0f);
        start.SetOrientation(start.GetAngle(destination));

        Creature* dragon = me->SummonCreature(entry, start, TEMPSUMMON_MANUAL_DESPAWN);
        if (!dragon)
            return nullptr;

        dragon->SetReactState(REACT_PASSIVE);
        dragon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        dragon->SetCanFly(true);
        dragon->SetDisableGravity(true);
        _exits[dragon->GetGUID()] = flight.GetPointOnRoute(2.0f);

        // The dragons turn towards the disc when they arrive
        Movement::MoveSplineInit init(dragon);
        init.MoveTo(destination.GetPositionX(), destination.GetPositionY(), destination.GetPositionZ(), false);
        init.SetFly();
        init.SetVelocity(18.0f);
        init.SetFacing(destination.GetOrientation());
        dragon->GetMotionMaster()->LaunchMoveSpline(std::move(init));
        return dragon;
    }

    void StartCeremony(Player* player, CeremonyInfo const& ceremony)
    {
        _running = true;
        _playerGUID = player->GetGUID();
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        Speak(me->GetGUID(), TEXT_HALLEGOSA_FOLLOW_ME);

        Position const disc = ceremony.DiscPosition;
        Position const kalecgosPosition = ceremony.Kalecgos.Destination;

        // Stops a few yards in front of the disc
        Position side = disc;
        side.m_positionX += 4.0f * std::cos(disc.GetOrientation() - float(M_PI_2));
        side.m_positionY += 4.0f * std::sin(disc.GetOrientation() - float(M_PI_2));
        me->UpdateGroundPositionZ(side.m_positionX, side.m_positionY, side.m_positionZ);
        Milliseconds const arrival = WalkTo(side);
        At(arrival, [this, disc]()
        {
            Speak(me->GetGUID(), TEXT_HALLEGOSA_STAND_UPON_DISC);
            me->SetFacingTo(disc.GetOrientation());
            me->SummonCreature(NPC_DRAGON_DISC, disc, TEMPSUMMON_MANUAL_DESPAWN);
        });
        At(arrival + 2s, [this, &ceremony]()
        {
            for (CeremonyFlight const& flight : ceremony.Dragons)
                SummonDragon(NPC_BLUE_DRAGON_CEREMONY, flight);
        });
        At(arrival + 5s, [this, &ceremony]()
        {
            if (Creature* kalecgos = SummonDragon(NPC_KALECGOS_CEREMONY, ceremony.Kalecgos))
                _kalecgosGUID = kalecgos->GetGUID();
        });

        Milliseconds const speech = arrival + 11s;
        At(speech, [this]()        { Speak(_kalecgosGUID, TEXT_KALECGOS_WELCOME_FRIEND); });
        At(speech + 5s, [this]()   { Speak(_kalecgosGUID, TEXT_KALECGOS_CONGRATULATED); });
        At(speech + 11s, [this]()  { Speak(_kalecgosGUID, TEXT_KALECGOS_PRAISE_ALONE); });
        At(speech + 15s, [this]()  { Speak(_kalecgosGUID, TEXT_KALECGOS_WE_OWE_YOU); });
        At(speech + 22s, [this]()  { Speak(_kalecgosGUID, TEXT_KALECGOS_PRESENT_STAFF); });
        At(speech + 28s, [this, disc, kalecgosPosition]()
        {
            // Tarecgosa appears above the disc
            Position position = disc;
            position.m_positionZ += 9.0f;
            position.SetOrientation(position.GetAngle(kalecgosPosition));
            Creature* tarecgosa = me->SummonCreature(NPC_TARECGOSA_AVATAR, position, TEMPSUMMON_MANUAL_DESPAWN);
            Creature* kalecgos = ObjectAccessor::GetCreature(*me, _kalecgosGUID);
            if (!tarecgosa || !kalecgos)
                return;

            tarecgosa->SetReactState(REACT_PASSIVE);
            tarecgosa->SetCanFly(true);
            tarecgosa->SetDisableGravity(true);
            kalecgos->CastSpell(tarecgosa, SPELL_TARECGOSA_AVATAR_BEAM, true);
        });
        At(speech + 31s, [this]()  { Speak(_kalecgosGUID, TEXT_KALECGOS_PERMANENT_HOME); });
        At(speech + 41s, [this]()  { Speak(_kalecgosGUID, TEXT_KALECGOS_COMFORT); });
        At(speech + 47s, [this]()
        {
            Speak(_kalecgosGUID, TEXT_KALECGOS_WE_THANK_YOU);
            _summons.DespawnEntry(NPC_TARECGOSA_AVATAR);
        });
        At(speech + 52s, [this]()  { Speak(_kalecgosGUID, TEXT_KALECGOS_LIVE_ON_FOREVER); });
        At(speech + 57s, [this, questId = ceremony.Quest]()
        {
            std::vector<Player*> players;
            me->GetPlayerListInGrid(players, 99.0f);
            for (Player* player : players)
                if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
                    player->KilledMonsterCredit(CREDIT_CEREMONY_WITNESSED);

            _summons.DespawnEntry(NPC_DRAGON_DISC);
            for (auto const& [guid, exit] : _exits)
                if (Creature* dragon = ObjectAccessor::GetCreature(*me, guid))
                    dragon->GetMotionMaster()->MovePoint(0, exit, false, 20.0f);
            _exits.clear();

            // The dragons are out of sight before they are removed
            At(7s, [this]() { _summons.DespawnAll(); });
            At(std::max<Milliseconds>(WalkTo(me->GetHomePosition()), 7500ms), [this]()
            {
                me->SetFacingTo(me->GetHomePosition().GetOrientation());
                me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                _running = false;
            });
        });
    }

    SummonList _summons;
    TaskScheduler _scheduler;
    std::unordered_map<ObjectGuid, Position> _exits;
    ObjectGuid _playerGUID;
    ObjectGuid _kalecgosGUID;
    bool _running;
};

// The phases of Coldarra, the Nexus and the capital cities depend on the progress of the quest line. They are otherwise only
// updated when a quest is rewarded or when the player enters another area
class player_dragonwrath_phases : public PlayerScript
{
public:
    player_dragonwrath_phases() : PlayerScript("player_dragonwrath_phases") { }

    void OnQuestStatusChange(Player* player, uint32 questId) override
    {
        switch (questId)
        {
            case QUEST_ON_A_WING_AND_A_PRAYER:
            case QUEST_THROUGH_A_GLASS_DARKLY:
            case QUEST_ACTIONABLE_INTELLIGENCE:
            case QUEST_EMERGENCY_EXTRACTION:
            case QUEST_AT_ONE:
            case QUEST_TIME_GROWS_SHORT:
            case QUEST_ALIGNMENT:
            case QUEST_HEART_OF_FLAME_ALLIANCE:
            case QUEST_HEART_OF_FLAME_HORDE:
            case QUEST_THE_STUFF_OF_LEGENDS_ALLIANCE:
            case QUEST_THE_STUFF_OF_LEGENDS_HORDE:
                if (player->IsInWorld())
                    PhasingHandler::OnConditionChange(player);
                break;
            default:
                break;
        }
    }
};

// ------------------------------------------------------------------------------------------------------------
// Items
// ------------------------------------------------------------------------------------------------------------

// 101093 - Smouldering
// The corpse of a slain boss is able to provide its essence to several players but only once to each of them
class spell_dragonwrath_smouldering : public AuraScript
{
public:
    bool HasExtracted(ObjectGuid const& playerGUID) const
    {
        return _playerGUIDs.count(playerGUID) != 0;
    }

    void SetExtracted(ObjectGuid const& playerGUID)
    {
        _playerGUIDs.insert(playerGUID);
    }

    static spell_dragonwrath_smouldering* GetFrom(Unit const* unit)
    {
        Aura* aura = unit->GetAura(SPELL_SMOULDERING);
        return aura ? aura->GetScript<spell_dragonwrath_smouldering>("spell_dragonwrath_smouldering") : nullptr;
    }

    void Register() override { }

private:
    GuidSet _playerGUIDs;
};

// 101140 - Extract Essence (Runestaff of Nordrassil)
class spell_dragonwrath_extract_essence : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Player* player = GetCaster()->ToPlayer();
        Unit* target = GetExplTargetUnit();
        if (!player || !target)
            return SPELL_FAILED_BAD_TARGETS;

        if (player->GetQuestStatus(QUEST_HEART_OF_FLAME_ALLIANCE) != QUEST_STATUS_INCOMPLETE && player->GetQuestStatus(QUEST_HEART_OF_FLAME_HORDE) != QUEST_STATUS_INCOMPLETE)
            return SPELL_FAILED_CANT_DO_THAT_RIGHT_NOW;

        spell_dragonwrath_smouldering const* smouldering = target->IsAlive() ? nullptr : spell_dragonwrath_smouldering::GetFrom(target);
        if (!smouldering || smouldering->HasExtracted(player->GetGUID()))
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void HandleExtract(SpellEffIndex effIndex)
    {
        // The other players still need the essence
        PreventHitDefaultEffect(effIndex);
        if (spell_dragonwrath_smouldering* smouldering = spell_dragonwrath_smouldering::GetFrom(GetHitUnit()))
            smouldering->SetExtracted(GetCaster()->GetGUID());
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_dragonwrath_extract_essence::CheckTarget);
        OnEffectHitTarget.Register(&spell_dragonwrath_extract_essence::HandleExtract, EFFECT_0, SPELL_EFFECT_REMOVE_AURA);
    }
};

// 101384 - Extract Essence
class spell_dragonwrath_extract_essence_credit : public SpellScript
{
    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        uint32 count = 0;
        switch (caster->GetMap()->GetDifficulty())
        {
            case RAID_DIFFICULTY_10MAN_NORMAL:
                count = urand(3, 5);
                break;
            case RAID_DIFFICULTY_25MAN_NORMAL:
            case RAID_DIFFICULTY_10MAN_HEROIC:
                count = urand(7, 9);
                break;
            case RAID_DIFFICULTY_25MAN_HEROIC:
                count = urand(9, 11);
                break;
            default:
                break;
        }

        for (uint32 i = 0; i < count; ++i)
            caster->CastSpell(caster, uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_dragonwrath_extract_essence_credit::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

uint32 GetWhisperTimer(Unit const* unit)
{
    if (unit->HasAura(SPELL_MASTER_WHISPER_DRAGONWRATH))
        return SPELL_WHISPER_TIMER_DRAGONWRATH;
    if (unit->HasAura(SPELL_MASTER_WHISPER_RUNESTAFF))
        return SPELL_WHISPER_TIMER_RUNESTAFF;
    if (unit->HasAura(SPELL_MASTER_WHISPER_BRANCH))
        return SPELL_WHISPER_TIMER_BRANCH;
    return 0;
}

// 100785, 100873, 101151 - Master Whisper Aura
class spell_dragonwrath_master_whisper : public AuraScript
{
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (uint32 timer = GetWhisperTimer(target))
            if (!target->HasAura(timer))
                target->CastSpell(target, timer, true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        for (uint32 timer : { SPELL_WHISPER_TIMER_BRANCH, SPELL_WHISPER_TIMER_RUNESTAFF, SPELL_WHISPER_TIMER_DRAGONWRATH })
            GetTarget()->RemoveAurasDueToSpell(timer);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_dragonwrath_master_whisper::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_dragonwrath_master_whisper::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 100786, 100874, 101154 - Whisper Timer Aura
class spell_dragonwrath_whisper_timer : public AuraScript
{
    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        // Tarecgosa's essence whispers to the bearer of the staff
        uint32 const timer = GetWhisperTimer(player);
        if (!timer)
            return;

        uint32 const sound = timer == SPELL_WHISPER_TIMER_DRAGONWRATH ? urand(SOUND_TARECGOSA_WHISPER_B_1, SOUND_TARECGOSA_WHISPER_B_8)
            : urand(SOUND_TARECGOSA_WHISPER_A_1, SOUND_TARECGOSA_WHISPER_A_11);
        player->PlayDirectSound(sound, player);
        player->CastSpell(player, timer, true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_dragonwrath_whisper_timer::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_dragonwrath_tarecgosas_rest()
{
    using namespace DragonwrathTarecgosasRest;
    RegisterCreatureAI(npc_dragonwrath_vision_of_the_future);
    RegisterCreatureAI(npc_dragonwrath_coldarra_watcher);
    RegisterCreatureAI(npc_dragonwrath_tarecgosa_intro);
    RegisterCreatureAI(npc_dragonwrath_ambush);
    RegisterCreatureAI(npc_dragonwrath_at_one);
    RegisterCreatureAI(npc_dragonwrath_alignment);
    RegisterCreatureAI(npc_dragonwrath_quest_giver);
    RegisterCreatureAI(npc_dragonwrath_hallegosa);
    new player_dragonwrath_phases();
    RegisterSpellScript(spell_dragonwrath_smouldering);
    RegisterSpellScript(spell_dragonwrath_extract_essence);
    RegisterSpellScript(spell_dragonwrath_extract_essence_credit);
    RegisterSpellScript(spell_dragonwrath_master_whisper);
    RegisterSpellScript(spell_dragonwrath_whisper_timer);
}
