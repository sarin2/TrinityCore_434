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
#include "Creature.h"
#include "CreatureAI.h"
#include "EventMap.h"
#include "InstanceScript.h"
#include "Map.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "temple_of_ahnqiraj.h"
#include <unordered_set>

namespace TempleOfAhnqiraj
{
ObjectData const creatureData[] =
{
    { BOSS_VEM,         DATA_VEM            },
    { BOSS_KRI,         DATA_KRI            },
    { BOSS_YAUJ,        DATA_YAUJ           },
    { BOSS_VEKLOR,      DATA_VEKLOR         },
    { BOSS_VEKNILASH,   DATA_VEKNILASH      },
    { BOSS_VISCIDUS,    DATA_VISCIDUS       },
    { BOSS_SARTURA,     DATA_SARTURA        },
    { BOSS_OURO,        DATA_OURO           },
    { NPC_MASTERS_EYE,  DATA_MASTERS_EYE    },
    { 0,                0                   } // END
};

DoorData const doorData[] =
{
    { AQ40_DOOR_1, DATA_SARTURA,       DOOR_TYPE_PASSAGE },
    { AQ40_DOOR_1, DATA_HUHURAN,       DOOR_TYPE_PASSAGE },
    { AQ40_DOOR_2, DATA_TWIN_EMPERORS, DOOR_TYPE_PASSAGE },
    { AQ40_DOOR_3, DATA_SKERAM,        DOOR_TYPE_PASSAGE },
    { 0,           0,                  DOOR_TYPE_ROOM    } // END
};

enum TwinEmperorsIntro
{
    SAY_EYE_INTRO           = 0,
    SAY_VEKLOR_INTRO_1      = 2,
    SAY_VEKLOR_INTRO_2      = 3,
    SAY_VEKLOR_INTRO_3      = 4,
    SAY_VEKNILASH_INTRO_1   = 2,
    SAY_VEKNILASH_INTRO_2   = 3,
    SAY_VEKNILASH_INTRO_3   = 4,

    EVENT_TWINS_INTRO_1     = 1,
    EVENT_TWINS_INTRO_2     = 2,
    EVENT_TWINS_INTRO_3     = 3,
    EVENT_TWINS_INTRO_4     = 4,
    EVENT_TWINS_INTRO_5     = 5,
    EVENT_TWINS_INTRO_6     = 6
};

enum EncounterCredit
{
    SPELL_ACHIEVEMENT       = 72959 // credit of the bug trio, whoever of them dies last
};

class instance_temple_of_ahnqiraj : public InstanceMapScript
{
    public:
        instance_temple_of_ahnqiraj() : InstanceMapScript(AQ40ScriptName, 531) { }

        struct instance_temple_of_ahnqiraj_InstanceMapScript : public InstanceScript
        {
            instance_temple_of_ahnqiraj_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                LoadObjectData(creatureData, nullptr);
                SetBossNumber(EncounterCount);
                LoadDoorData(doorData);

                _respawnBugTrio = false;
                _respawnOuro = false;
                _cthunPhase = 0;
            }

            void Load(char const* data) override
            {
                InstanceScript::Load(data);

                // The battle begins with all three of them, also when it was left after the death of one
                if (GetBossState(DATA_BUG_TRIO) != DONE)
                    instance->SpawnGroupSpawn(SPAWN_GROUP_BUG_TRIO, true);
                if (GetBossState(DATA_OURO) != DONE)
                    instance->SpawnGroupSpawn(SPAWN_GROUP_OURO, true);
            }

            void OnCreatureCreate(Creature* creature) override
            {
                InstanceScript::OnCreatureCreate(creature);

                switch (creature->GetEntry())
                {
                    case NPC_YAUJ_BROOD:
                        _yaujBroodGUIDs.insert(creature->GetGUID());
                        break;
                    case NPC_QIRAJI_SCARAB:
                    case NPC_QIRAJI_SCORPION:
                        // The twins bring the dead ones back all the time, they are no source of endless reputation
                        if (_killedBugs.count(creature->GetSpawnId()))
                            creature->SetDisableReputationGain(true);
                        break;
                    case NPC_ANUBISATH_WARRIOR:
                    case NPC_ANUBISATH_SWARMGUARD:
                        // The Anubisath Defenders call helpers as long as the battle lasts
                        if (creature->IsSummon())
                        {
                            creature->SetDisableReputationGain(true);
                            creature->SetLootMode(0);
                        }
                        break;
                    default:
                        break;
                }
            }

