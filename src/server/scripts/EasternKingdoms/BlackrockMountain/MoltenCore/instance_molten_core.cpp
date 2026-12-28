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
#include "Creature.h"
#include "CreatureAI.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "molten_core.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace MoltenCore
{
Position const MajodoSummonPos   = { 737.850f, -1145.35f, -120.288f, 4.71368f };
Position const RagnarosTelePos   = { 829.159f, -815.773f, -228.972f, 5.30500f };
Position const RagnarosSummonPos = { 838.510f, -829.840f, -232.000f, 2.00000f };

ObjectData const creatureData[] =
{
    { NPC_GOLEMAGG_THE_INCINERATOR, BOSS_GOLEMAGG_THE_INCINERATOR             },
    { NPC_MAJORDOMO_EXECUTUS,       BOSS_MAJORDOMO_EXECUTUS                   },
    { 0,                            0                                         } // END
};

ObjectData const gameObjectData[] =
{
    { GO_RUNE_OF_KORO,              uint32(DATA_RUNE) + BOSS_SULFURON_HARBINGER       },
    { GO_RUNE_OF_ZETH,              uint32(DATA_RUNE) + BOSS_BARON_GEDDON             },
    { GO_RUNE_OF_MAZJ,              uint32(DATA_RUNE) + BOSS_SHAZZRAH                 },
    { GO_RUNE_OF_THERI,             uint32(DATA_RUNE) + BOSS_GOLEMAGG_THE_INCINERATOR },
    { GO_RUNE_OF_BLAZ,              uint32(DATA_RUNE) + BOSS_GARR                     },
    { GO_RUNE_OF_KRESS,             uint32(DATA_RUNE) + BOSS_MAGMADAR                 },
    { GO_RUNE_OF_MOHN,              uint32(DATA_RUNE) + BOSS_GEHENNAS                 },
    { 0,                            0                                                 } // END
};

class instance_molten_core : public InstanceMapScript
{
    public:
        instance_molten_core() : InstanceMapScript(MCScriptName, 409) { }

        struct instance_molten_core_InstanceMapScript : public InstanceScript
        {
            instance_molten_core_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(MAX_ENCOUNTER);
                LoadObjectData(creatureData, gameObjectData);
                _executusSchedule = false;
                _cacheOpened = false;
                _ragnarosAddDeaths = 0;
            }

            void OnPlayerEnter(Player* /*player*/) override
            {
                if (_executusSchedule)
                    SummonMajordomoExecutus();
            }

            void OnGameObjectCreate(GameObject* go) override
            {
                InstanceScript::OnGameObjectCreate(go);

                switch (go->GetEntry())
                {
                    case GO_CACHE_OF_THE_FIRELORD:
                        _cacheOfTheFirelordGUID = go->GetGUID();
                        // stays until somebody opens it
                        if (GetBossState(BOSS_MAJORDOMO_EXECUTUS) == DONE && !_cacheOpened)
                            go->SetRespawnTime(7 * DAY);
                        break;
                    case GO_RUNE_OF_KORO:
                    case GO_RUNE_OF_ZETH:
                    case GO_RUNE_OF_MAZJ:
                    case GO_RUNE_OF_THERI:
                    case GO_RUNE_OF_BLAZ:
                    case GO_RUNE_OF_KRESS:
                    case GO_RUNE_OF_MOHN:
                        for (ObjectData const& rune : gameObjectData)
                            if (rune.entry == go->GetEntry() && GetBossState(rune.type - DATA_RUNE) == DONE)
                                DouseRune(go);
                        break;
                    default:
                        break;
                }
            }

            // the fire of a rune goes out when its boss is dead
            static void DouseRune(GameObject* rune)
            {
                rune->SetGoState(GO_STATE_ACTIVE);
                if (GameObject* circle = rune->GetLinkedTrap())
                    circle->DespawnOrUnsummon();
            }

            void SetData(uint32 type, uint32 data) override
            {
                if (type == DATA_CACHE_OPENED && !_cacheOpened)
                {
                    _cacheOpened = true;
                    SaveToDB();
                }

                if (type == DATA_RAGNAROS_ADDS)
                {
                    if (data == 1)
                        ++_ragnarosAddDeaths;
                    else if (data == 0)
                        _ragnarosAddDeaths = 0;
                }
            }

            uint32 GetData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_RAGNAROS_ADDS:
                        return _ragnarosAddDeaths;
                }

                return 0;
            }

            bool SetBossState(uint32 bossId, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(bossId, state))
                    return false;

                // Lucifron guards no rune
                if (state == DONE && bossId > BOSS_LUCIFRON && bossId < BOSS_MAJORDOMO_EXECUTUS)
                {
                    if (GameObject* rune = GetGameObject(DATA_RUNE + bossId))
                        DouseRune(rune);

                    if (CheckMajordomoExecutus())
                    {
                        SummonMajordomoExecutus();
                        if (Creature* majordomo = GetCreature(BOSS_MAJORDOMO_EXECUTUS))
                            majordomo->AI()->DoAction(ACTION_MAJORDOMO_APPEARS);
                    }
                }

                if (bossId == BOSS_MAJORDOMO_EXECUTUS && state == DONE)
                    DoRespawnGameObject(_cacheOfTheFirelordGUID, 7 * DAY);

                return true;
            }

            void SummonMajordomoExecutus()
            {
                _executusSchedule = false;
                if (GetCreature(BOSS_MAJORDOMO_EXECUTUS))
                    return;

                bool const defeated = GetBossState(BOSS_MAJORDOMO_EXECUTUS) == DONE;
                if (TempSummon* summon = instance->SummonCreature(NPC_MAJORDOMO_EXECUTUS, defeated ? RagnarosTelePos : MajodoSummonPos))
                {
                    // he is summoned once, his grid has to stay loaded also when nobody is near
                    summon->setActive(true);
                    if (defeated)
                        summon->AI()->DoAction(ACTION_START_RAGNAROS_ALT);
                }
            }

            bool CheckMajordomoExecutus() const
            {
                if (GetBossState(BOSS_RAGNAROS) == DONE)
                    return false;

                for (uint8 i = BOSS_MAGMADAR; i < BOSS_MAJORDOMO_EXECUTUS; ++i)
                    if (GetBossState(i) != DONE)
                        return false;

                return true;
            }

            void WriteSaveDataMore(std::ostringstream& data) override
            {
                data << uint32(_cacheOpened) << ' ';
            }

            void ReadSaveDataMore(std::istringstream& data) override
            {
                // older saves do not know whether the chest was opened
                uint32 opened;
                _cacheOpened = data >> opened ? opened != 0 : GetBossState(BOSS_MAJORDOMO_EXECUTUS) == DONE;

                if (CheckMajordomoExecutus())
                    _executusSchedule = true;
            }

        private:
            ObjectGuid _cacheOfTheFirelordGUID;
            bool  _executusSchedule;
            bool  _cacheOpened;
            uint8 _ragnarosAddDeaths;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_molten_core_InstanceMapScript(map);
        }
};

