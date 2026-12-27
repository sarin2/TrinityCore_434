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
SDName: Karazhan
SD%Complete: 100
SDComment: Support for Barnes (Opera controller) and Berthold (Doorman), Support for Quest 9645.
SDCategory: Karazhan
EndScriptData */

/* ContentData
npc_barnes
npc_image_of_medivh
EndContentData */

#include "ScriptMgr.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "karazhan.h"
#include "Log.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedEscortAI.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Karazhan
{
enum Spells
{
    // Barnes
    SPELL_SPOTLIGHT             = 25824,
    SPELL_TUXEDO                = 32616,

    // Berthold
    SPELL_TELEPORT              = 39567,

    // Image of Medivh
    SPELL_FIRE_BALL             = 30967,
    SPELL_UBER_FIREBALL         = 30971,
    SPELL_CONFLAGRATION_BLAST   = 30977,
    SPELL_MANA_SHIELD           = 31635,

    // Arcane Anomaly
    SPELL_BLINK_TELEPORT        = 29884,

    // Skeletal Waiter
    SPELL_RATTLED               = 32437
};

enum Creatures
{
    NPC_ARCANAGOS               = 17652,
    NPC_SPOTLIGHT               = 19525
};

/*######
# npc_barnesAI
######*/

enum BarnesMisc
{
    SAY_BARNES_START            = 12,

    GOSSIP_MENU_BARNES          = 7421,
    GOSSIP_OPTION_NOT_AN_ACTOR  = 0,
    GOSSIP_OPTION_RETRY_HOOD    = 1,
    GOSSIP_OPTION_RETRY_OZ      = 2,
    GOSSIP_OPTION_RETRY_RAJ     = 3,
    GOSSIP_MENU_BARNES_2        = 7422,
    GOSSIP_OPTION_TRY           = 0,

    NPC_TEXT_BARNES_READY       = 8970,
    NPC_TEXT_BARNES_NATURAL     = 8971,
    NPC_TEXT_BARNES_RETRY_HOOD  = 8975,
    NPC_TEXT_BARNES_BUSY        = 8978,
    NPC_TEXT_BARNES_RETRY_OZ    = 8981,
    NPC_TEXT_BARNES_RETRY_RAJ   = 8982
};

#define OZ_GM_GOSSIP1       "[GM] Change event to EVENT_OZ"
#define OZ_GM_GOSSIP2       "[GM] Change event to EVENT_HOOD"
#define OZ_GM_GOSSIP3       "[GM] Change event to EVENT_RAJ"

struct Dialogue
{
    uint8 textid;
    uint32 timer;
};

static Dialogue OzDialogue[]=
{
    {0, 6000},
    {1, 18000},
    {2, 9000},
    {3, 15000}
};

static Dialogue HoodDialogue[]=
{
    {4, 8000},
    {5, 11000},
    {6, 15000},
    {7, 15000}
};

static Dialogue RAJDialogue[]=
{
    {8, 7000},
    {9, 8000},
    {10, 14300},
    {11, 11000}
};

// Entries and spawn locations for creatures in Oz event
float Spawns[6][2]=
{
    {17535, -10896},                                        // Dorothee
    {17546, -10891},                                        // Roar
    {17547, -10884},                                        // Tinhead
    {17543, -10902},                                        // Strawman
    {17603, -10892},                                        // Grandmother
    {17534, -10892.5f},                                     // Julianne
};

#define SPAWN_Z             90.5f
#define SPAWN_Y             -1758
#define SPAWN_O             4.738f

class npc_barnes : public CreatureScript
{
public:
    npc_barnes() : CreatureScript("npc_barnes") { }

    struct npc_barnesAI : public EscortAI
    {
        npc_barnesAI(Creature* creature) : EscortAI(creature)
        {
            instance = creature->GetInstanceScript();
            Performing = false;
            Initialize();
            SetDespawnAtEnd(false);
        }

        void Initialize()
        {
            SpotlightGUID.Clear();

            TalkCount = 0;
            TalkTimer = 500;
            WipeTimer = 1000;
        }

        InstanceScript* instance;

        ObjectGuid SpotlightGUID;

        uint32 TalkCount;
        uint32 TalkTimer;
        uint32 WipeTimer;

        bool Performing;

        void Reset() override
        {
            Initialize();
        }

        void StartEvent()
        {
            CreatureAI::Talk(SAY_BARNES_START);
            instance->SetBossState(DATA_OPERA_PERFORMANCE, IN_PROGRESS);

            //resets count for this event, in case earlier failed
            instance->SetData(DATA_OPERA_OZ_DEATHCOUNT, IN_PROGRESS);

            // the wipe has to be noticed even if nobody stays in the instance
            me->setActive(true);
            Performing = true;

            Start(false, false);
        }

        void JustEngagedWith(Unit* /*who*/) override { }

        void WaypointReached(uint32 waypointId, uint32 /*pathId*/) override
        {
            switch (waypointId)
            {
                case 0:
                    DoCast(me, SPELL_TUXEDO, false);
                    instance->HandleGameObject(instance->GetGuidData(DATA_GO_STAGEDOORLEFT), true);
                    break;
                case 4:
                    TalkCount = 0;
                    SetEscortPaused(true);

                    if (Creature* spotlight = me->SummonCreature(NPC_SPOTLIGHT,
                        me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), 0.0f,
                        TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 60000))
                    {
                        spotlight->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                        spotlight->CastSpell(spotlight, SPELL_SPOTLIGHT, false);
                        SpotlightGUID = spotlight->GetGUID();
                    }
                    break;
                case 8:
                    instance->HandleGameObject(instance->GetGuidData(DATA_GO_STAGEDOORLEFT), false);
                    break;
                case 9:
                    PrepareEncounter();
                    instance->HandleGameObject(instance->GetGuidData(DATA_GO_CURTAINS), true);
                    break;
            }
        }

        void Talk(uint32 count)
        {
            Dialogue const* dialogue = OzDialogue;

            switch (instance->GetData(DATA_OPERA_PERFORMANCE))
            {
                case EVENT_HOOD:
                    dialogue = HoodDialogue;
                    break;
                case EVENT_RAJ:
                    dialogue = RAJDialogue;
                    break;
                default:
                    break;
            }

            CreatureAI::Talk(dialogue[count].textid);
            TalkTimer = dialogue[count].timer;
        }

        void PrepareEncounter()
        {
            uint8 index = 0;
            uint8 count = 0;

            switch (instance->GetData(DATA_OPERA_PERFORMANCE))
            {
                case EVENT_OZ:
                    index = 0;
                    count = 4;
                    break;
                case EVENT_HOOD:
                    index = 4;
                    count = index+1;
                    break;
                case EVENT_RAJ:
                    index = 5;
                    count = index+1;
                    break;
            }

            instance->SetData(DATA_OPERA_PERFORMANCE, SPECIAL);

            for (; index < count; ++index)
            {
                uint32 entry = ((uint32)Spawns[index][0]);
                float PosX = Spawns[index][1];

                if (Creature* creature = me->SummonCreature(entry, PosX, SPAWN_Y, SPAWN_Z, SPAWN_O, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, HOUR*2*IN_MILLISECONDS))
                {
                    // In case database has bad flags
                    creature->SetUInt32Value(UNIT_FIELD_FLAGS, 0);
                    creature->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                }
            }
        }

        bool IsRaidWiped() const
        {
            bool raid = false;
            bool gameMaster = false;
            Map::PlayerList const& players = me->GetMap()->GetPlayers();
            for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            {
                if (itr->GetSource()->IsGameMaster())
                    gameMaster = true;
                else if (itr->GetSource()->IsAlive())
                    return false;
                else
                    raid = true;
            }

            // Without a raid a game master may watch the play alone
            return raid || !gameMaster;
        }

        void UpdateAI(uint32 diff) override
        {
            EscortAI::UpdateAI(diff);

            if (!Performing)
                return;

            if (HasEscortState(STATE_ESCORT_PAUSED))
            {
                if (TalkTimer <= diff)
                {
                    if (TalkCount > 3)
                    {
                        if (Creature* spotlight = ObjectAccessor::GetCreature(*me, SpotlightGUID))
                            spotlight->DespawnOrUnsummon();

                        SetEscortPaused(false);
                        return;
                    }

                    Talk(TalkCount);
                    ++TalkCount;
                } else TalkTimer -= diff;
            }

            if (WipeTimer <= diff)
            {
                WipeTimer = 1000;

                if (instance->GetBossState(DATA_OPERA_PERFORMANCE) == IN_PROGRESS && IsRaidWiped())
                    instance->SetBossState(DATA_OPERA_PERFORMANCE, FAIL);

                switch (instance->GetBossState(DATA_OPERA_PERFORMANCE))
                {
                    case FAIL:
                        // comes back as in the beginning
                        Performing = false;
                        me->setActive(false);
                        if (Creature* spotlight = ObjectAccessor::GetCreature(*me, SpotlightGUID))
                            spotlight->DespawnOrUnsummon();
                        me->DespawnOrUnsummon(0s, 2s);
                        break;
                    case DONE:
                        Performing = false;
                        me->setActive(false);
                        me->SetUInt32Value(UNIT_NPC_FLAGS, me->GetCreatureTemplate()->npcflag);
                        break;
                    default:
                        break;
                }
            } else WipeTimer -= diff;
        }

        bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
        {
            uint32 const action = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
            ClearGossipMenuFor(player);

            switch (action)
            {
                case GOSSIP_ACTION_INFO_DEF + 1:
                    AddGossipItemFor(player, GOSSIP_MENU_BARNES_2, GOSSIP_OPTION_TRY, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 2);
                    SendGossipMenuFor(player, NPC_TEXT_BARNES_NATURAL, me->GetGUID());
                    break;
                case GOSSIP_ACTION_INFO_DEF + 2:
                    CloseGossipMenuFor(player);
                    if (CanPerform())
                        StartEvent();
                    break;
                case GOSSIP_ACTION_INFO_DEF + 3:
                    CloseGossipMenuFor(player);
                    instance->SetData(DATA_OPERA_PERFORMANCE, EVENT_OZ);
                    break;
                case GOSSIP_ACTION_INFO_DEF + 4:
                    CloseGossipMenuFor(player);
                    instance->SetData(DATA_OPERA_PERFORMANCE, EVENT_HOOD);
                    break;
                case GOSSIP_ACTION_INFO_DEF + 5:
                    CloseGossipMenuFor(player);
                    instance->SetData(DATA_OPERA_PERFORMANCE, EVENT_RAJ);
                    break;
            }

            return true;
        }

        // Check for death of Moroes and if opera event is not running or done already
        bool CanPerform() const
        {
            return !Performing && instance->GetBossState(DATA_MOROES) == DONE && instance->GetBossState(DATA_OPERA_PERFORMANCE) != DONE;
        }

        bool GossipHello(Player* player) override
        {
            if (!CanPerform())
            {
                SendGossipMenuFor(player, NPC_TEXT_BARNES_BUSY, me->GetGUID());
                return true;
            }

            uint32 textId = NPC_TEXT_BARNES_READY;
            if (instance->GetBossState(DATA_OPERA_PERFORMANCE) == FAIL)
            {
                uint32 option = GOSSIP_OPTION_RETRY_OZ;
                switch (instance->GetData(DATA_OPERA_PERFORMANCE))
                {
                    case EVENT_HOOD:
                        textId = NPC_TEXT_BARNES_RETRY_HOOD;
                        option = GOSSIP_OPTION_RETRY_HOOD;
                        break;
                    case EVENT_RAJ:
                        textId = NPC_TEXT_BARNES_RETRY_RAJ;
                        option = GOSSIP_OPTION_RETRY_RAJ;
                        break;
                    default:
                        textId = NPC_TEXT_BARNES_RETRY_OZ;
                        break;
                }

                AddGossipItemFor(player, GOSSIP_MENU_BARNES, option, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 2);
            }
            else
                AddGossipItemFor(player, GOSSIP_MENU_BARNES, GOSSIP_OPTION_NOT_AN_ACTOR, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 1);

            if (player->IsGameMaster())
            {
                AddGossipItemFor(player, GOSSIP_ICON_DOT, OZ_GM_GOSSIP1, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 3);
                AddGossipItemFor(player, GOSSIP_ICON_DOT, OZ_GM_GOSSIP2, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 4);
                AddGossipItemFor(player, GOSSIP_ICON_DOT, OZ_GM_GOSSIP3, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 5);
            }

            SendGossipMenuFor(player, textId, me->GetGUID());
            return true;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetKarazhanAI<npc_barnesAI>(creature);
    }
};

/*###
# npc_image_of_medivh
####*/

enum MedivhTexts
{
    // Image of Medivh
    SAY_DIALOG_MEDIVH_1         = 0,
    SAY_DIALOG_MEDIVH_3         = 1,
    SAY_DIALOG_MEDIVH_5         = 2,
    EMOTE_DIALOG_MEDIVH_7       = 3,
    SAY_DIALOG_MEDIVH_9         = 4,

    // Image of Arcanagos
    SAY_DIALOG_ARCANAGOS_2      = 0,
    SAY_DIALOG_ARCANAGOS_4      = 1,
    SAY_DIALOG_ARCANAGOS_6      = 2,
    SAY_DIALOG_ARCANAGOS_8      = 3
};


static float MedivPos[4] = {-11161.49f, -1902.24f, 91.48f, 1.94f};
static float ArcanagosPos[4] = {-11169.75f, -1881.48f, 95.39f, 4.83f};

class npc_image_of_medivh : public CreatureScript
{
public:
    npc_image_of_medivh() : CreatureScript("npc_image_of_medivh") { }

    struct npc_image_of_medivhAI : public ScriptedAI
    {
        npc_image_of_medivhAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
            Step = 0;
            FireArcanagosTimer = 0;
            FireMedivhTimer = 0;
            instance = creature->GetInstanceScript();
        }

        void Initialize()
        {
            ArcanagosGUID.Clear();
            EventStarted = false;
            YellTimer = 0;
        }

        InstanceScript* instance;

        ObjectGuid ArcanagosGUID;

        uint32 YellTimer;
        uint32 Step;
        uint32 FireMedivhTimer;
        uint32 FireArcanagosTimer;

        bool EventStarted;

        void Reset() override
        {
            Initialize();

            if (instance->GetGuidData(DATA_IMAGE_OF_MEDIVH).IsEmpty())
            {
                instance->SetGuidData(DATA_IMAGE_OF_MEDIVH, me->GetGUID());
                (*me).GetMotionMaster()->MovePoint(1, MedivPos[0], MedivPos[1], MedivPos[2]);
                Step = 0;
            }
            else
            {
                me->DespawnOrUnsummon();
            }
        }
        void JustEngagedWith(Unit* /*who*/) override { }

        void MovementInform(uint32 type, uint32 id) override
        {
            if (type != POINT_MOTION_TYPE)
                return;
            if (id == 1)
            {
                StartEvent();
                me->SetOrientation(MedivPos[3]);
                me->SetOrientation(MedivPos[3]);
            }
        }

        void StartEvent()
        {
            Step = 1;
            EventStarted = true;
            Creature* Arcanagos = me->SummonCreature(NPC_ARCANAGOS, ArcanagosPos[0], ArcanagosPos[1], ArcanagosPos[2], 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 20000);
            if (!Arcanagos)
                return;
            ArcanagosGUID = Arcanagos->GetGUID();
            Arcanagos->SetDisableGravity(true);
            Arcanagos->GetMotionMaster()->MovePoint(0, ArcanagosPos[0], ArcanagosPos[1], ArcanagosPos[2]);
            Arcanagos->SetOrientation(ArcanagosPos[3]);
            me->SetOrientation(MedivPos[3]);
            YellTimer = 10000;
        }

        void ArcanagosTalk(uint8 id)
        {
            if (Creature* arca = ObjectAccessor::GetCreature(*me, ArcanagosGUID))
                arca->AI()->Talk(id);
        }

        uint32 NextStep(uint32 step)
        {
            switch (step)
            {
            case 0: return 9999999;
            case 1:
                Talk(SAY_DIALOG_MEDIVH_1);
                return 6500;
            case 2:
                ArcanagosTalk(SAY_DIALOG_ARCANAGOS_2);
                return 7800;
            case 3:
                Talk(SAY_DIALOG_MEDIVH_3);
                return 6000;
            case 4:
                ArcanagosTalk(SAY_DIALOG_ARCANAGOS_4);
                return 8700;
            case 5:
                Talk(SAY_DIALOG_MEDIVH_5);
                return 6500;
            case 6:
                ArcanagosTalk(SAY_DIALOG_ARCANAGOS_6);
                return 2500;
            case 7:
                DoCast(me, SPELL_MANA_SHIELD);
                FireArcanagosTimer = 500;
                FireMedivhTimer = 1500;
                return 7500;
            case 8:
                Talk(EMOTE_DIALOG_MEDIVH_7);
                return 10800;
            case 9:
                me->InterruptNonMeleeSpells(false);
                if (Creature* arca = ObjectAccessor::GetCreature(*me, ArcanagosGUID))
                    DoCast(arca, SPELL_CONFLAGRATION_BLAST, false);
                return 1000;
            case 10:
                ArcanagosTalk(SAY_DIALOG_ARCANAGOS_8);
                if (Creature* arca = ObjectAccessor::GetCreature(*me, ArcanagosGUID))
                {
                    arca->GetMotionMaster()->MovePoint(0, -11010.82f, -1761.18f, 156.47f);
                    arca->setActive(true);
                    arca->SetFarVisible(true);
                    arca->InterruptNonMeleeSpells(true);
                    arca->SetSpeedRate(MOVE_FLIGHT, 2.0f);
                }
                return 9000;
            case 11:
                Talk(SAY_DIALOG_MEDIVH_9);
                return 10000;
            case 12:
            {
                InstanceMap::PlayerList const& PlayerList = me->GetMap()->GetPlayers();
                for (InstanceMap::PlayerList::const_iterator i = PlayerList.begin(); i != PlayerList.end(); ++i)
                {
                    if (i->GetSource()->IsAlive())
                    {
                        if (i->GetSource()->GetQuestStatus(9645) == QUEST_STATUS_INCOMPLETE)
                            i->GetSource()->CompleteQuest(9645);
                    }
                }
                return 6000;
            }
            case 13:
                me->SetVisible(false);
                me->ClearInCombat();
                return 44000;
            case 14:
                if (Creature* arca = ObjectAccessor::GetCreature(*me, ArcanagosGUID))
                    arca->KillSelf();
                return 5000;
            default:
                return 9999999;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (YellTimer <= diff)
            {
                if (EventStarted)
                    YellTimer = NextStep(Step++);
            } else YellTimer -= diff;

            // both throw fireballs until Medivh casts his last spell
            if (Step >= 8 && Step <= 9)
            {
                Unit* arca = ObjectAccessor::GetUnit(*me, ArcanagosGUID);

                if (FireArcanagosTimer <= diff)
                {
                    if (arca)
                        arca->CastSpell(me, SPELL_FIRE_BALL, false);
                    FireArcanagosTimer = 6000;
                } else FireArcanagosTimer -= diff;

                if (FireMedivhTimer <= diff)
                {
                    if (arca)
                        DoCast(arca, SPELL_FIRE_BALL);
                    FireMedivhTimer = 5000;
                } else FireMedivhTimer -= diff;
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetKarazhanAI<npc_image_of_medivhAI>(creature);
    }
};

// 29883 - Blink
class spell_karazhan_blink : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_BLINK_TELEPORT });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (!targets.empty())
            Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), SPELL_BLINK_TELEPORT, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_karazhan_blink::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_karazhan_blink::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 32441 - Brittle Bones
class spell_karazhan_brittle_bones : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_RATTLED });
    }

    // The interval and the chance are estimates
    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        if (roll_chance_i(35))
            GetTarget()->CastSpell(GetTarget(), SPELL_RATTLED, true);
    }

    void Register() override
    {
        DoEffectCalcPeriodic.Register(&spell_karazhan_brittle_bones::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic.Register(&spell_karazhan_brittle_bones::HandlePeriodic, EFFECT_0, SPELL_AURA_DUMMY);
    }
};
}

void AddSC_karazhan()
{
    using namespace Karazhan;
    new npc_barnes();
    new npc_image_of_medivh();
    RegisterSpellScript(spell_karazhan_blink);
    RegisterSpellScript(spell_karazhan_brittle_bones);
}
