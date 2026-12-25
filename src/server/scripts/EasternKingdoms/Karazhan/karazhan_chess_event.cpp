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
 * Chess Event: the players take control of the pieces of their faction and have to defeat the king of Medivh.
 * The board has 8 rows (from the human to the orc side) with 8 columns each.
 */

#include "ScriptMgr.h"
#include "Containers.h"
#include "GridNotifiers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellHistory.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "karazhan.h"
#include <array>
#include <cmath>
#include <limits>

namespace Karazhan::ChessEvent
{
enum Texts
{
    EMOTE_MEDIVH_CHEATS             = 0
};

enum Spells
{
    // Players
    SPELL_CONTROL_PIECE             = 30019,
    SPELL_RECENTLY_IN_GAME          = 30529,

    // All pieces
    SPELL_MELEE_DAMAGE              = 32247,

    // Human pieces
    SPELL_HEROIC_BLOW               = 37406,
    SPELL_SHIELD_BLOCK              = 37414,
    SPELL_GEYSER                    = 37427,
    SPELL_WATER_SHIELD              = 37432,
    SPELL_SMASH                     = 37453,
    SPELL_STOMP                     = 37498,
    SPELL_HEALING                   = 37455,
    SPELL_HOLY_LANCE                = 37459,
    SPELL_ELEMENTAL_BLAST           = 37462,
    SPELL_RAIN_OF_FIRE              = 37465,
    SPELL_HEROISM                   = 37471,
    SPELL_SWEEP                     = 37474,

    // Orc pieces
    SPELL_VICIOUS_STRIKE            = 37413,
    SPELL_WEAPON_DEFLECTION         = 37416,
    SPELL_HELLFIRE                  = 37428,
    SPELL_FIRE_SHIELD               = 37434,
    SPELL_BITE                      = 37454,
    SPELL_HOWL                      = 37502,
    SPELL_SHADOW_MEND               = 37456,
    SPELL_SHADOW_SPEAR              = 37461,
    SPELL_FIREBALL                  = 37463,
    SPELL_POISON_CLOUD              = 37469,
    SPELL_BLOODLUST                 = 37472,
    SPELL_CLEAVE                    = 37476,

    // Echo of Medivh
    SPELL_FULL_HEAL_HORDE           = 39334,
    SPELL_FULL_HEAL_ALLIANCE        = 39335,
    SPELL_HAND_OF_MEDIVH            = 39339,
    SPELL_FURY_OF_MEDIVH            = 39383
};

enum Sounds
{
    SOUND_GAME_BEGIN                = 10338,
    SOUND_PAWN_TAKEN                = 10339,    // three variants
    SOUND_PAWN_LOST                 = 10342,    // three variants
    SOUND_ROOK_TAKEN                = 10345,
    SOUND_ROOK_LOST                 = 10346,
    SOUND_BISHOP_TAKEN              = 10347,
    SOUND_BISHOP_LOST               = 10348,
    SOUND_KNIGHT_TAKEN              = 10349,
    SOUND_KNIGHT_LOST               = 10350,
    SOUND_QUEEN_TAKEN               = 10351,
    SOUND_QUEEN_LOST                = 10352,
    SOUND_MEDIVH_CHECK              = 10353,
    SOUND_PLAYER_CHECK              = 10354,
    SOUND_MEDIVH_CHECKMATE          = 10355,
    SOUND_PLAYER_CHECKMATE          = 10356,
    SOUND_MEDIVH_CHEATS             = 10357     // three variants
};

enum Creatures
{
    NPC_HUMAN_FOOTMAN               = 17211,
    NPC_CONJURED_WATER_ELEMENTAL    = 21160,
    NPC_HUMAN_CHARGER               = 21664,
    NPC_HUMAN_CLERIC                = 21682,
    NPC_HUMAN_CONJURER              = 21683,
    NPC_KING_LLANE                  = 21684,

    NPC_ORC_GRUNT                   = 17469,
    NPC_SUMMONED_DAEMON             = 21726,
    NPC_ORC_NECROLYTE               = 21747,
    NPC_ORC_WOLF                    = 21748,
    NPC_ORC_WARLOCK                 = 21750,
    NPC_WARCHIEF_BLACKHAND          = 21752,