            void OnUnitDeath(Unit* unit) override
            {
                if (unit->GetEntry() == NPC_QIRAJI_SCARAB || unit->GetEntry() == NPC_QIRAJI_SCORPION)
                    _killedBugs.insert(unit->ToCreature()->GetSpawnId());
            }

            void OnCreatureRemove(Creature* creature) override
            {
                InstanceScript::OnCreatureRemove(creature);

                if (creature->GetEntry() == NPC_YAUJ_BROOD)
                    _yaujBroodGUIDs.erase(creature->GetGUID());
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                switch (type)
                {
                    case DATA_BUG_TRIO:
                        if (state == NOT_STARTED)
                            _respawnBugTrio = true;
                        else if (state == DONE)
                            UpdateEncounterStateForSpellCast(SPELL_ACHIEVEMENT, nullptr);
                        break;
                    case DATA_OURO:
                        if (state == NOT_STARTED)
                            _respawnOuro = true;
                        break;
                    default:
                        break;
                }

                return true;
            }

            void Update(uint32 diff) override
            {
                if (_respawnBugTrio)
                {
                    _respawnBugTrio = false;
                    if (GetBossState(DATA_BUG_TRIO) != DONE)
                        instance->SpawnGroupSpawn(SPAWN_GROUP_BUG_TRIO, true);

                    GuidSet const brood = _yaujBroodGUIDs;
                    for (ObjectGuid const& guid : brood)
                        if (Creature* creature = instance->GetCreature(guid))
                            creature->DespawnOrUnsummon();
                }

                if (_respawnOuro)
                {
                    _respawnOuro = false;
                    if (GetBossState(DATA_OURO) != DONE)
                        instance->SpawnGroupSpawn(SPAWN_GROUP_OURO, true);
                }

                if (!_events.Empty())
                    UpdateTwinsIntro(diff);
            }

            uint32 GetData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_CTHUN_PHASE:
                        return _cthunPhase;
                    default:
                        return 0;
                }
                return 0;
            }


            void SetData(uint32 type, uint32 data) override
            {
                switch (type)
                {
                     case DATA_CTHUN_PHASE:
                         _cthunPhase = data;
                         break;
                     case DATA_TWINS_INTRO:
                         StartTwinsIntro();
                         break;
                     default:
                         break;
                }
            }
            private:
                void StartTwinsIntro()
                {
                    if (GetBossState(DATA_TWIN_EMPERORS) != NOT_STARTED)
                        return;

                    if (Creature* eye = GetCreature(DATA_MASTERS_EYE))
                    {
                        if (Player* player = eye->SelectNearestPlayer(150.0f))
                            eye->SetFacingToObject(player);
                        if (eye->IsAIEnabled())
                            eye->AI()->Talk(SAY_EYE_INTRO);
                    }

                    // The pauses between the lines are estimated, they have no voice
                    _events.ScheduleEvent(EVENT_TWINS_INTRO_1, 4s);
                    _events.ScheduleEvent(EVENT_TWINS_INTRO_2, 9s);
                    _events.ScheduleEvent(EVENT_TWINS_INTRO_3, 14s);
                    _events.ScheduleEvent(EVENT_TWINS_INTRO_4, 17s);
                    _events.ScheduleEvent(EVENT_TWINS_INTRO_5, 20s);
                    _events.ScheduleEvent(EVENT_TWINS_INTRO_6, 23s);
                }

                void UpdateTwinsIntro(uint32 diff)
                {
                    if (GetBossState(DATA_TWIN_EMPERORS) != NOT_STARTED)
                    {
                        _events.Reset();
                        return;
                    }

                    _events.Update(diff);
                    switch (_events.ExecuteEvent())
                    {
                        case EVENT_TWINS_INTRO_1:
                            TalkTwin(DATA_VEKLOR, SAY_VEKLOR_INTRO_1);
                            break;
                        case EVENT_TWINS_INTRO_2:
                            TalkTwin(DATA_VEKNILASH, SAY_VEKNILASH_INTRO_1);
                            break;
                        case EVENT_TWINS_INTRO_3:
                            TalkTwin(DATA_VEKLOR, SAY_VEKLOR_INTRO_2);
                            break;
                        case EVENT_TWINS_INTRO_4:
                            TalkTwin(DATA_VEKNILASH, SAY_VEKNILASH_INTRO_2);
                            break;
                        case EVENT_TWINS_INTRO_5:
                            TalkTwin(DATA_VEKLOR, SAY_VEKLOR_INTRO_3);
                            break;
                        case EVENT_TWINS_INTRO_6:
                            TalkTwin(DATA_VEKNILASH, SAY_VEKNILASH_INTRO_3);
                            break;
                        default:
                            break;
                    }
                }

                void TalkTwin(uint32 data, uint8 textGroup)
                {
                    if (Creature* emperor = GetCreature(data))
                        if (emperor->IsAlive() && emperor->IsAIEnabled())
                            emperor->AI()->Talk(textGroup);
                }

                EventMap _events;
                GuidSet _yaujBroodGUIDs;
                std::unordered_set<ObjectGuid::LowType> _killedBugs;
                bool _respawnBugTrio;
                bool _respawnOuro;
                uint8 _cthunPhase;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_temple_of_ahnqiraj_InstanceMapScript(map);
        }
};

