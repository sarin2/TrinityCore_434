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
SDName: Boss_Kiljaeden
SD%Complete: 80
SDComment: Sinister Reflection Model, Armageddon Visual, SAY_KJ_SHADOWSPIKE3, Emote, End Sequence
SDCategory: Sunwell_Plateau
EndScriptData */

/// @todo rewrite Armageddon

#include "ScriptMgr.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Log.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "Containers.h"
#include "Map.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "sunwell_plateau.h"
#include "TemporarySummon.h"

namespace SunwellPlateau::KilJaeden
{
/*** Speech and sounds***/
enum Yells
{
    SAY_KJ_OFFCOMBAT                            = 0,

    SAY_KALECGOS_ENCOURAGE                      = 0,
    SAY_KALECGOS_READY1                         = 1,
    SAY_KALECGOS_READY2                         = 2,
    SAY_KALECGOS_READY3                         = 3,
    SAY_KALECGOS_READY4                         = 4,
    SAY_KALECGOS_AWAKEN                         = 5,
    SAY_KALECGOS_LETGO                          = 6,
    SAY_KALECGOS_FOCUS                          = 7,
    SAY_KALECGOS_FATE                           = 8,
    SAY_KALECGOS_GOODBYE                        = 9,
    SAY_KALECGOS_JOIN                           = 10,

    SAY_KJ_DEATH                                = 0,
    SAY_KJ_SLAY                                 = 1,
    SAY_KJ_REFLECTION                           = 2,
    SAY_KJ_EMERGE                               = 3,
    SAY_KJ_DARKNESS                             = 4,
    SAY_KJ_PHASE3                               = 5,
    SAY_KJ_PHASE4                               = 6,
    SAY_KJ_PHASE5                               = 7,
    EMOTE_KJ_DARKNESS                           = 8,

    SAY_ANVEENA_IMPRISONED                      = 0,
    SAY_ANVEENA_LOST                            = 1,
    SAY_ANVEENA_KALEC                           = 2,
    SAY_ANVEENA_GOODBYE                         = 3,

    SAY_VELEN_1                                 = 0,
    SAY_VELEN_2                                 = 1,
    SAY_VELEN_3                                 = 2,
    SAY_VELEN_4                                 = 3,
    SAY_VELEN_5                                 = 4,
    SAY_VELEN_6                                 = 5,
    SAY_VELEN_7                                 = 6,
    SAY_VELEN_8                                 = 7,
    SAY_VELEN_9                                 = 8,

    SAY_LIADRIN_1                               = 0,
    SAY_LIADRIN_2                               = 1,
    SAY_LIADRIN_3                               = 2
};

/*** Spells used during the encounter ***/
enum Spells
{
    /* Hand of the Deceiver's spells and cosmetics */
    SPELL_SHADOW_BOLT_VOLLEY                    = 45770, // ~30 yard range Shadow Bolt Volley for ~2k(?) damage
    SPELL_SHADOW_INFUSION                       = 45772, // They gain this at 20% - Immunity to Stun/Silence and makes them look angry!
    SPELL_FELFIRE_PORTAL                        = 46875, // Creates a portal that spawns Felfire Fiends (LIVE FOR THE SWARM!1 FOR THE OVERMIND!)
    SPELL_SHADOW_CHANNELING                     = 46757, // Channeling animation out of combat

    /* Volatile Felfire Fiend's spells */
    SPELL_FELFIRE_FISSION                       = 45779, // Felfire Fiends explode when they die or get close to target.

    /* Kil'Jaeden's spells and cosmetics */
    SPELL_TRANS                                 = 23188, // Surprisingly, this seems to be the right spell.. (Where is it used?)
    SPELL_REBIRTH                               = 44200, // Emerge from the Sunwell
    SPELL_SOUL_FLAY                             = 45442, // 9k Shadow damage over 3 seconds. Spammed throughout all the fight.
    SPELL_SOUL_FLAY_SLOW                        = 47106,
    SPELL_LEGION_LIGHTNING                      = 45664, // Chain Lightning, 4 targets, ~3k Shadow damage, 1.5fk mana burn
    SPELL_FIRE_BLOOM                            = 45641, // Places a debuff on 5 raid members, which causes them to deal 2k Fire damage to nearby allies and selves. MIGHT NOT WORK
    SPELL_DESTROY_ALL_DRAKES                    = 46707, // when he use it?

    SPELL_SINISTER_REFLECTION                   = 45785, // Summon shadow copies of 5 raid members that fight against KJ's enemies//dont work
                                                //  45892  // right one for SPELL_SINISTER_REFLECTION but no EffectScriptEffect
    SPELL_COPY_WEAPON                           = 41055, // }
    SPELL_COPY_WEAPON2                          = 41054, // }
    SPELL_COPY_OFFHAND                          = 45206, // }- Spells used in Sinister Reflection creation
    SPELL_COPY_OFFHAND_WEAPON                   = 45205, // }

    SPELL_SHADOW_SPIKE                          = 46680, // Bombard random raid members with Shadow Spikes (Very similar to Void Reaver orbs)
    SPELL_FLAME_DART                            = 45737, // Bombards the raid with flames every 3(?) seconds
    SPELL_DARKNESS_OF_A_THOUSAND_SOULS          = 46605, // Begins a 8-second channeling, after which he will deal 50'000 damage to the raid
    SPELL_DARKNESS_OF_A_THOUSAND_SOULS_DAMAGE   = 45657,

    /* Armageddon spells wrong visual */
    SPELL_ARMAGEDDON_TRIGGER                    = 45909, // Meteor spell trigger missile should cast Creature on himself
    SPELL_ARMAGEDDON_VISUAL                     = 45911, // Does the hellfire visual to indicate where the meteor missle lands
    SPELL_ARMAGEDDON_VISUAL2                    = 45914, // Does the light visual to indicate where the meteor missle lands
    SPELL_ARMAGEDDON_VISUAL3                    = 24207, // This shouldn't correct but same as seen on the movie
    SPELL_ARMAGEDDON_SUMMON_TRIGGER             = 45921, // Summons the triggers that cast the spells on himself need random target select
    SPELL_ARMAGEDDON_DAMAGE                     = 45915, // This does the area damage

    /* Shield Orb Spells*/
    SPELL_SHADOW_BOLT                           = 45680, //45679 would be correct but triggers to often /// @todo fix console error

    /* Anveena's spells and cosmetics (Or, generally, everything that has "Anveena" in name) */
    SPELL_ANVEENA_PRISON                        = 46367, // She hovers locked within a bubble
    SPELL_ANVEENA_ENERGY_DRAIN                  = 46410, // Sunwell energy glow animation (Control mob uses this)
    SPELL_SACRIFICE_OF_ANVEENA                  = 46474, // This is cast on Kil'Jaeden when Anveena sacrifices herself into the Sunwell

    /* Sinister Reflection Spells */
    SPELL_SR_CURSE_OF_AGONY                     = 46190,
    SPELL_SR_SHADOW_BOLT                        = 47076,

    SPELL_SR_EARTH_SHOCK                        = 47071,

    SPELL_SR_FIREBALL                           = 47074,

    SPELL_SR_HEMORRHAGE                         = 45897,

    SPELL_SR_HOLY_SHOCK                         = 38921,
    SPELL_SR_HAMMER_OF_JUSTICE                  = 37369,

    SPELL_SR_HOLY_SMITE                         = 47077,
    SPELL_SR_RENEW                              = 47079,

    SPELL_SR_SHOOT                              = 16496,
    SPELL_SR_MULTI_SHOT                         = 48098,
    SPELL_SR_WING_CLIP                          = 40652,

    SPELL_SR_WHIRLWIND                          = 17207,

    SPELL_SR_MOONFIRE                           = 47072,
    //SPELL_SR_PLAGU STRIKE                       = 58843, Dk Spell!