    NPC_SIDELINE_STALKER            = 22519,
    NPC_FURY_OF_MEDIVH              = 22521
};

enum Events
{
    EVENT_MOVE_PIECE                = 1,
    EVENT_CHEAT,
    EVENT_CHECK_PLAYERS,
    EVENT_RESET_BOARD
};

enum class ChessSide : uint8
{
    Alliance,
    Horde
};

enum class ChessRank : uint8
{
    Pawn,
    Rook,
    Knight,
    Bishop,
    Queen,
    King
};

enum class AbilityType : uint8
{
    Front,              // Enemies in front of the piece
    Around,             // Enemies around the piece
    EnemyTarget,        // A single enemy
    Nearby,             // The closest enemy
    Defense,            // The piece itself while it is fighting
    Heal,               // An injured ally
    Rally               // Allies around the piece
};

struct ChessAbility
{
    uint32 SpellId;
    AbilityType Type;
    float Range;
};

uint8 constexpr MAX_CHESS_ABILITIES = 2;

struct ChessPieceInfo
{
    uint32 Entry;
    ChessSide Side;
    ChessRank Rank;
    float MoveRange;
    float PreferredRange;
    int32 MeleeDamage;
    uint32 GossipMenuId;
    ChessAbility Abilities[MAX_CHESS_ABILITIES];
};

ChessPieceInfo const ChessPieces[] =
{
    { NPC_HUMAN_FOOTMAN,            ChessSide::Alliance, ChessRank::Pawn,   8.f,  8.f,  1000, 7413, { { SPELL_HEROIC_BLOW,     AbilityType::Front,       8.f  }, { SPELL_SHIELD_BLOCK,      AbilityType::Defense, 8.f  } } },
    { NPC_CONJURED_WATER_ELEMENTAL, ChessSide::Alliance, ChessRank::Rook,   8.f,  8.f,  3000, 8345, { { SPELL_GEYSER,          AbilityType::Around,      9.f  }, { SPELL_WATER_SHIELD,      AbilityType::Defense, 8.f  } } },
    { NPC_HUMAN_CHARGER,            ChessSide::Alliance, ChessRank::Knight, 15.f, 8.f,  3000, 8346, { { SPELL_SMASH,           AbilityType::Front,       8.f  }, { SPELL_STOMP,             AbilityType::Front,   10.f } } },
    { NPC_HUMAN_CLERIC,             ChessSide::Alliance, ChessRank::Bishop, 8.f,  18.f, 2000, 8347, { { SPELL_HEALING,         AbilityType::Heal,        25.f }, { SPELL_HOLY_LANCE,        AbilityType::Front,   18.f } } },
    { NPC_HUMAN_CONJURER,           ChessSide::Alliance, ChessRank::Queen,  20.f, 18.f, 2000, 8348, { { SPELL_ELEMENTAL_BLAST, AbilityType::EnemyTarget, 20.f }, { SPELL_RAIN_OF_FIRE,      AbilityType::Nearby,  25.f } } },
    { NPC_KING_LLANE,               ChessSide::Alliance, ChessRank::King,   8.f,  8.f,  4000, 8349, { { SPELL_HEROISM,         AbilityType::Rally,       8.f  }, { SPELL_SWEEP,             AbilityType::Around,  10.f } } },
    { NPC_ORC_GRUNT,                ChessSide::Horde,    ChessRank::Pawn,   8.f,  8.f,  1000, 8354, { { SPELL_VICIOUS_STRIKE,  AbilityType::Front,       8.f  }, { SPELL_WEAPON_DEFLECTION, AbilityType::Defense, 8.f  } } },
    { NPC_SUMMONED_DAEMON,          ChessSide::Horde,    ChessRank::Rook,   8.f,  8.f,  3000, 8355, { { SPELL_HELLFIRE,        AbilityType::Around,      9.f  }, { SPELL_FIRE_SHIELD,       AbilityType::Defense, 8.f  } } },
    { NPC_ORC_WOLF,                 ChessSide::Horde,    ChessRank::Knight, 15.f, 8.f,  3000, 8366, { { SPELL_BITE,            AbilityType::Front,       8.f  }, { SPELL_HOWL,              AbilityType::Front,   10.f } } },
    { NPC_ORC_NECROLYTE,            ChessSide::Horde,    ChessRank::Bishop, 8.f,  18.f, 2000, 8362, { { SPELL_SHADOW_MEND,     AbilityType::Heal,        25.f }, { SPELL_SHADOW_SPEAR,      AbilityType::Front,   18.f } } },
    { NPC_ORC_WARLOCK,              ChessSide::Horde,    ChessRank::Queen,  20.f, 18.f, 2000, 8367, { { SPELL_FIREBALL,        AbilityType::EnemyTarget, 20.f }, { SPELL_POISON_CLOUD,      AbilityType::Nearby,  25.f } } },
    { NPC_WARCHIEF_BLACKHAND,       ChessSide::Horde,    ChessRank::King,   8.f,  8.f,  4000, 8368, { { SPELL_BLOODLUST,       AbilityType::Rally,       8.f  }, { SPELL_CLEAVE,            AbilityType::Around,  10.f } } }
};

ChessPieceInfo const& GetPieceInfo(uint32 entry)
{
    for (ChessPieceInfo const& info : ChessPieces)
        if (info.Entry == entry)
            return info;

    return ChessPieces[0];
}

int32 constexpr BOARD_SIZE = 8;
float constexpr BOARD_HEIGHT = 220.75f;
float constexpr BOARD_VISIBILITY = 120.f;
float constexpr CONTACT_RANGE = 8.f;            // Includes the diagonal neighbours
Seconds constexpr PIECE_ATTACK_INTERVAL = 3s;

// Position of the first square and the distance to the next row and column
float constexpr BOARD_ORIGIN_X = -11108.1f;
float constexpr BOARD_ORIGIN_Y = -1873.0f;
float constexpr ROW_X = 4.343f;
float constexpr ROW_Y = 3.461f;
float constexpr COLUMN_X = 3.486f;
float constexpr COLUMN_Y = -4.399f;

struct ChessSquare
{
    int32 Row = 0;
    int32 Column = 0;