// 179703 - Cache of the Firelord
struct go_mc_cache_of_the_firelord : public GameObjectAI
{
    go_mc_cache_of_the_firelord(GameObject* go) : GameObjectAI(go) { }

    void OnLootStateChanged(uint32 state, Unit* /*unit*/) override
    {
        if (state == GO_ACTIVATED)
            if (InstanceScript* instance = me->GetInstanceScript())
                instance->SetData(DATA_CACHE_OPENED, 1);
    }
};

enum CoreHound
{
    EMOTE_COLLAPSE          = 0,
    EMOTE_REIGNITE          = 1,

    SPELL_SERRATED_BITE     = 19771,
    SPELL_PLAY_DEAD         = 19822,

    EVENT_SERRATED_BITE     = 1,
    EVENT_REIGNITE          = 2
};

// 11671 - Core Hound
// the hounds of a pack (creature_formations) stay dead only when all of them are down
struct npc_mc_core_hound : public ScriptedAI
{
    npc_mc_core_hound(Creature* creature) : ScriptedAI(creature), _smoldering(false) { }

    void Reset() override
    {
        _events.Reset();
        if (_smoldering)
            Reignite();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_SERRATED_BITE, 5s, 8s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_smoldering)
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth() || !HasFightingPackMember())
            return;

        damage = me->GetHealth() - 1;
        _smoldering = true;
        _events.Reset();
        Talk(EMOTE_COLLAPSE);
        me->RemoveAllAurasOnDeath();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        DoCastSelf(SPELL_PLAY_DEAD, true);
        _events.ScheduleEvent(EVENT_REIGNITE, 10s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        if (HasFightingPackMember())
            return;

        for (Creature* hound : GetPack())
            if (hound->IsAlive() && IsSmoldering(hound))
                hound->KillSelf();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_smoldering)
        {
            _events.Update(diff);
            if (_events.ExecuteEvent() == EVENT_REIGNITE)
            {
                Reignite();
                Talk(EMOTE_REIGNITE);
                _events.ScheduleEvent(EVENT_SERRATED_BITE, 5s, 8s);
            }
            return;
        }

        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_SERRATED_BITE)
        {
            DoCastVictim(SPELL_SERRATED_BITE);
            _events.ScheduleEvent(EVENT_SERRATED_BITE, 16s, 20s);
        }

        DoMeleeAttackIfReady();
    }

private:
    void Reignite()
    {
        _smoldering = false;
        me->RemoveAurasDueToSpell(SPELL_PLAY_DEAD);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetFullHealth();
    }

    static bool IsSmoldering(Creature const* hound)
    {
        npc_mc_core_hound const* ai = dynamic_cast<npc_mc_core_hound const*>(hound->AI());
        return ai && ai->_smoldering;
    }

    std::vector<Creature*> GetPack() const
    {
        std::vector<Creature*> pack;
        std::list<Creature*> hounds;
        me->GetCreatureListWithEntryInGrid(hounds, me->GetEntry(), 150.0f);
        for (Creature* hound : hounds)
            if (hound != me && me->GetFormation() && hound->GetFormation() == me->GetFormation())
                pack.push_back(hound);
        return pack;
    }

    bool HasFightingPackMember() const
    {
        for (Creature* hound : GetPack())
            if (hound->IsAlive() && hound->IsEngaged() && !IsSmoldering(hound))
                return true;
        return false;
    }

    EventMap _events;
    bool _smoldering;
};

// 19636 - Fire Blossom
class spell_mc_fire_blossom : public AuraScript
{
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        // the aura is on the Firewalker, its missiles are meant for his enemies
        PreventDefaultAction();

        Creature* target = GetTarget()->ToCreature();
        if (!target || !target->IsAIEnabled())
            return;

        if (Unit* victim = target->AI()->SelectTarget(SELECT_TARGET_RANDOM, 0, 40.0f, true))
            target->CastSpell(victim, GetSpellInfo()->Effects[aurEff->GetEffIndex()].TriggerSpell, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_mc_fire_blossom::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};
}

void AddSC_instance_molten_core()
{
    using namespace MoltenCore;
    new instance_molten_core();
    RegisterGameObjectAI(go_mc_cache_of_the_firelord);
    RegisterCreatureAI(npc_mc_core_hound);
    RegisterSpellScript(spell_mc_fire_blossom);
}