    /*** Other Spells (used by players, etc) ***/
    SPELL_VENGEANCE_OF_THE_BLUE_FLIGHT          = 45839, // Possess the blue dragon from the orb to help the raid.
    SPELL_CALL_ENTROPIUS                        = 46818, // Velen's beam at the Epilogue
    SPELL_ENTROPIUS_BODY                        = 46819, // Visual for Entropius at the Epilogue
    SPELL_ENTROPIUS_PURIFIED                    = 46821, // The heart of M'uru lights up
    SPELL_SUNWELL_IGNITION                      = 46822,
    SPELL_POSSESS_DRAKE_IMMUNE                  = 45838, // Protects the player while the dragon is controlled
    SPELL_RING_OF_BLUE_FLAMES                   = 45825, //Cast this spell when the go is activated
    SPELL_SHADOW_SPIKE_MISSILE                  = 46589
};

enum Actions
{
    ACTION_DECEIVER_ENGAGED                     = 1,
    ACTION_DECEIVER_EVADED,
    ACTION_KILJAEDEN_DIED
};

enum Misc
{
    NPC_RING_OF_BLUE_FLAMES_TRIGGER             = 22515
};

/*** Others ***/
#define SHIELD_ORB_Z    45.000f

enum Phase
{
    PHASE_DECEIVERS     = 1, // Fight 3 adds
    PHASE_NORMAL        = 2, // Kil'Jaeden emerges from the sunwell
    PHASE_DARKNESS      = 3, // At 85%, he gains few abilities; Kalecgos joins the fight
    PHASE_ARMAGEDDON    = 4, // At 55%, he gains even more abilities
    PHASE_SACRIFICE     = 5  // At 25%, Anveena sacrifices herself into the Sunwell; at this point he becomes enraged and has *significally* shorter cooldowns.
};

enum KilJaedenEvents
{
    EVENT_SPEECH            = 1,

    // Phase 2
    EVENT_SOUL_FLAY,
    EVENT_LEGION_LIGHTNING,
    EVENT_FIRE_BLOOM,
    EVENT_SHIELD_ORBS,

    // Phase 3
    EVENT_SHADOW_SPIKE,
    EVENT_FLAME_DART,
    EVENT_DARKNESS,
    EVENT_DARKNESS_END,
    EVENT_EMPOWER_ORBS,

    // Phase 4
    EVENT_ARMAGEDDON
};

enum EpilogueEvents
{
    EVENT_EPILOGUE_KALECGOS = 1,
    EVENT_EPILOGUE_PORTAL,
    EVENT_EPILOGUE_SOLDIERS,
    EVENT_EPILOGUE_LEADERS,
    EVENT_EPILOGUE_SPEECH,
    EVENT_EPILOGUE_CORE,
    EVENT_EPILOGUE_BEAM,
    EVENT_EPILOGUE_BEAM_END,
    EVENT_EPILOGUE_CORE_FALL,
    EVENT_EPILOGUE_IGNITION,
    EVENT_EPILOGUE_LEAVE,
    EVENT_EPILOGUE_END
};

// Locations of the Hand of Deceiver adds
Position DeceiverLocations[3]=
{
    {1684.700f, 614.420f, 28.058f, 0.698392f},
    {1707.610f, 612.150f, 27.795f, 1.990370f},
    {1682.950f, 637.750f, 27.923f, 5.717090f}
};

// Kalecgos flies above the platform
Position const KalecgosLocation = { 1726.2f, 655.8f, 62.0f, 3.927f };

// Locations, where Shield Orbs will spawn
float ShieldOrbLocations[4][2]=
{
    {1698.900f, 627.870f},    // middle pont of Sunwell
    {12, 3.14f},             // First one spawns northeast of KJ
    {12, 3.14f/0.7f},         // Second one spawns southeast
    {12, 3.14f*3.8f}          // Third one spawns (?)
};

// Epilogue, the places are estimates
Position const EpiloguePortal     = { 1727.0f, 657.0f, 28.4f, 3.927f };
Position const EpilogueVelen      = { 1717.6f, 647.2f, 28.2f, 3.927f };
Position const EpilogueLiadrin    = { 1721.3f, 645.1f, 28.2f, 3.927f };
Position const EpilogueCore       = { 1698.9f, 627.9f, 95.0f, 0.0f };
float const EpilogueCoreHoverZ    = 43.0f;
float const EpilogueCoreWellZ     = 27.0f;

struct EpilogueSpeech
{
    uint32 creature;
    uint8 textid;
    Milliseconds next;
};

EpilogueSpeech const EpilogueSpeeches[] =
{
    { NPC_PROPHET,   SAY_VELEN_1,   24s     },
    { NPC_PROPHET,   SAY_VELEN_2,   15s     },
    { NPC_PROPHET,   SAY_VELEN_3,   22s     },
    { NPC_PROPHET,   SAY_VELEN_4,   26500ms },
    { NPC_LIADRIN, SAY_LIADRIN_1, 10s     },
    { NPC_PROPHET,   SAY_VELEN_5,   14500ms },
    { NPC_LIADRIN, SAY_LIADRIN_2, 1800ms  },
    { NPC_PROPHET,   SAY_VELEN_6,   17s     },
    { NPC_PROPHET,   SAY_VELEN_7,   13500ms },
    { NPC_LIADRIN, SAY_LIADRIN_3, 20s     },
    { NPC_PROPHET,   SAY_VELEN_8,   9s      },
    { NPC_PROPHET,   SAY_VELEN_9,   0s      }
};

struct Speech
{
    uint8 textid;
    uint32 creature;
    Milliseconds timer; // after the line before
};

Speech const Speeches[] =
{
    //Kil Phase 1 -> Phase 2
    {SAY_KJ_EMERGE,             DATA_KILJAEDEN,     0ms},
    {SAY_KALECGOS_JOIN,         DATA_KALECGOS_KJ,   26s},
    //Kil Phase 2 -> Phase 3
    {SAY_KALECGOS_AWAKEN,       DATA_KALECGOS_KJ,   21s},
    {SAY_ANVEENA_IMPRISONED,    DATA_ANVEENA,       7s},
    {SAY_KJ_PHASE3,             DATA_KILJAEDEN,     5s},
    //Kil Phase 3 -> Phase 4
    {SAY_KALECGOS_LETGO,        DATA_KALECGOS_KJ,   18500ms},
    {SAY_ANVEENA_LOST,          DATA_ANVEENA,       6s},
    {SAY_KJ_PHASE4,             DATA_KILJAEDEN,     8s},
    //Kil Phase 4 -> Phase 5
    {SAY_KALECGOS_FOCUS,        DATA_KALECGOS_KJ,   8s},
    {SAY_ANVEENA_KALEC,         DATA_ANVEENA,       11s},
    {SAY_KALECGOS_FATE,         DATA_KALECGOS_KJ,   1500ms},
    {SAY_ANVEENA_GOODBYE,       DATA_ANVEENA,       9s},
    {SAY_KJ_PHASE5,             DATA_KILJAEDEN,     5500ms},
    {SAY_KALECGOS_ENCOURAGE,    DATA_KALECGOS_KJ,   16500ms} // after he has empowered the orbs
};

//AI for Kalecgos
class boss_kalecgos_kj : public CreatureScript
{
public:
    boss_kalecgos_kj() : CreatureScript("boss_kalecgos_kj") { }

    struct boss_kalecgos_kjAI : public ScriptedAI
    {
        boss_kalecgos_kjAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
            instance = creature->GetInstanceScript();
        }

        void Initialize()
        {
            EmpowerCount = 0;
        }

        InstanceScript* instance;
        uint8 EmpowerCount;

        void Reset() override
        {
            Initialize();
            me->SetDisableGravity(true);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->setActive(true);
            me->SetFarVisible(true);
        }

        void EmpowerOrb(bool all)
        {
            std::vector<GameObject*> orbs;
            for (uint32 data = DATA_ORB_OF_THE_BLUE_DRAGONFLIGHT_1; data <= DATA_ORB_OF_THE_BLUE_DRAGONFLIGHT_4; ++data)
                if (GameObject* orb = instance->GetGameObject(data))
                    if (orb->HasFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE))
                        orbs.push_back(orb);