    bool operator==(ChessSquare const& other) const { return Row == other.Row && Column == other.Column; }
    bool IsOnBoard() const { return Row >= 0 && Row < BOARD_SIZE && Column >= 0 && Column < BOARD_SIZE; }

    Position GetCenter() const
    {
        return { BOARD_ORIGIN_X + Row * ROW_X + Column * COLUMN_X, BOARD_ORIGIN_Y + Row * ROW_Y + Column * COLUMN_Y, BOARD_HEIGHT, 0.f };
    }

    static ChessSquare FromPosition(Position const& position)
    {
        float const x = position.GetPositionX() - BOARD_ORIGIN_X;
        float const y = position.GetPositionY() - BOARD_ORIGIN_Y;
        float constexpr determinant = ROW_X * COLUMN_Y - ROW_Y * COLUMN_X;
        return { int32(std::lround((x * COLUMN_Y - y * COLUMN_X) / determinant)), int32(std::lround((y * ROW_X - x * ROW_Y) / determinant)) };
    }
};

struct npc_echo_of_medivh;

struct npc_chess_piece : public ScriptedAI
{
    npc_chess_piece(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _info(GetPieceInfo(creature->GetEntry())),
        _playing(false), _captured(false), _leaveBoardTimer(0), _attackTimer(0), _abilityTimer(0) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->setRegeneratingHealth(false);
        _square = ChessSquare::FromPosition(me->GetHomePosition());
    }

    // The pieces only act on the orders of the players and of Medivh
    void AttackStart(Unit* /*target*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void OnCharmed(bool /*isNew*/) override { }

    bool GossipHello(Player* player) override;
    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override;
    void DamageTaken(Unit* attacker, uint32& damage) override;
    void UpdateAI(uint32 diff) override;

    Creature* GetUnit() const { return me; }
    ChessPieceInfo const& GetInfo() const { return _info; }
    ChessSquare const& GetSquare() const { return _square; }
    bool IsOnBoard() const { return !_captured; }
    bool IsMoving() const { return me->GetMotionMaster()->GetCurrentMovementGeneratorType() == POINT_MOTION_TYPE; }

    void StartGame()
    {
        _playing = true;
        _attackTimer = PIECE_ATTACK_INTERVAL;
        _abilityTimer = Milliseconds(urand(4000, 10000));
    }

    void StopGame()
    {
        _playing = false;
        ReleaseControl();
        me->InterruptNonMeleeSpells(true);
        me->CombatStop(true);
    }

    void ReturnToStart()
    {
        _playing = false;
        _captured = false;
        ReleaseControl();
        me->RemoveAllAuras();
        me->CombatStop(true);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetFullHealth();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        _square = ChessSquare::FromPosition(me->GetHomePosition());
        me->NearTeleportTo(me->GetHomePosition());
    }

    void MoveToSquare(ChessSquare const& square)
    {
        _square = square;
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(0, _square.GetCenter(), false);
    }

    npc_echo_of_medivh* GetMedivh() const;
    npc_chess_piece* GetClosestEnemy(float range, bool inFront) const;

private:
    void ReleaseControl()
    {
        me->RemoveAurasDueToSpell(SPELL_CONTROL_PIECE);
    }

    bool UseAbility();
    void LeaveBoard();