// 4047
class at_twin_emperors_intro : public OnlyOnceAreaTriggerScript
{
    public:
        at_twin_emperors_intro() : OnlyOnceAreaTriggerScript("at_twin_emperors_intro") { }

        bool _OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/) override
        {
            if (InstanceScript* instance = player->GetInstanceScript())
                instance->SetData(DATA_TWINS_INTRO, 1);
            return true;
        }
};

enum Spells
{
    SPELL_ITCH_HIVEZARA         = 25185,
    SPELL_HIVEZARA_CATALYST     = 25187,
    SPELL_VEKNISS_CATALYST      = 26078
};

enum Creatures
{
    NPC_VEKNISS_DRONE           = 15300
};

// 25185, 26077 - Itch
class spell_ahnqiraj_itch : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_HIVEZARA_CATALYST, SPELL_VEKNISS_CATALYST });
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        if (Unit* caster = GetCaster())
            caster->CastSpell(GetTarget(), GetId() == SPELL_ITCH_HIVEZARA ? SPELL_HIVEZARA_CATALYST : SPELL_VEKNISS_CATALYST, true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_ahnqiraj_itch::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 25153 - Aggro Drones
class spell_temple_of_ahnqiraj_aggro_drones : public SpellScript
{
    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Creature* drone = GetHitCreature();
        Unit* victim = GetCaster()->GetVictim();
        if (drone && victim && drone->GetEntry() == NPC_VEKNISS_DRONE && drone->IsAIEnabled() && !drone->IsInCombat())
            drone->AI()->AttackStart(victim);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_temple_of_ahnqiraj_aggro_drones::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 26552 - Nullify
class spell_temple_of_ahnqiraj_nullify : public SpellScript
{
    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        // the stun and the immunity come from the spell data, the health loss does not
        if (GetHitUnit()->IsAlive())
            GetHitUnit()->SetHealth(1);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_temple_of_ahnqiraj_nullify::HandleHit, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }
};

}

void AddSC_instance_temple_of_ahnqiraj()
{
    using namespace TempleOfAhnqiraj;
    new instance_temple_of_ahnqiraj();
    new at_twin_emperors_intro();
    RegisterSpellScript(spell_ahnqiraj_itch);
    RegisterSpellScript(spell_temple_of_ahnqiraj_aggro_drones);
    RegisterSpellScript(spell_temple_of_ahnqiraj_nullify);
}