            if (orbs.empty())
                return;

            if (!all)
                Trinity::Containers::RandomResize(orbs, 1);

            for (GameObject* orb : orbs)
            {
                orb->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                if (Creature* flames = me->SummonCreature(NPC_RING_OF_BLUE_FLAMES_TRIGGER, orb->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 600000))
                    flames->CastSpell(flames, SPELL_RING_OF_BLUE_FLAMES, true);
            }

            if (all)
            {
                Talk(SAY_KALECGOS_READY4);
                return;
            }

            ++EmpowerCount;
            switch (EmpowerCount)
            {
                case 1: Talk(SAY_KALECGOS_READY1); break;
                case 2: Talk(SAY_KALECGOS_READY2); break;
                case 3: Talk(SAY_KALECGOS_READY3); break;
                default: break;
            }
        }

        void UpdateAI(uint32 /*diff*/) override
        {
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<boss_kalecgos_kjAI>(creature);
    }
};

class go_orb_of_the_blue_flight : public GameObjectScript
{
    public:
        go_orb_of_the_blue_flight() : GameObjectScript("go_orb_of_the_blue_flight") { }

        struct go_orb_of_the_blue_flightAI : public GameObjectAI
        {
            go_orb_of_the_blue_flightAI(GameObject* go) : GameObjectAI(go), _checkTimer(0) { }

            bool GossipHello(Player* player) override
            {
                if (me->HasFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE) || player->GetCharmed() || player->IsMounted())
                    return true;

                if (Creature* dragon = player->SummonCreature(NPC_POWER_OF_THE_BLUE_DRAGONFLIGHT, player->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 121000))
                {
                    dragon->SetReactState(REACT_PASSIVE);
                    player->CastSpell(player, SPELL_VENGEANCE_OF_THE_BLUE_FLIGHT, true);

                    // The channel starts in the next update
                    me->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                    _dragonGUID = dragon->GetGUID();
                    _checkTimer = 500;
                }
                return true;
            }

            void UpdateAI(uint32 diff) override
            {
                if (!_checkTimer)
                    return;

                if (_checkTimer > diff)
                {
                    _checkTimer -= diff;
                    return;
                }

                _checkTimer = 0;
                Creature* dragon = ObjectAccessor::GetCreature(*me, _dragonGUID);
                if (!dragon)
                    return;

                if (dragon->GetCharmerGUID().IsPlayer())
                {
                    if (Creature* flames = me->FindNearestCreature(NPC_RING_OF_BLUE_FLAMES_TRIGGER, 5.0f))
                        flames->DespawnOrUnsummon();
                }
                else
                {
                    // The orb stays usable when the dragon could not be controlled
                    dragon->DespawnOrUnsummon();
                    me->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                }
            }

        private:
            ObjectGuid _dragonGUID;
            uint32 _checkTimer;
        };

        GameObjectAI* GetAI(GameObject* go) const override
        {
            return GetSunwellPlateauAI<go_orb_of_the_blue_flightAI>(go);
        }
};

//AI for Kil'jaeden Event Controller
class npc_kiljaeden_controller : public CreatureScript
{
public:
    npc_kiljaeden_controller() : CreatureScript("npc_kiljaeden_controller") { }

    struct npc_kiljaeden_controllerAI : public ScriptedAI
    {
        npc_kiljaeden_controllerAI(Creature* creature) : ScriptedAI(creature), summons(me)
        {
            Initialize();
            instance = creature->GetInstanceScript();

            SetCombatMovement(false);
        }

        void Initialize()
        {
            phase = PHASE_DECEIVERS;
            deceiverDeathCount = 0;
            bSummonedDeceivers = false;
            bResetRequested = false;
            uiRandomSayTimer = urand(300000, 900000); // estimate
        }

        InstanceScript* instance;
        SummonList summons;

        bool bSummonedDeceivers;
        bool bResetRequested;

        uint32 uiRandomSayTimer;
        uint32 phase;
        uint8 deceiverDeathCount;

        EventMap epilogue;
        uint8 epilogueSoldiers = 0;
        uint8 epilogueSpeech = 0;
        ObjectGuid epilogueCoreGUID;

        void InitializeAI() override
        {
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
            me->AddUnitState(UNIT_STATE_STUNNED);

            ScriptedAI::InitializeAI();
        }