    InstanceScript* _instance;
    ChessPieceInfo const& _info;
    ChessSquare _square;
    bool _playing;
    bool _captured;
    Milliseconds _leaveBoardTimer;
    Milliseconds _attackTimer;
    Milliseconds _abilityTimer;
};

using ChessPieceList = std::vector<npc_chess_piece*>;

struct npc_echo_of_medivh : public ScriptedAI
{
    npc_echo_of_medivh(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _summons(creature),
        _running(false), _resetPending(false), _medivhPlays(false), _playerSide(ChessSide::Alliance), _checkAnnounced{ }, _capturedCount{ } { }

    ChessPieceList GetPieces() const
    {
        ChessPieceList pieces;
        for (ObjectGuid const& guid : _pieces)
            if (Creature* creature = ObjectAccessor::GetCreature(*me, guid))
                if (npc_chess_piece* piece = dynamic_cast<npc_chess_piece*>(creature->AI()))
                    pieces.push_back(piece);

        return pieces;
    }

    ChessPieceList GetPiecesOnBoard(ChessSide side) const
    {
        ChessPieceList pieces = GetPieces();
        Trinity::Containers::EraseIf(pieces, [side](npc_chess_piece const* piece) { return !piece->IsOnBoard() || piece->GetInfo().Side != side; });
        return pieces;
    }

    bool IsSquareFree(ChessSquare const& square) const
    {
        if (!square.IsOnBoard())
            return false;

        for (npc_chess_piece const* piece : GetPieces())
            if (piece->IsOnBoard() && piece->GetSquare() == square)
                return false;

        return true;
    }

    bool IsPlayerSide(ChessSide side) const { return !_medivhPlays || side == _playerSide; }

    bool CanControl(Player const* player, npc_chess_piece const* piece) const
    {
        if (!player->IsAlive() || player->GetCharmedGUID() || player->HasAura(SPELL_RECENTLY_IN_GAME) || piece->GetUnit()->IsCharmed() || !piece->IsOnBoard())
            return false;

        if (_running)
            return IsPlayerSide(piece->GetInfo().Side);

        // The game begins with the king. Players may play against each other once Medivh is defeated
        if (piece->GetInfo().Rank != ChessRank::King || _resetPending)
            return false;

        return _instance->GetBossState(DATA_CHESS) == DONE || piece->GetInfo().Side == GetSideOf(player);
    }

    void TakeControl(Player* player, npc_chess_piece* piece)
    {
        if (!CanControl(player, piece))
            return;

        if (!_running)
            StartGame(GetSideOf(player));

        player->CastSpell(piece->GetUnit(), SPELL_CONTROL_PIECE, true);
    }

    void HandleKingDamaged(npc_chess_piece const* king)
    {
        bool& announced = _checkAnnounced[AsUnderlyingType(king->GetInfo().Side)];
        if (!_medivhPlays || announced || king->GetUnit()->GetHealthPct() > 50.f)
            return;

        announced = true;
        me->PlayDirectSound(king->GetInfo().Side == _playerSide ? SOUND_MEDIVH_CHECK : SOUND_PLAYER_CHECK);
    }

    void HandlePieceCaptured(npc_chess_piece const* piece)
    {
        if (!_running)
            return;

        if (piece->GetInfo().Rank == ChessRank::King)
        {
            EndGame(piece->GetInfo().Side == ChessSide::Alliance ? ChessSide::Horde : ChessSide::Alliance);
            return;
        }

        if (!_medivhPlays)
            return;

        bool const taken = piece->GetInfo().Side == _playerSide;
        switch (piece->GetInfo().Rank)
        {
            case ChessRank::Pawn:
                me->PlayDirectSound((taken ? SOUND_PAWN_TAKEN : SOUND_PAWN_LOST) + urand(0, 2));
                break;
            case ChessRank::Rook:
                me->PlayDirectSound(taken ? SOUND_ROOK_TAKEN : SOUND_ROOK_LOST);
                break;
            case ChessRank::Knight:
                me->PlayDirectSound(taken ? SOUND_KNIGHT_TAKEN : SOUND_KNIGHT_LOST);
                break;
            case ChessRank::Bishop:
                me->PlayDirectSound(taken ? SOUND_BISHOP_TAKEN : SOUND_BISHOP_LOST);
                break;
            case ChessRank::Queen:
                me->PlayDirectSound(taken ? SOUND_QUEEN_TAKEN : SOUND_QUEEN_LOST);
                break;
            default:
                break;
        }
    }

    // Captured pieces are lined up next to the board
    Position GetSidelinePosition(ChessSide side)
    {
        std::vector<Creature*> stalkers;
        me->GetCreatureListWithEntryInGrid(stalkers, NPC_SIDELINE_STALKER, BOARD_VISIBILITY);
        Trinity::Containers::EraseIf(stalkers, [side](Creature const* stalker)
        {
            return (stalker->GetPositionY() > BOARD_ORIGIN_Y) != (side == ChessSide::Horde);
        });

        if (stalkers.empty())
            return me->GetPosition();

        std::sort(stalkers.begin(), stalkers.end(), [](Creature const* left, Creature const* right) { return left->GetSpawnId() < right->GetSpawnId(); });
        return stalkers[_capturedCount[AsUnderlyingType(side)]++ % stalkers.size()]->GetPosition();
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MOVE_PIECE:
                    MovePiece();
                    _events.Repeat(4s, 6s);
                    break;
                case EVENT_CHEAT:
                    Cheat();
                    _events.Repeat(90s, 120s);
                    break;
                case EVENT_CHECK_PLAYERS:
                    if (!HasPlayersNearby())
                    {
                        StopPieces();
                        if (_medivhPlays)
                            _instance->SetBossState(DATA_CHESS, FAIL);
                        _events.ScheduleEvent(EVENT_RESET_BOARD, 1s);
                        break;
                    }
                    _events.Repeat(10s);
                    break;
                case EVENT_RESET_BOARD:
                    _resetPending = false;
                    for (npc_chess_piece* piece : GetPieces())
                        piece->ReturnToStart();
                    if (_instance->GetBossState(DATA_CHESS) != DONE)
                        _instance->SetBossState(DATA_CHESS, NOT_STARTED);
                    break;
                default:
                    break;
            }
        }
    }

private:
    static ChessSide GetSideOf(Player const* player)
    {
        return player->GetTeam() == ALLIANCE ? ChessSide::Alliance : ChessSide::Horde;
    }