        void Reset() override
        {
            // Nothing to clean up before the first attempt
            bool const wasActive = bSummonedDeceivers;
            Initialize();
            if (!wasActive)
                return;

            ResetOrbs();
            summons.DespawnAll();
        }

        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_DECEIVER_ENGAGED:
                    summons.DoZoneInCombat(NPC_HAND_OF_THE_DECEIVER);
                    break;
                case ACTION_DECEIVER_EVADED:
                    // Handled in the next update, the caller must not despawn itself
                    bResetRequested = true;
                    break;
                case ACTION_KILJAEDEN_DIED:
                    // Players keep the dragon they are steering
                    ResetOrbs(false);
                    summons.DespawnEntry(NPC_ANVEENA);
                    epilogue.ScheduleEvent(EVENT_EPILOGUE_KALECGOS, 12s);
                    break;
                default:
                    break;
            }
        }

        // The orbs stand at the edge of the platform around the Sunwell
        void SummonOrbs()
        {
            static uint32 const orbEntries[] = { GO_ORB_OF_THE_BLUE_DRAGONFLIGHT_1, GO_ORB_OF_THE_BLUE_DRAGONFLIGHT_2, GO_ORB_OF_THE_BLUE_DRAGONFLIGHT_3, GO_ORB_OF_THE_BLUE_DRAGONFLIGHT_4 };

            for (uint32 i = 0; i < 4; ++i)
            {
                if (instance->GetGameObject(DATA_ORB_OF_THE_BLUE_DRAGONFLIGHT_1 + i))
                    continue;

                float const angle = float(M_PI) / 4.0f + i * float(M_PI) / 2.0f;
                Position pos(me->GetPositionX() + std::cos(angle) * 20.0f, me->GetPositionY() + std::sin(angle) * 20.0f, me->GetPositionZ(), Position::NormalizeOrientation(angle + float(M_PI)));
                for (float dist = 34.0f; dist >= 22.0f; dist -= 2.0f)
                {
                    float const x = me->GetPositionX() + std::cos(angle) * dist;
                    float const y = me->GetPositionY() + std::sin(angle) * dist;
                    float const z = me->GetMap()->GetHeight(me->GetPhaseShift(), x, y, me->GetPositionZ() + 5.0f, true, 12.0f);
                    if (std::fabs(z - me->GetPositionZ()) > 3.0f || !me->IsWithinLOS(x, y, z + 3.0f))
                        continue;

                    pos.Relocate(x, y, z);
                    break;
                }

                me->SummonGameObject(orbEntries[i], pos, QuaternionData::fromEulerAnglesZYX(pos.GetOrientation(), 0.0f, 0.0f), 0);
            }
        }

        void ResetOrbs(bool dragons = true)
        {
            for (uint32 data = DATA_ORB_OF_THE_BLUE_DRAGONFLIGHT_1; data <= DATA_ORB_OF_THE_BLUE_DRAGONFLIGHT_4; ++data)
                if (GameObject* orb = instance->GetGameObject(data))
                    orb->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);

            for (uint32 entry : { uint32(NPC_POWER_OF_THE_BLUE_DRAGONFLIGHT), uint32(NPC_RING_OF_BLUE_FLAMES_TRIGGER) })
            {
                if (!dragons && entry == NPC_POWER_OF_THE_BLUE_DRAGONFLIGHT)
                    continue;

                std::vector<Creature*> creatures;
                GetCreatureListWithEntryInGrid(creatures, me, entry, 150.0f);
                for (Creature* creature : creatures)
                    creature->DespawnOrUnsummon();
            }
        }

        void JustSummoned(Creature* summoned) override
        {
            switch (summoned->GetEntry())
            {
                case NPC_HAND_OF_THE_DECEIVER:
                    summoned->CastSpell(summoned, SPELL_SHADOW_CHANNELING, false);
                    break;
                case NPC_ANVEENA:
                    summoned->SetDisableGravity(true);
                    summoned->CastSpell(summoned, SPELL_ANVEENA_PRISON, true);
                    summoned->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                    break;
                case NPC_KILJAEDEN:
                    summoned->CastSpell(summoned, SPELL_REBIRTH, false);
                    break;
                case NPC_THE_CORE_OF_ENTROPIUS:
                    summoned->SetDisableGravity(true);
                    summoned->CastSpell(summoned, SPELL_ENTROPIUS_BODY, true);
                    epilogueCoreGUID = summoned->GetGUID();
                    break;
            }
            summons.Summon(summoned);
        }

        // Two groups of eight on both sides of the portal, the numbers are an estimate
        void SummonSoldier()
        {
            float const side = epilogueSoldiers % 2 ? 1.0f : -1.0f;
            float const lateral = side * (7.0f + 2.5f * ((epilogueSoldiers / 2) % 4));
            float const forward = epilogueSoldiers < 8 ? 3.0f : 0.5f;
            float const o = EpiloguePortal.GetOrientation();
            Position dest(EpiloguePortal.GetPositionX() + std::cos(o) * forward - std::sin(o) * lateral, EpiloguePortal.GetPositionY() + std::sin(o) * forward + std::cos(o) * lateral, EpiloguePortal.GetPositionZ(), o);
            dest.m_positionZ = me->GetMap()->GetHeight(me->GetPhaseShift(), dest.GetPositionX(), dest.GetPositionY(), dest.GetPositionZ() + 5.0f, true, 12.0f);

            if (Creature* soldier = me->SummonCreature(NPC_SHATTERED_SUN_SOLDIER, EpiloguePortal, TEMPSUMMON_MANUAL_DESPAWN, 0))
            {
                soldier->SetWalk(true);
                soldier->GetMotionMaster()->MovePoint(0, dest);
            }
        }

        static bool IsEpilogueGuest(Creature const* creature)
        {
            return creature->GetEntry() == NPC_PROPHET || creature->GetEntry() == NPC_LIADRIN || creature->GetEntry() == NPC_SHATTERED_SUN_SOLDIER;
        }

        void UpdateEpilogue(uint32 diff)
        {
            epilogue.Update(diff);

            while (uint32 eventId = epilogue.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_EPILOGUE_KALECGOS:
                        if (Creature* kalecgos = instance->GetCreature(DATA_KALECGOS_KJ))
                        {
                            kalecgos->AI()->Talk(SAY_KALECGOS_GOODBYE);
                            kalecgos->DespawnOrUnsummon(20s);
                        }
                        epilogue.ScheduleEvent(EVENT_EPILOGUE_PORTAL, 43s);
                        epilogue.ScheduleEvent(EVENT_EPILOGUE_SOLDIERS, 45s);
                        epilogue.ScheduleEvent(EVENT_EPILOGUE_LEADERS, 67s);
                        epilogue.ScheduleEvent(EVENT_EPILOGUE_SPEECH, 72s);
                        break;
                    case EVENT_EPILOGUE_PORTAL:
                        me->SummonCreature(NPC_SHATTRATH_PORTAL, EpiloguePortal, TEMPSUMMON_MANUAL_DESPAWN, 0);
                        break;
                    case EVENT_EPILOGUE_SOLDIERS:
                        SummonSoldier();
                        if (++epilogueSoldiers < 16)
                            epilogue.Repeat(1s);
                        break;
                    case EVENT_EPILOGUE_LEADERS:
                        if (Creature* velen = me->SummonCreature(NPC_PROPHET, EpiloguePortal, TEMPSUMMON_MANUAL_DESPAWN, 0))
                        {
                            velen->SetWalk(true);
                            velen->GetMotionMaster()->MovePoint(0, EpilogueVelen);
                        }
                        if (Creature* liadrin = me->SummonCreature(NPC_LIADRIN, EpiloguePortal, TEMPSUMMON_MANUAL_DESPAWN, 0))
                        {
                            liadrin->SetWalk(true);
                            liadrin->GetMotionMaster()->MovePoint(0, EpilogueLiadrin);
                        }
                        break;
                    case EVENT_EPILOGUE_SPEECH:
                    {
                        // All have reached their places and look at the Sunwell
                        if (!epilogueSpeech)
                            for (ObjectGuid const& guid : summons)
                                if (Creature* creature = ObjectAccessor::GetCreature(*me, guid))
                                    if (IsEpilogueGuest(creature))
                                        creature->SetFacingTo(EpiloguePortal.GetOrientation());

                        EpilogueSpeech const& speech = EpilogueSpeeches[epilogueSpeech];
                        if (Creature* speaker = me->FindNearestCreature(speech.creature, 100.0f))
                            speaker->AI()->Talk(speech.textid);

                        if (speech.creature == NPC_PROPHET)
                        {
                            switch (speech.textid)
                            {
                                case SAY_VELEN_3:
                                    epilogue.ScheduleEvent(EVENT_EPILOGUE_CORE, 13s);
                                    epilogue.ScheduleEvent(EVENT_EPILOGUE_BEAM, 14s);
                                    epilogue.ScheduleEvent(EVENT_EPILOGUE_BEAM_END, 21s);
                                    break;
                                case SAY_VELEN_6:
                                    epilogue.ScheduleEvent(EVENT_EPILOGUE_CORE_FALL, 4500ms);
                                    epilogue.ScheduleEvent(EVENT_EPILOGUE_IGNITION, 14500ms);
                                    break;
                                case SAY_VELEN_9:
                                    epilogue.ScheduleEvent(EVENT_EPILOGUE_LEAVE, 5s);
                                    break;
                                default:
                                    break;
                            }
                        }

                        if (++epilogueSpeech < std::size(EpilogueSpeeches))
                            epilogue.Repeat(speech.next);
                        break;
                    }
                    case EVENT_EPILOGUE_CORE:
                        if (Creature* core = me->SummonCreature(NPC_THE_CORE_OF_ENTROPIUS, EpilogueCore, TEMPSUMMON_MANUAL_DESPAWN, 0))
                            core->GetMotionMaster()->MovePoint(0, EpilogueCore.GetPositionX(), EpilogueCore.GetPositionY(), EpilogueCoreHoverZ, false);
                        break;
                    case EVENT_EPILOGUE_BEAM:
                        if (Creature* velen = me->FindNearestCreature(NPC_PROPHET, 100.0f))
                            velen->CastSpell(nullptr, SPELL_CALL_ENTROPIUS, true);
                        break;
                    case EVENT_EPILOGUE_BEAM_END:
                        if (Creature* velen = me->FindNearestCreature(NPC_PROPHET, 100.0f))
                            velen->InterruptNonMeleeSpells(true);
                        break;
                    case EVENT_EPILOGUE_CORE_FALL:
                        if (Creature* core = ObjectAccessor::GetCreature(*me, epilogueCoreGUID))
                        {
                            core->CastSpell(core, SPELL_ENTROPIUS_PURIFIED, true);
                            core->GetMotionMaster()->MovePoint(0, EpilogueCore.GetPositionX(), EpilogueCore.GetPositionY(), EpilogueCoreWellZ, false);
                        }
                        break;
                    case EVENT_EPILOGUE_IGNITION:
                        // The light stays, and the core with it
                        if (Creature* core = ObjectAccessor::GetCreature(*me, epilogueCoreGUID))
                        {
                            core->RemoveAurasDueToSpell(SPELL_ENTROPIUS_BODY);
                            core->CastSpell(core, SPELL_SUNWELL_IGNITION, true);
                        }
                        break;
                    case EVENT_EPILOGUE_LEAVE:
                        for (ObjectGuid const& guid : summons)
                        {
                            Creature* creature = ObjectAccessor::GetCreature(*me, guid);
                            if (!creature || !IsEpilogueGuest(creature))
                                continue;

                            creature->GetMotionMaster()->MovePoint(1, EpiloguePortal);
                            creature->DespawnOrUnsummon(Milliseconds(uint32(creature->GetExactDist2d(EpiloguePortal) / 2.5f * 1000.0f) + 200));
                        }
                        epilogue.ScheduleEvent(EVENT_EPILOGUE_END, 12s);
                        break;
                    case EVENT_EPILOGUE_END:
                        summons.DespawnEntry(NPC_SHATTRATH_PORTAL);
                        break;
                    default:
                        break;
                }
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (instance->GetBossState(DATA_KILJAEDEN) == DONE)
            {
                UpdateEpilogue(diff);
                return;
            }

            if (bResetRequested)
                Reset();

            if (uiRandomSayTimer < diff)
            {
                if (instance->GetBossState(DATA_MURU) != DONE && instance->GetBossState(DATA_KILJAEDEN) == NOT_STARTED)
                    Talk(SAY_KJ_OFFCOMBAT);
                uiRandomSayTimer = urand(300000, 900000);
            } else uiRandomSayTimer -= diff;

            if (!bSummonedDeceivers)
            {
                for (uint8 i = 0; i < 3; ++i)
                    me->SummonCreature(NPC_HAND_OF_THE_DECEIVER, DeceiverLocations[i], TEMPSUMMON_DEAD_DESPAWN, 0);

                DoSpawnCreature(NPC_ANVEENA,  0, 0, 40, 0, TEMPSUMMON_DEAD_DESPAWN, 0);
                DoCast(me, SPELL_ANVEENA_ENERGY_DRAIN);
                SummonOrbs();
                bSummonedDeceivers = true;
            }

            if (deceiverDeathCount > 2 && phase == PHASE_DECEIVERS)
            {
                me->RemoveAurasDueToSpell(SPELL_ANVEENA_ENERGY_DRAIN);
                phase = PHASE_NORMAL;
                me->SummonCreature(NPC_KALECGOS_KJ, KalecgosLocation, TEMPSUMMON_MANUAL_DESPAWN, 0);
                DoSpawnCreature(NPC_KILJAEDEN, 0, 0, 0, 0, TEMPSUMMON_MANUAL_DESPAWN, 0);
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<npc_kiljaeden_controllerAI>(creature);
    }
};