    ChessSide GetMedivhSide() const
    {
        return _playerSide == ChessSide::Alliance ? ChessSide::Horde : ChessSide::Alliance;
    }

    void StartGame(ChessSide playerSide)
    {
        _running = true;
        _playerSide = playerSide;
        _medivhPlays = _instance->GetBossState(DATA_CHESS) != DONE;
        _checkAnnounced = { };
        _capturedCount = { };

        _pieces.clear();
        for (ChessPieceInfo const& info : ChessPieces)
        {
            std::vector<Creature*> creatures;
            me->GetCreatureListWithEntryInGrid(creatures, info.Entry, BOARD_VISIBILITY);
            for (Creature const* creature : creatures)
                _pieces.push_back(creature->GetGUID());
        }

        for (npc_chess_piece* piece : GetPieces())
            piece->StartGame();

        _events.Reset();
        _events.ScheduleEvent(EVENT_CHECK_PLAYERS, 10s);
        if (!_medivhPlays)
            return;

        _instance->SetBossState(DATA_CHESS, IN_PROGRESS);
        me->PlayDirectSound(SOUND_GAME_BEGIN);
        _events.ScheduleEvent(EVENT_MOVE_PIECE, 5s);
        _events.ScheduleEvent(EVENT_CHEAT, 90s, 120s);
    }

    void StopPieces()
    {
        _running = false;
        _resetPending = true;
        _events.Reset();
        _summons.DespawnAll();
        for (npc_chess_piece* piece : GetPieces())
            piece->StopGame();
    }

    void EndGame(ChessSide winner)
    {
        StopPieces();
        _events.ScheduleEvent(EVENT_RESET_BOARD, 20s);

        if (!_medivhPlays)
            return;

        bool const playersWon = winner == _playerSide;
        me->PlayDirectSound(playersWon ? SOUND_PLAYER_CHECKMATE : SOUND_MEDIVH_CHECKMATE);
        _instance->SetBossState(DATA_CHESS, playersWon ? DONE : FAIL);
    }

    bool HasPlayersNearby() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDist(me, BOARD_VISIBILITY))
                    return true;

        return false;
    }

    // Moves one piece closer to the pieces of the players
    void MovePiece()
    {
        ChessPieceList pieces = GetPiecesOnBoard(GetMedivhSide());
        ChessPieceList const enemies = GetPiecesOnBoard(_playerSide);
        if (enemies.empty())
            return;

        auto getEnemyDistance = [&enemies](Position const& position)
        {
            float distance = std::numeric_limits<float>::max();
            for (npc_chess_piece const* enemy : enemies)
                distance = std::min(distance, enemy->GetSquare().GetCenter().GetExactDist2d(&position));

            return distance;
        };

        Trinity::Containers::RandomShuffle(pieces);
        for (npc_chess_piece* piece : pieces)
        {
            if (piece->GetInfo().Rank == ChessRank::King || piece->IsMoving())
                continue;

            Position const current = piece->GetSquare().GetCenter();
            float bestDistance = getEnemyDistance(current);
            if (bestDistance <= piece->GetInfo().PreferredRange)
                continue;

            // At least one yard has to be gained
            bestDistance -= 1.f;

            Optional<ChessSquare> bestSquare;
            for (int32 row = 0; row < BOARD_SIZE; ++row)
            {
                for (int32 column = 0; column < BOARD_SIZE; ++column)
                {
                    ChessSquare const square{ row, column };
                    Position const center = square.GetCenter();
                    if (current.GetExactDist2d(&center) > piece->GetInfo().MoveRange || !IsSquareFree(square))
                        continue;

                    float const distance = getEnemyDistance(center);
                    if (distance < bestDistance)
                    {
                        bestDistance = distance;
                        bestSquare = square;
                    }
                }
            }

            if (bestSquare)
            {
                piece->MoveToSquare(*bestSquare);
                return;
            }
        }
    }

    void Cheat()
    {
        Talk(EMOTE_MEDIVH_CHEATS);
        me->PlayDirectSound(SOUND_MEDIVH_CHEATS + urand(0, 2));

        switch (urand(0, 2))
        {
            case 0:
                DoCastAOE(GetMedivhSide() == ChessSide::Horde ? SPELL_FULL_HEAL_HORDE : SPELL_FULL_HEAL_ALLIANCE, true);
                break;
            case 1:
            {
                ChessPieceList const pieces = GetPiecesOnBoard(GetMedivhSide());
                if (!pieces.empty())
                    DoCast(Trinity::Containers::SelectRandomContainerElement(pieces)->GetUnit(), SPELL_HAND_OF_MEDIVH, true);
                break;
            }
            default:
            {
                ChessPieceList pieces = GetPiecesOnBoard(_playerSide);
                Trinity::Containers::RandomResize(pieces, 3);
                for (npc_chess_piece const* piece : pieces)
                    if (Creature* fury = me->SummonCreature(NPC_FURY_OF_MEDIVH, piece->GetSquare().GetCenter(), TEMPSUMMON_TIMED_DESPAWN, 60000))
                        fury->CastSpell(fury, SPELL_FURY_OF_MEDIVH, true);
                break;
            }
        }
    }

    InstanceScript* _instance;
    EventMap _events;
    SummonList _summons;
    GuidVector _pieces;
    bool _running;
    bool _resetPending;
    bool _medivhPlays;
    ChessSide _playerSide;
    std::array<bool, 2> _checkAnnounced;
    std::array<uint32, 2> _capturedCount;
};

npc_echo_of_medivh* npc_chess_piece::GetMedivh() const
{
    if (_instance)
        if (Creature* medivh = _instance->GetCreature(DATA_ECHO_OF_MEDIVH))
            return dynamic_cast<npc_echo_of_medivh*>(medivh->AI());

    return nullptr;
}

npc_chess_piece* npc_chess_piece::GetClosestEnemy(float range, bool inFront) const
{
    npc_echo_of_medivh const* medivh = GetMedivh();
    if (!medivh)
        return nullptr;

    npc_chess_piece* closest = nullptr;
    for (npc_chess_piece* piece : medivh->GetPiecesOnBoard(_info.Side == ChessSide::Alliance ? ChessSide::Horde : ChessSide::Alliance))
    {
        float const distance = me->GetExactDist2d(piece->GetUnit());
        if (distance > range || (inFront && !me->HasInArc(float(M_PI) / 2.f, piece->GetUnit())))
            continue;

        range = distance;
        closest = piece;
    }

    return closest;
}

bool npc_chess_piece::GossipHello(Player* player)
{
    npc_echo_of_medivh const* medivh = GetMedivh();
    if (medivh && medivh->CanControl(player, this))
        AddGossipItemFor(player, _info.GossipMenuId, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);

    SendGossipMenuFor(player, player->GetGossipTextId(_info.GossipMenuId, me), me->GetGUID());
    return true;
}

bool npc_chess_piece::GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/)
{
    CloseGossipMenuFor(player);
    if (npc_echo_of_medivh* medivh = GetMedivh())
        medivh->TakeControl(player, this);

    return true;
}

void npc_chess_piece::DamageTaken(Unit* attacker, uint32& damage)
{
    // Only the rules of the game count
    if (!_playing || _captured || !attacker || !attacker->IsCreature() || (attacker->GetEntry() != NPC_FURY_OF_MEDIVH && !dynamic_cast<npc_chess_piece*>(attacker->ToCreature()->AI())))
    {
        damage = 0;
        return;
    }

    if (damage < me->GetHealth())
        return;

    damage = 0;
    _captured = true;
    _leaveBoardTimer = 2s;
    me->SetHealth(1);
}

void npc_chess_piece::LeaveBoard()
{
    if (npc_echo_of_medivh* medivh = GetMedivh())
        me->NearTeleportTo(medivh->GetSidelinePosition(_info.Side));

    me->SetStandState(UNIT_STAND_STATE_STAND);
}