//AI for Kil'jaeden
class boss_kiljaeden : public CreatureScript
{
public:
    boss_kiljaeden() : CreatureScript("boss_kiljaeden") { }

    struct boss_kiljaedenAI : public ScriptedAI
    {
        boss_kiljaedenAI(Creature* creature) : ScriptedAI(creature), summons(me)
        {
            Initialize();
            instance = creature->GetInstanceScript();
            EmergeTimer = 6000;

            SetCombatMovement(false);
        }

        void Initialize()
        {
            events.Reset();
            Phase = PHASE_NORMAL;
            Speech = 0;
            LastSpeech = 0;
            IsInDarkness = false;
            WaitsForSpikes = false;
        }

        InstanceScript* instance;
        SummonList summons;
        EventMap events;

        uint8 Phase;
        uint8 Speech;
        uint8 LastSpeech;
        uint32 EmergeTimer;

        /* Boolean */
        bool IsInDarkness;
        bool WaitsForSpikes;

        void InitializeAI() override
        {
            // Not attackable until he has emerged from the Sunwell
            me->SetReactState(REACT_PASSIVE);
        }

        void Reset() override
        {
            Initialize();

            me->SetFloatValue(UNIT_FIELD_COMBATREACH, 12);
            summons.DespawnAll();
        }

        void JustSummoned(Creature* summoned) override
        {
            if (summoned->GetEntry() == NPC_ARMAGEDDON_TARGET)
            {
                summoned->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                summoned->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        //      summoned->SetVisibility(VISIBILITY_OFF);  //with this we cant see the armageddon visuals
            }
            else
                summoned->SetLevel(me->getLevel());

            summoned->SetFaction(me->GetFaction());
            summons.Summon(summoned);
        }

        void JustDied(Unit* /*killer*/) override
        {
            events.Reset();
            Talk(SAY_KJ_DEATH);
            summons.DespawnAll();
            instance->SetBossState(DATA_KILJAEDEN, DONE);

            if (Creature* controller = instance->GetCreature(DATA_KILJAEDEN_CONTROLLER))
                controller->AI()->DoAction(ACTION_KILJAEDEN_DIED);
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER)
                Talk(SAY_KJ_SLAY);
        }