void npc_chess_piece::UpdateAI(uint32 diff)
{
    if (_captured)
    {
        if (!me->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE))
        {
            ReleaseControl();
            me->RemoveAllAuras();
            me->CombatStop(true);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->SetStandState(UNIT_STAND_STATE_DEAD);
            if (npc_echo_of_medivh* medivh = GetMedivh())
                medivh->HandlePieceCaptured(this);
        }
        else if (_leaveBoardTimer > 0ms)
        {
            _leaveBoardTimer -= Milliseconds(diff);
            if (_leaveBoardTimer <= 0ms)
                LeaveBoard();
        }

        return;
    }

    // The pet commands of the players cannot move a piece away from its square
    if (!IsMoving())
    {
        Position const center = _square.GetCenter();
        if (me->GetExactDist2d(&center) > 1.f)
            MoveToSquare(_square);
        else if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() == FOLLOW_MOTION_TYPE)
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();
        }
    }

    if (!_playing || IsMoving() || me->HasUnitState(UNIT_STATE_CASTING))
        return;

    npc_echo_of_medivh* medivh = GetMedivh();
    if (!medivh)
        return;

    if (_info.Rank == ChessRank::King)
        medivh->HandleKingDamaged(this);

    _attackTimer -= Milliseconds(diff);
    if (_attackTimer <= 0ms)
    {
        if (npc_chess_piece const* enemy = GetClosestEnemy(CONTACT_RANGE, true))
        {
            me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_UNARMED);
            DoCast(enemy->GetUnit(), SPELL_MELEE_DAMAGE, CastSpellExtraArgs(true).AddSpellBP0(_info.MeleeDamage));
            _attackTimer = PIECE_ATTACK_INTERVAL;
        }
        else
            _attackTimer = 500ms;
    }

    // The pieces of the players use their abilities on command only
    if (medivh->IsPlayerSide(_info.Side))
        return;

    _abilityTimer -= Milliseconds(diff);
    if (_abilityTimer <= 0ms)
        _abilityTimer = UseAbility() ? Milliseconds(urand(6000, 10000)) : 2s;
}

bool npc_chess_piece::UseAbility()
{
    npc_chess_piece const* neighbour = GetClosestEnemy(CONTACT_RANGE, false);
    if (neighbour && !me->HasInArc(float(M_PI) / 2.f, neighbour->GetUnit()))
        me->SetFacingToObject(neighbour->GetUnit());

    uint8 const first = urand(0, MAX_CHESS_ABILITIES - 1);
    for (uint8 i = 0; i < MAX_CHESS_ABILITIES; ++i)
    {
        ChessAbility const& ability = _info.Abilities[(first + i) % MAX_CHESS_ABILITIES];
        if (me->GetSpellHistory()->HasCooldown(ability.SpellId))
            continue;

        Unit* target = nullptr;
        switch (ability.Type)
        {
            case AbilityType::Front:
                if (npc_chess_piece const* enemy = GetClosestEnemy(ability.Range, false))
                {
                    me->SetFacingToObject(enemy->GetUnit());
                    target = me;
                }
                break;
            case AbilityType::Around:
            case AbilityType::Nearby:
            case AbilityType::Defense:
                if (GetClosestEnemy(ability.Range, false))
                    target = me;
                break;
            case AbilityType::EnemyTarget:
                if (npc_chess_piece const* enemy = GetClosestEnemy(ability.Range, false))
                    target = enemy->GetUnit();
                break;
            case AbilityType::Heal:
                for (npc_chess_piece const* ally : GetMedivh()->GetPiecesOnBoard(_info.Side))
                    if (ally->GetUnit()->HealthBelowPct(70) && me->IsWithinDist(ally->GetUnit(), ability.Range) && (!target || ally->GetUnit()->GetHealthPct() < target->GetHealthPct()))
                        target = ally->GetUnit();
                break;
            case AbilityType::Rally:
                if (neighbour)
                    target = me;
                break;
            default:
                break;
        }

        if (!target)
            continue;

        DoCast(target, ability.SpellId);
        return true;
    }

    return false;
}