        void EnterEvadeMode(EvadeReason why) override
        {
            ScriptedAI::EnterEvadeMode(why);

            summons.DespawnAll();

            // Reset the controller
            if (Creature* pControl = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_KILJAEDEN_CONTROLLER)))
                ENSURE_AI(npc_kiljaeden_controller::npc_kiljaeden_controllerAI, pControl->AI())->Reset();
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            DoZoneInCombat();

            StartSpeech(0, 1);
            events.ScheduleEvent(EVENT_SOUL_FLAY, 6s);
            events.ScheduleEvent(EVENT_LEGION_LIGHTNING, 9s); // estimate
            events.ScheduleEvent(EVENT_FIRE_BLOOM, 13500ms);
            events.ScheduleEvent(EVENT_SHIELD_ORBS, 35s);
        }

        void StartSpeech(uint8 first, uint8 last)
        {
            Speech = first;
            LastSpeech = last;
            events.RescheduleEvent(EVENT_SPEECH, Speeches[Speech].timer);
        }

        void EnterNextPhase()
        {
            ++Phase;
            bool const lastPhase = Phase == PHASE_SACRIFICE;

            // Everything starts again after the Shadow Spikes
            WaitsForSpikes = true;
            events.Reset();
            events.ScheduleEvent(EVENT_SHADOW_SPIKE, 3s);
            events.ScheduleEvent(EVENT_SOUL_FLAY, lastPhase ? 39s : 34s);
            events.ScheduleEvent(EVENT_EMPOWER_ORBS, lastPhase ? 48s : 39s);
            events.ScheduleEvent(EVENT_LEGION_LIGHTNING, lastPhase ? 49s : 47500ms);
            events.ScheduleEvent(EVENT_FLAME_DART, lastPhase ? 69s : 54s);
            events.ScheduleEvent(EVENT_FIRE_BLOOM, lastPhase ? 74s : 58500ms);
            events.ScheduleEvent(EVENT_DARKNESS, lastPhase ? 55500ms : 79s);
            if (!lastPhase)
                events.ScheduleEvent(EVENT_SHIELD_ORBS, 35s);
            if (Phase >= PHASE_ARMAGEDDON)
                events.ScheduleEvent(EVENT_ARMAGEDDON, 30s);

            switch (Phase)
            {
                case PHASE_DARKNESS:
                    StartSpeech(2, 4);
                    break;
                case PHASE_ARMAGEDDON:
                    StartSpeech(5, 7);
                    break;
                default:
                    StartSpeech(8, 13);
                    break;
            }

            CastSinisterReflection();
        }

        // A limit that is reached during the Darkness or the Shadow Spikes waits for their end
        void CheckPhase()
        {
            if (IsInDarkness || WaitsForSpikes || me->HasAura(SPELL_SHADOW_SPIKE))
                return;

            if ((Phase == PHASE_NORMAL && HealthBelowPct(85)) || (Phase == PHASE_DARKNESS && HealthBelowPct(55)) || (Phase == PHASE_ARMAGEDDON && HealthBelowPct(25)))
                EnterNextPhase();
        }

        void CastSinisterReflection()
        {
            Talk(SAY_KJ_REFLECTION);

            // Four copies of the same player
            Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100, true, true, -SPELL_VENGEANCE_OF_THE_BLUE_FLIGHT);
            if (!target)
                return;

            for (uint8 i = 0; i < 4; ++i)
            {
                if (Creature* pSinisterReflection = me->SummonCreature(NPC_SINISTER_REFLECTION, target->GetPosition(), TEMPSUMMON_CORPSE_DESPAWN, 0))
                {
                    pSinisterReflection->SetDisplayId(target->GetDisplayId());
                    pSinisterReflection->AI()->AttackStart(target);
                }
            }
        }

        void ExecuteEvent(uint32 eventId)
        {
            bool const lastPhase = Phase == PHASE_SACRIFICE;

            switch (eventId)
            {
                case EVENT_SPEECH:
                {
                    if (Creature* speaker = ObjectAccessor::GetCreature(*me, instance->GetGuidData(Speeches[Speech].creature)))
                        speaker->AI()->Talk(Speeches[Speech].textid);

                    if (Speeches[Speech].creature == DATA_KILJAEDEN && Speeches[Speech].textid == SAY_KJ_PHASE5)
                        if (Creature* anveena = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_ANVEENA)))
                        {
                            anveena->CastSpell(me, SPELL_SACRIFICE_OF_ANVEENA, true);
                            anveena->DespawnOrUnsummon(3s);
                        }

                    if (Speech < LastSpeech)
                    {
                        ++Speech;
                        events.ScheduleEvent(EVENT_SPEECH, Speeches[Speech].timer);
                    }
                    return;
                }
                case EVENT_SHIELD_ORBS:
                    for (uint8 i = 1; i < Phase; ++i)
                    {
                        float sx, sy;
                        sx = ShieldOrbLocations[0][0] + std::sin(ShieldOrbLocations[i][0]);
                        sy = ShieldOrbLocations[0][1] + std::sin(ShieldOrbLocations[i][1]);
                        me->SummonCreature(NPC_SHIELD_ORB, sx, sy, SHIELD_ORB_Z, 0, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 45000);
                    }
                    events.Repeat(30s, 60s);
                    return;
                case EVENT_EMPOWER_ORBS:
                    if (Creature* pKalec = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_KALECGOS_KJ)))
                        ENSURE_AI(boss_kalecgos_kj::boss_kalecgos_kjAI, pKalec->AI())->EmpowerOrb(lastPhase);
                    return;
                case EVENT_ARMAGEDDON:
                    // Goes on during the Darkness in the last phase only
                    if (!IsInDarkness || lastPhase)
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100, true, true, -SPELL_VENGEANCE_OF_THE_BLUE_FLIGHT))
                            me->SummonCreature(NPC_ARMAGEDDON_TARGET, target->GetPositionX(), target->GetPositionY(), target->GetPositionZ(), 0, TEMPSUMMON_TIMED_DESPAWN, 15000);
                    events.Repeat(2s);
                    return;
                case EVENT_DARKNESS_END:
                    IsInDarkness = false;
                    DoCastAOE(SPELL_DARKNESS_OF_A_THOUSAND_SOULS_DAMAGE);
                    Talk(SAY_KJ_DARKNESS);
                    return;
                default:
                    break;
            }

            // The great spells break off the Soul Flay, the others have to wait for the end of his current spell
            if (eventId == EVENT_SHADOW_SPIKE || eventId == EVENT_DARKNESS)
                me->InterruptSpell(CURRENT_CHANNELED_SPELL);
            if (me->IsNonMeleeSpellCast(false))
            {
                events.Repeat(250ms);
                return;
            }

            SpellCastResult result = SPELL_CAST_OK;
            Milliseconds next = 0ms;
            switch (eventId)
            {
                case EVENT_SOUL_FLAY:
                    DoCastVictim(SPELL_SOUL_FLAY_SLOW, false);
                    result = DoCastVictim(SPELL_SOUL_FLAY, false);
                    next = 3500ms;
                    break;
                case EVENT_LEGION_LIGHTNING:
                    result = SPELL_FAILED_BAD_TARGETS;
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 50, true, true, -SPELL_VENGEANCE_OF_THE_BLUE_FLIGHT))
                        result = DoCast(target, SPELL_LEGION_LIGHTNING, false);
                    next = lastPhase ? 24s : 15s;
                    break;
                case EVENT_FIRE_BLOOM:
                    result = DoCastAOE(SPELL_FIRE_BLOOM, false);
                    next = lastPhase ? 25s : 18s;
                    break;
                case EVENT_FLAME_DART:
                    result = DoCastAOE(SPELL_FLAME_DART, false);
                    next = lastPhase ? 25s : 18500ms;
                    break;
                case EVENT_SHADOW_SPIKE:
                    result = DoCastAOE(SPELL_SHADOW_SPIKE, false);
                    if (result == SPELL_CAST_OK)
                    {
                        WaitsForSpikes = false;
                        return;
                    }
                    break;
                case EVENT_DARKNESS:
                    result = DoCastAOE(SPELL_DARKNESS_OF_A_THOUSAND_SOULS, false);
                    if (result == SPELL_CAST_OK)
                    {
                        Talk(EMOTE_KJ_DARKNESS);
                        IsInDarkness = true;
                        events.ScheduleEvent(EVENT_DARKNESS_END, 8750ms);
                    }
                    next = lastPhase ? 25s : 45s;
                    break;
                default:
                    return;
            }

            // The spells share a short category cooldown
            events.Repeat(result == SPELL_CAST_OK ? next : 500ms);
        }

        void UpdateAI(uint32 diff) override
        {
            if (EmergeTimer)
            {
                if (EmergeTimer > diff)
                {
                    EmergeTimer -= diff;
                    return;
                }

                EmergeTimer = 0;
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                me->SetReactState(REACT_AGGRESSIVE);
                DoZoneInCombat();
                if (!me->IsInCombat())
                {
                    EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                    return;
                }
            }

            if (!UpdateVictim())
                return;

            CheckPhase();
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
                ExecuteEvent(eventId);

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<boss_kiljaedenAI>(creature);
    }
};

//AI for Hand of the Deceiver
class npc_hand_of_the_deceiver : public CreatureScript
{
public:
    npc_hand_of_the_deceiver() : CreatureScript("npc_hand_of_the_deceiver") { }

    struct npc_hand_of_the_deceiverAI : public ScriptedAI
    {
        npc_hand_of_the_deceiverAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
            instance = creature->GetInstanceScript();
        }

        void Initialize()
        {
            /// @todo Timers!
            ShadowBoltVolleyTimer = urand(8000, 14000); // So they don't all cast it in the same moment.
            FelfirePortalTimer = 20000;
        }

        InstanceScript* instance;

        uint32 ShadowBoltVolleyTimer;
        uint32 FelfirePortalTimer;

        void Reset() override
        {
            Initialize();
            instance->SetBossState(DATA_KILJAEDEN, NOT_STARTED);
        }

        void JustSummoned(Creature* summoned) override
        {
            summoned->SetFaction(me->GetFaction());
            summoned->SetLevel(me->getLevel());
        }