// 30019 - Control Piece
class spell_karazhan_control_piece : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_RECENTLY_IN_GAME });
    }

    void PreventBindSight(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // The charm effect ends every bind sight effect of the player. It would remove this aura while it is still being applied
        PreventDefaultAction();
    }

    void HandlePieceControlled(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // Removed again by the bind sight effect
        if (Unit* caster = GetCaster())
            if (Player* player = caster->ToPlayer())
                player->SetViewpoint(GetTarget(), true);
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        // The player has left the hall
        Unit* charmed = GetTarget()->GetCharmed();
        if (!charmed || !charmed->IsWithinDist(GetTarget(), BOARD_VISIBILITY))
            Remove();
    }

    void HandlePlayerRemoved(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            player->StopCastingCharm();
    }

    void HandlePieceReleased(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // A released creature attacks its former master
        GetTarget()->CombatStop(true);

        Unit* caster = GetCaster();
        if (!caster)
            return;

        caster->RemoveAurasDueToSpell(GetId());
        caster->CastSpell(caster, SPELL_RECENTLY_IN_GAME, true);
    }

    void Register() override
    {
        OnEffectApply.Register(&spell_karazhan_control_piece::PreventBindSight, EFFECT_0, SPELL_AURA_BIND_SIGHT, AURA_EFFECT_HANDLE_REAL);
        AfterEffectApply.Register(&spell_karazhan_control_piece::HandlePieceControlled, EFFECT_2, SPELL_AURA_MOD_CHARM, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic.Register(&spell_karazhan_control_piece::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
        AfterEffectRemove.Register(&spell_karazhan_control_piece::HandlePlayerRemoved, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_karazhan_control_piece::HandlePieceReleased, EFFECT_2, SPELL_AURA_MOD_CHARM, AURA_EFFECT_HANDLE_REAL);
    }
};

// Shared by the spells which are aimed at a square
class ChessSquareSpellScript : public SpellScript
{
protected:
    npc_chess_piece* GetPiece() const
    {
        Creature* caster = GetCaster()->ToCreature();
        return caster ? dynamic_cast<npc_chess_piece*>(caster->AI()) : nullptr;
    }
};

// 37144, 37146, 37148, 37151, 37152, 37153 - Move
class spell_karazhan_chess_move : public ChessSquareSpellScript
{
    SpellCastResult CheckSquare()
    {
        npc_chess_piece const* piece = GetPiece();
        WorldLocation const* dest = GetExplTargetDest();
        if (!piece || !dest)
            return SPELL_FAILED_BAD_TARGETS;

        npc_echo_of_medivh const* medivh = piece->GetMedivh();
        if (!medivh || !medivh->IsSquareFree(ChessSquare::FromPosition(*dest)))
            return SPELL_FAILED_BAD_TARGETS;

        return piece->IsMoving() ? SPELL_FAILED_MOVING : SPELL_CAST_OK;
    }

    void HandleMove()
    {
        npc_chess_piece* piece = GetPiece();
        WorldLocation const* dest = GetExplTargetDest();
        if (piece && dest)
            piece->MoveToSquare(ChessSquare::FromPosition(*dest));
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_karazhan_chess_move::CheckSquare);
        AfterCast.Register(&spell_karazhan_chess_move::HandleMove);
    }
};

// 30284 - Change Facing
class spell_karazhan_chess_change_facing : public ChessSquareSpellScript
{
    void HandleFacing()
    {
        npc_chess_piece const* piece = GetPiece();
        WorldLocation const* dest = GetExplTargetDest();
        if (!piece || !dest || piece->IsMoving())
            return;

        ChessSquare const square = ChessSquare::FromPosition(*dest);
        if (square == piece->GetSquare())
            return;

        Position const center = square.GetCenter();
        piece->GetUnit()->SetFacingTo(piece->GetUnit()->GetAngle(&center));
    }

    void Register() override
    {
        AfterCast.Register(&spell_karazhan_chess_change_facing::HandleFacing);
    }
};

// 39384 - Burning Flames
class spell_karazhan_chess_burning_flames : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // Medivh only burns the pieces of the players
        targets.remove_if([](WorldObject* target)
        {
            Creature* creature = target->ToCreature();
            npc_chess_piece const* piece = creature ? dynamic_cast<npc_chess_piece*>(creature->AI()) : nullptr;
            if (!piece || !piece->IsOnBoard())
                return true;

            npc_echo_of_medivh const* medivh = piece->GetMedivh();
            return !medivh || !medivh->IsPlayerSide(piece->GetInfo().Side);
        });
    }

    void ClearTargets(std::list<WorldObject*>& targets)
    {
        targets.clear();
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_karazhan_chess_burning_flames::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect.Register(&spell_karazhan_chess_burning_flames::ClearTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};
}

void AddSC_karazhan_chess_event()
{
    using namespace Karazhan;
    using namespace Karazhan::ChessEvent;
    RegisterCreatureAIWithFactory(npc_echo_of_medivh, GetKarazhanAI);
    RegisterCreatureAIWithFactory(npc_chess_piece, GetKarazhanAI);
    RegisterSpellScript(spell_karazhan_control_piece);
    RegisterSpellScript(spell_karazhan_chess_move);
    RegisterSpellScript(spell_karazhan_chess_change_facing);
    RegisterSpellScript(spell_karazhan_chess_burning_flames);
}