        void EnterEvadeMode(EvadeReason why) override
        {
            ScriptedAI::EnterEvadeMode(why);

            // All of them have to be defeated in one attempt
            if (Creature* controller = instance->GetCreature(DATA_KILJAEDEN_CONTROLLER))
                controller->AI()->DoAction(ACTION_DECEIVER_EVADED);
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            instance->SetBossState(DATA_KILJAEDEN, IN_PROGRESS);
            if (Creature* pControl = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_KILJAEDEN_CONTROLLER)))
                pControl->AI()->DoAction(ACTION_DECEIVER_ENGAGED);

            me->InterruptNonMeleeSpells(true);
        }

        void JustDied(Unit* /*killer*/) override
        {
            if (Creature* pControl = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_KILJAEDEN_CONTROLLER)))
                ++(ENSURE_AI(npc_kiljaeden_controller::npc_kiljaeden_controllerAI, pControl->AI())->deceiverDeathCount);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!me->IsInCombat() && !me->HasUnitState(UNIT_STATE_CASTING))
                DoCast(me, SPELL_SHADOW_CHANNELING);

            if (!UpdateVictim())
                return;

            // Gain Shadow Infusion at 20% health
            if (HealthBelowPct(20) && !me->HasAura(SPELL_SHADOW_INFUSION))
                DoCast(me, SPELL_SHADOW_INFUSION, true);

            // Shadow Bolt Volley - Shoots Shadow Bolts at all enemies within 30 yards, for ~2k Shadow damage.
            if (ShadowBoltVolleyTimer <= diff)
            {
                DoCastVictim(SPELL_SHADOW_BOLT_VOLLEY);
                ShadowBoltVolleyTimer = 12000;
            }
            else
                ShadowBoltVolleyTimer -= diff;

            // Felfire Portal - Creatres a portal, that spawns Volatile Felfire Fiends, which do suicide bombing.
            if (FelfirePortalTimer <= diff)
            {
                if (Creature* pPortal = DoSpawnCreature(NPC_FELFIRE_PORTAL, 0, 0, 0, 0, TEMPSUMMON_TIMED_DESPAWN, 20000))
                    for (ThreatReference const* ref : me->GetThreatManager().GetUnsortedThreatList())
                        AddThreat(ref->GetVictim(), 1.0f, pPortal);
                FelfirePortalTimer = 20000;
            } else FelfirePortalTimer -= diff;

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<npc_hand_of_the_deceiverAI>(creature);
    }
};

//AI for Felfire Portal
class npc_felfire_portal : public CreatureScript
{
public:
    npc_felfire_portal() : CreatureScript("npc_felfire_portal") { }

    struct npc_felfire_portalAI : public ScriptedAI
    {
        npc_felfire_portalAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
            SetCombatMovement(false);
        }

        void Initialize()
        {
            uiSpawnFiendTimer = 5000;
        }

        uint32 uiSpawnFiendTimer;

        void Reset() override
        {
            Initialize();
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE|UNIT_FLAG_NON_ATTACKABLE);
        }

        void JustSummoned(Creature* summoned) override
        {
            summoned->SetFaction(me->GetFaction());
            summoned->SetLevel(me->getLevel());
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            if (uiSpawnFiendTimer <= diff)
            {
                if (Creature* pFiend = DoSpawnCreature(NPC_VOLATILE_FELFIRE_FIEND, 0, 0, 0, 0, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 20000))
                    AddThreat(SelectTarget(SELECT_TARGET_RANDOM, 0), 100000.0f, pFiend);
                uiSpawnFiendTimer = urand(4000, 8000);
            } else uiSpawnFiendTimer -= diff;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<npc_felfire_portalAI>(creature);
    }
};

//AI for Felfire Fiend
class npc_volatile_felfire_fiend : public CreatureScript
{
public:
    npc_volatile_felfire_fiend() : CreatureScript("npc_volatile_felfire_fiend") { }

    struct npc_volatile_felfire_fiendAI : public ScriptedAI
    {
        npc_volatile_felfire_fiendAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
        }

        void Initialize()
        {
            uiExplodeTimer = 2000;
            bLockedTarget = false;
        }

        uint32 uiExplodeTimer;

        bool bLockedTarget;

        void Reset() override
        {
            Initialize();
        }

        void DamageTaken(Unit* /*done_by*/, uint32 &damage) override
        {
            if (damage > me->GetHealth())
                DoCast(me, SPELL_FELFIRE_FISSION, true);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            if (!bLockedTarget)
            {
                AddThreat(me->GetVictim(), 10000000.0f);
                bLockedTarget = true;
            }

            if (uiExplodeTimer)
            {
                if (uiExplodeTimer <= diff)
                    uiExplodeTimer = 0;
                else uiExplodeTimer -= diff;
            }
            else if (me->IsWithinDistInMap(me->GetVictim(), 3)) // Explode if it's close enough to it's target
            {
                DoCastVictim(SPELL_FELFIRE_FISSION);
                me->KillSelf();
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<npc_volatile_felfire_fiendAI>(creature);
    }
};

//AI for Armageddon target
class npc_armageddon : public CreatureScript
{
public:
    npc_armageddon() : CreatureScript("npc_armageddon") { }

    struct npc_armageddonAI : public ScriptedAI
    {
        npc_armageddonAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
            SetCombatMovement(false);
        }

        void Initialize()
        {
            spell = 0;
            uiTimer = 0;
        }

        uint8 spell;
        uint32 uiTimer;

        void Reset() override
        {
            Initialize();
        }

        void UpdateAI(uint32 diff) override
        {
            if (uiTimer <= diff)
            {
                switch (spell)
                {
                    case 0:
                        DoCast(me, SPELL_ARMAGEDDON_VISUAL, true);
                        ++spell;
                        break;
                    case 1:
                        DoCast(me, SPELL_ARMAGEDDON_VISUAL2, true);
                        uiTimer = 9000;
                        ++spell;
                        break;
                    case 2:
                        DoCast(me, SPELL_ARMAGEDDON_TRIGGER, true);
                        ++spell;
                        uiTimer = 5000;
                        break;
                    case 3:
                        me->KillSelf();
                        me->DespawnOrUnsummon();
                        break;
                }
            } else uiTimer -=diff;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<npc_armageddonAI>(creature);
    }
};

//AI for Shield Orbs
class npc_shield_orb : public CreatureScript
{
public:
    npc_shield_orb() : CreatureScript("npc_shield_orb") { }

    struct npc_shield_orbAI : public ScriptedAI
    {
        npc_shield_orbAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
            instance = creature->GetInstanceScript();
            x = 0.f;
            y = 0.f;
        }

        void Initialize()
        {
            bPointReached = true;
            uiTimer = urand(500, 1000);
            uiCheckTimer = 1000;
            r = 17;
            c = 0;
            mx = ShieldOrbLocations[0][0];
            my = ShieldOrbLocations[0][1];
            bClockwise = roll_chance_i(50);
        }

        InstanceScript* instance;

        bool bPointReached;
        bool bClockwise;
        uint32 uiTimer;
        uint32 uiCheckTimer;
        float x, y, r, c, mx, my;

        void Reset() override
        {
            me->SetDisableGravity(true);
            Initialize();
        }

        void UpdateAI(uint32 diff) override
        {
            if (bPointReached)
            {
                if (bClockwise)
                {
                    y = my - r * std::sin(c);
                    x = mx - r * std::cos(c);
                }
                else
                {
                    y = my + r * std::sin(c);
                    x = mx + r * std::cos(c);
                }
                bPointReached = false;
                uiCheckTimer = 1000;
                me->GetMotionMaster()->MovePoint(1, x, y, SHIELD_ORB_Z);
                c += float(M_PI)/32;
                if (c >= 2 * float(M_PI)) c = 0;
            }
            else
            {
                if (uiCheckTimer <= diff)
                {
                    DoTeleportTo(x, y, SHIELD_ORB_Z);
                    bPointReached = true;
                }
                else uiCheckTimer -= diff;
            }

            if (uiTimer <= diff)
            {
                if (Unit* random = ObjectAccessor::GetPlayer(*me, instance->GetGuidData(DATA_PLAYER_GUID)))
                    DoCast(random, SPELL_SHADOW_BOLT, false);
                uiTimer = urand(500, 1000);
            } else uiTimer -= diff;
        }

        void MovementInform(uint32 type, uint32 /*id*/) override
        {
            if (type != POINT_MOTION_TYPE)
                return;

            bPointReached = true;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<npc_shield_orbAI>(creature);
    }
};

//AI for Sinister Reflection
class npc_sinster_reflection : public CreatureScript
{
public:
    npc_sinster_reflection() : CreatureScript("npc_sinster_reflection") { }

    struct npc_sinster_reflectionAI : public ScriptedAI
    {
        npc_sinster_reflectionAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
        }

        void Initialize()
        {
            uiTimer[0] = 0;
            uiTimer[1] = 0;
            uiTimer[2] = 0;
            victimClass = 0;
        }

        uint8 victimClass;
        uint32 uiTimer[3];

        void Reset() override
        {
            Initialize();
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            if ((victimClass == 0) && me->GetVictim())
            {
                victimClass = me->EnsureVictim()->getClass();
                switch (victimClass)
                {
                    case CLASS_DRUID:
                        break;
                    case CLASS_HUNTER:
                        // Their shots need some distance
                        me->GetMotionMaster()->MoveChase(me->GetVictim(), 12.0f);
                        break;
                    case CLASS_MAGE:
                        break;
                    case CLASS_WARLOCK:
                        break;
                    case CLASS_WARRIOR:
                        me->SetCanDualWield(true);
                        break;
                    case CLASS_PALADIN:
                        break;
                    case CLASS_PRIEST:
                        break;
                    case CLASS_SHAMAN:
                        me->SetCanDualWield(true);
                        break;
                    case CLASS_ROGUE:
                        me->SetCanDualWield(true);
                        break;
                }
            }

            switch (victimClass)
            {
                case CLASS_DRUID:
                    if (uiTimer[1] <= diff)
                    {
                        DoCastVictim(SPELL_SR_MOONFIRE, false);
                        uiTimer[1] = urand(2000, 4000);
                    }
                    DoMeleeAttackIfReady();
                    break;
                case CLASS_HUNTER:
                    if (me->IsWithinMeleeRange(me->GetVictim()))
                    {
                        if (uiTimer[0] <= diff)
                        {
                            DoCastVictim(SPELL_SR_WING_CLIP, false);
                            uiTimer[0] = urand(6000, 8000);
                        }
                        DoMeleeAttackIfReady();
                        break;
                    }
                    if (uiTimer[1] <= diff)
                    {
                        DoCastVictim(SPELL_SR_MULTI_SHOT, false);
                        uiTimer[1] = urand(8000, 10000);
                    }
                    if (uiTimer[2] <= diff)
                    {
                        DoCastVictim(SPELL_SR_SHOOT, false);
                        uiTimer[2] = urand(4000, 6000);
                    }
                    break;
                case CLASS_MAGE:
                    if (uiTimer[1] <= diff)
                    {
                        DoCastVictim(SPELL_SR_FIREBALL, false);
                        uiTimer[1] = urand(2000, 4000);
                    }
                    DoMeleeAttackIfReady();
                    break;
                case CLASS_WARLOCK:
                    if (uiTimer[1] <= diff)
                    {
                        DoCastVictim(SPELL_SR_SHADOW_BOLT, false);
                        uiTimer[1] = urand(3000, 5000);
                    }
                    if (uiTimer[2] <= diff)
                    {
                        DoCast(SelectTarget(SELECT_TARGET_RANDOM, 0, 100, true), SPELL_SR_CURSE_OF_AGONY, true);
                        uiTimer[2] = urand(2000, 4000);
                    }
                    DoMeleeAttackIfReady();
                    break;
                case CLASS_WARRIOR:
                    if (uiTimer[1] <= diff)
                    {
                        DoCastVictim(SPELL_SR_WHIRLWIND, false);
                        uiTimer[1] = urand(9000, 11000);
                    }
                    DoMeleeAttackIfReady();
                    break;
                case CLASS_PALADIN:
                    if (uiTimer[1] <= diff)
                    {
                        DoCastVictim(SPELL_SR_HAMMER_OF_JUSTICE, false);
                        uiTimer[1] = urand(6000, 8000);
                    }
                    if (uiTimer[2] <= diff)
                    {
                        DoCastVictim(SPELL_SR_HOLY_SHOCK, false);
                        uiTimer[2] = urand(2000, 4000);
                    }
                    DoMeleeAttackIfReady();
                    break;
                case CLASS_PRIEST:
                    if (uiTimer[1] <= diff)
                    {
                        DoCastVictim(SPELL_SR_HOLY_SMITE, false);
                        uiTimer[1] = urand(4000, 6000);
                    }
                    if (uiTimer[2] <= diff)
                    {
                        DoCast(me, SPELL_SR_RENEW, false);
                        uiTimer[2] = urand(6000, 8000);
                    }
                    DoMeleeAttackIfReady();
                    break;
                case CLASS_SHAMAN:
                    if (uiTimer[1] <= diff)
                    {
                        DoCastVictim(SPELL_SR_EARTH_SHOCK, false);
                        uiTimer[1] = urand(4000, 6000);
                    }
                    DoMeleeAttackIfReady();
                    break;
                case CLASS_ROGUE:
                    if (uiTimer[1] <= diff)
                    {
                        DoCastVictim(SPELL_SR_HEMORRHAGE, true);
                        uiTimer[1] = urand(4000, 6000);
                    }
                    DoMeleeAttackIfReady();
                    break;
            }
            // The timers of spells that wait for a better distance must not wrap around
            for (uint8 i = 0; i < 3; ++i)
                uiTimer[i] = uiTimer[i] > diff ? uiTimer[i] - diff : 0;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<npc_sinster_reflectionAI>(creature);
    }
};

// 45641 - Fire Bloom
class spell_kiljaeden_fire_bloom : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target)
        {
            Unit const* unit = target->ToUnit();
            return !unit || unit->HasAura(SPELL_POSSESS_DRAKE_IMMUNE);
        });

        if (targets.size() > 5)
            Trinity::Containers::RandomResize(targets, 5);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_kiljaeden_fire_bloom::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 45680 - Shadow Bolt
class spell_kiljaeden_shield_orb_shadow_bolt : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (targets.size() > 1)
            Trinity::Containers::RandomResize(targets, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_kiljaeden_shield_orb_shadow_bolt::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// 46680 - Shadow Spike
class spell_kiljaeden_shadow_spike : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SHADOW_SPIKE_MISSILE });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Creature* caster = GetTarget()->ToCreature();
        if (!caster || !caster->IsAIEnabled())
            return;

        if (Unit* target = caster->AI()->SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true, true, -SPELL_VENGEANCE_OF_THE_BLUE_FLIGHT))
            caster->CastSpell(target, SPELL_SHADOW_SPIKE_MISSILE, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_kiljaeden_shadow_spike::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 45839 - Vengeance of the Blue Flight
class spell_kiljaeden_vengeance_of_the_blue_flight : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_POSSESS_DRAKE_IMMUNE });
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* caster = GetCaster())
            caster->CastSpell(caster, SPELL_POSSESS_DRAKE_IMMUNE, true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* caster = GetCaster())
        {
            caster->RemoveAurasDueToSpell(SPELL_VENGEANCE_OF_THE_BLUE_FLIGHT);
            caster->RemoveAurasDueToSpell(SPELL_POSSESS_DRAKE_IMMUNE);
        }

        if (Creature* dragon = GetTarget()->ToCreature())
            dragon->DespawnOrUnsummon(1ms);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_kiljaeden_vengeance_of_the_blue_flight::HandleApply, EFFECT_0, SPELL_AURA_MOD_POSSESS, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_kiljaeden_vengeance_of_the_blue_flight::HandleRemove, EFFECT_0, SPELL_AURA_MOD_POSSESS, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_boss_kiljaeden()
{
    using namespace SunwellPlateau;
    using namespace SunwellPlateau::KilJaeden;
    new go_orb_of_the_blue_flight();
    new boss_kalecgos_kj();
    new boss_kiljaeden();
    new npc_kiljaeden_controller();
    new npc_hand_of_the_deceiver();
    new npc_felfire_portal();
    new npc_volatile_felfire_fiend();
    new npc_armageddon();
    new npc_shield_orb();
    new npc_sinster_reflection();
    RegisterSpellScript(spell_kiljaeden_fire_bloom);
    RegisterSpellScript(spell_kiljaeden_shield_orb_shadow_bolt);
    RegisterSpellScript(spell_kiljaeden_shadow_spike);
    RegisterSpellScript(spell_kiljaeden_vengeance_of_the_blue_flight);
}
