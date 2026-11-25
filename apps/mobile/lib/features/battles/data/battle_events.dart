/// Server → client events of the `/battles` namespace (`WEBSOCKET.md` §2, §4), parsed from
/// their envelope. Screens and the battle state reducer use these, never raw maps.
library;

import 'package:the_game/features/rooms/data/battle_room.dart';
import 'package:the_game/features/social/data/social_models.dart';

enum GameType {
  buzzer,
  career,
  whoIsPlayer,
  grid,
  mines,
  auction,
  vault,
  hex,
  lineup,
  oneTwo,
  bridge,
  thread,
  imposter,
  unknown,
}

GameType findGameTypeByCode(String code) => switch (code) {
  'BUZZER' => GameType.buzzer,
  'CAREER' => GameType.career,
  'WHO_IS_PLAYER' => GameType.whoIsPlayer,
  'GRID' => GameType.grid,
  'MINES' => GameType.mines,
  'AUCTION' => GameType.auction,
  'VAULT' => GameType.vault,
  'HEX' => GameType.hex,
  'LINEUP' => GameType.lineup,
  'ONE_TWO' => GameType.oneTwo,
  'BRIDGE' => GameType.bridge,
  'THREAD' => GameType.thread,
  'IMPOSTER' => GameType.imposter,
  _ => GameType.unknown,
};

String convertGameTypeToCode(GameType gameType) => switch (gameType) {
  GameType.buzzer => 'BUZZER',
  GameType.career => 'CAREER',
  GameType.whoIsPlayer => 'WHO_IS_PLAYER',
  GameType.grid => 'GRID',
  GameType.mines => 'MINES',
  GameType.auction => 'AUCTION',
  GameType.vault => 'VAULT',
  GameType.hex => 'HEX',
  GameType.lineup => 'LINEUP',
  GameType.oneTwo => 'ONE_TWO',
  GameType.bridge => 'BRIDGE',
  GameType.thread => 'THREAD',
  GameType.imposter => 'IMPOSTER',
  GameType.unknown => throw ArgumentError('unknown game type has no code'),
};

enum BattlePlayerKind { human, bot, unknown }

class BattlePlayer {
  const BattlePlayer({
    required this.participantId,
    required this.kind,
    required this.seat,
    required this.displayName,
    this.userId,
    this.avatarUrl,
    this.hasForfeited = false,
  });

  /// Stable inside the battle: events name players by it, not by user id.
  final String participantId;
  final BattlePlayerKind kind;
  final int seat;

  /// The human's display name, or the bot's (bots are always labeled, DEC-40).
  final String displayName;
  final String? userId;
  final String? avatarUrl;
  final bool hasForfeited;
}

/// An entity named in the viewer's language, for example a wrong answer or a claimed player.
class EntityRef {
  const EntityRef({required this.entityId, required this.name});

  final String entityId;
  final String name;
}

/// An answer as shown back by the server: an entity, or a number for `NUMBER` rounds.
class ShownAnswer {
  const ShownAnswer({this.entity, this.number});

  final EntityRef? entity;
  final num? number;
}

/// A grid cell; `row` and `col` go from 0 to 2.
class GridCell {
  const GridCell({required this.row, required this.col});

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is GridCell && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);
}

enum GridCriterionKind { club, nationality, competitionWon, unknown }

class GridCriterion {
  const GridCriterion({required this.kind, required this.entity});

  final GridCriterionKind kind;
  final EntityRef entity;
}

enum MinesCriterionKind { club, nationality, decade, unknown }

/// Half of a `MINES` category (`08` §10.4): a club, a citizenship, or a decade.
class MinesCriterion {
  const MinesCriterion({required this.kind, this.entity, this.fromYear});

  final MinesCriterionKind kind;

  /// The club or country; `null` for a decade.
  final EntityRef? entity;

  /// The first year of a decade, for example 2000 for the 2000s.
  final int? fromYear;
}

/// One of your mines, or a mine shown when the round ends.
class MineRef {
  const MineRef({
    required this.player,
    required this.wasBuriedByServer,
    this.hasExploded = false,
  });

  final EntityRef player;

  /// The player did not bury in time, so the server picked this mine (`auto`).
  final bool wasBuriedByServer;
  final bool hasExploded;
}

enum MinesAnswerOutcome {
  safe,
  mine,
  wrong,
  repeated,
  ownMine,
  timeout,
  unknown,
}

MinesAnswerOutcome findMinesAnswerOutcomeByCode(String code) => switch (code) {
  'SAFE' => MinesAnswerOutcome.safe,
  'MINE' => MinesAnswerOutcome.mine,
  'WRONG' => MinesAnswerOutcome.wrong,
  'REPEATED' => MinesAnswerOutcome.repeated,
  'OWN_MINE' => MinesAnswerOutcome.ownMine,
  'TIMEOUT' => MinesAnswerOutcome.timeout,
  _ => MinesAnswerOutcome.unknown,
};

enum MineScanResult { mine, clear }

/// One AUCTION list offered at the start of a round (`08` §11): its title in the viewer's language.
class AuctionListOffer {
  const AuctionListOffer({required this.title, required this.answerCount});

  final String title;

  /// How many names the list has (DEC-76: shown).
  final int answerCount;
}

enum AuctionAnswerPhase { proof, steal, unknown }

enum AuctionAnswerOutcome { correct, wrong, repeated, unknown }

enum AuctionProofReason { call, allIn, timeout, unknown }

/// What the round expects: a name of one kind (`PLAYER`, `CLUB`, …), typed as text, or a
/// number. Screens use it for the hint and the keyboard.
class RoundAnswerKind {
  const RoundAnswerKind(this.code);

  final String code;

  bool get expectsNumber => code == 'NUMBER';
}

class ParticipantScore {
  const ParticipantScore({required this.participantId, required this.score});

  final String participantId;
  final int score;
}

class ParticipantPlacement {
  const ParticipantPlacement({
    required this.participantId,
    required this.placement,
    required this.score,
  });

  final String participantId;
  final int placement;
  final int score;
}

enum BattleOutcome { win, loss, draw, unknown }

/// A rock-paper-scissors throw (`08` §9.1).
enum RockPaperScissorsChoice { rock, paper, scissors, unknown }

RockPaperScissorsChoice findRockPaperScissorsChoiceByCode(String code) =>
    switch (code) {
      'ROCK' => RockPaperScissorsChoice.rock,
      'PAPER' => RockPaperScissorsChoice.paper,
      'SCISSORS' => RockPaperScissorsChoice.scissors,
      _ => RockPaperScissorsChoice.unknown,
    };

String findRockPaperScissorsCode(RockPaperScissorsChoice choice) =>
    switch (choice) {
      RockPaperScissorsChoice.rock => 'ROCK',
      RockPaperScissorsChoice.paper => 'PAPER',
      RockPaperScissorsChoice.scissors => 'SCISSORS',
      RockPaperScissorsChoice.unknown => throw ArgumentError(
        'unknown choice has no code',
      ),
    };

class RockPaperScissorsPick {
  const RockPaperScissorsPick({
    required this.participantId,
    required this.choice,
    required this.wasPickedByServer,
  });

  final String participantId;
  final RockPaperScissorsChoice choice;

  /// The player did not pick in time, so the server picked (`auto`).
  final bool wasPickedByServer;
}

/// Base of every event. Battle events carry `battleId` and a per-battle `seq`; matchmaking
/// and session events carry neither.
sealed class BattleServerEvent {
  const BattleServerEvent({required this.serverTime, this.battleId, this.seq});

  final DateTime serverTime;
  final String? battleId;
  final int? seq;
}

/// `room:updated`: any lobby change (join, leave, host change, back to the lobby after a battle).
/// [version] grows with every change, so an older one can be dropped.
class RoomUpdated extends BattleServerEvent {
  const RoomUpdated({
    required super.serverTime,
    required this.roomId,
    required this.version,
    required this.room,
  });

  final String roomId;
  final int version;
  final BattleRoom room;
}

/// `room:removed`: the host removed you from the room.
class RoomRemoved extends BattleServerEvent {
  const RoomRemoved({required super.serverTime, required this.roomId});

  final String roomId;
}

/// `room:closed`: [reason] is `HOST_CLOSED`, `EMPTY` or `IDLE`.
class RoomClosed extends BattleServerEvent {
  const RoomClosed({
    required super.serverTime,
    required this.roomId,
    required this.reason,
  });

  final String roomId;
  final String reason;
}

class MatchmakingQueued extends BattleServerEvent {
  const MatchmakingQueued({
    required super.serverTime,
    required this.ticketId,
    required this.queuedAt,
    this.gameType,
    this.botFallbackAt,
  });

  final String ticketId;
  final GameType? gameType;
  final DateTime queuedAt;

  /// When a bot takes the free seat; absent when bots are off (DEC-39).
  final DateTime? botFallbackAt;
}

class MatchmakingTimedOut extends BattleServerEvent {
  const MatchmakingTimedOut({required super.serverTime});
}

/// One player's line in `segment:end`: raw points in the segment, the place they give and the
/// place points that decide the battle (`08` §19.2).
class SegmentResult {
  const SegmentResult({
    required this.participantId,
    required this.points,
    required this.place,
    required this.placePoints,
  });

  final String participantId;
  final int points;
  final int place;
  final int placePoints;
}

/// One game of a battle (`08` §19, فقرة): its game, its rounds, and once played its results.
class BattleSegment {
  const BattleSegment({
    required this.segmentNo,
    required this.gameType,
    required this.roundCount,
    this.results,
  });

  final int segmentNo;
  final GameType gameType;
  final int roundCount;

  /// Set once the segment is over.
  final List<SegmentResult>? results;

  BattleSegment copyWith({List<SegmentResult>? results}) => BattleSegment(
    segmentNo: segmentNo,
    gameType: gameType,
    roundCount: roundCount,
    results: results ?? this.results,
  );
}

class BattleFound extends BattleServerEvent {
  const BattleFound({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.gameType,
    required this.isRoomBattle,
    required this.players,
    required this.youParticipantId,
    required this.publicConfig,
    required this.readyDeadlineAt,
    this.segments = const [],
  });

  /// The first segment's game.
  final GameType gameType;

  /// Every game of the battle in order; empty from a server before segments.
  final List<BattleSegment> segments;
  final bool isRoomBattle;
  final List<BattlePlayer> players;
  final String youParticipantId;

  /// The game type's public rules (round count, timers); values stay open (DEC-31..44).
  final Map<String, Object?> publicConfig;
  final DateTime readyDeadlineAt;
}

/// `segment:start`: the next game of the battle begins, with its own rules (`08` §19.1).
class SegmentStarted extends BattleServerEvent {
  const SegmentStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.segmentNo,
    required this.gameType,
    required this.roundCount,
    required this.firstRoundNo,
    required this.publicConfig,
  });

  final int segmentNo;
  final GameType gameType;
  final int roundCount;
  final int firstRoundNo;

  /// This segment's public rules, like `battle:found`'s `config`.
  final Map<String, Object?> publicConfig;
}

/// `segment:end`: each player's places in the game just played (`08` §19.2).
class SegmentEnded extends BattleServerEvent {
  const SegmentEnded({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.segmentNo,
    required this.results,
  });

  final int segmentNo;
  final List<SegmentResult> results;
}

class BattleCancelled extends BattleServerEvent {
  const BattleCancelled({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.reason,
  });

  /// `READY_TIMEOUT`, `PLAYER_LEFT` or `SERVER`.
  final String reason;
}

class BattleStarted extends BattleServerEvent {
  const BattleStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.startedAt,
    required this.players,
  });

  final DateTime startedAt;
  final List<BattlePlayer> players;
}

/// `battle:rps-start`: a new rock-paper-scissors attempt decides who moves first (`08` §9.1).
class RockPaperScissorsStarted extends BattleServerEvent {
  const RockPaperScissorsStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.attempt,
    required this.pickDeadlineAt,
  });

  final int attempt;
  final DateTime pickDeadlineAt;
}

/// `battle:rps-result`: both throws of one attempt, revealed together.
class RockPaperScissorsResult extends BattleServerEvent {
  const RockPaperScissorsResult({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.attempt,
    required this.picks,
    this.winnerId,
    this.decidedBy,
  });

  final int attempt;
  final List<RockPaperScissorsPick> picks;

  /// Null for a tie: another attempt follows.
  final String? winnerId;

  /// `RPS`, or `DRAW` when every attempt was a tie and the server drew the winner.
  final String? decidedBy;
}

/// `round:start` of a reveal-and-buzz game (`BUZZER`, `CAREER`, `WHO_IS_PLAYER`).
class RevealRoundStarted extends BattleServerEvent {
  const RevealRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.answerKind,
    required this.stepCount,
  });

  final int roundNo;
  final RoundAnswerKind answerKind;
  final int stepCount;
}

/// `round:start` of a `GRID` round.
class GridRoundStarted extends BattleServerEvent {
  const GridRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.rows,
    required this.cols,
    required this.firstTurnParticipantId,
  });

  final int roundNo;
  final List<GridCriterion> rows;
  final List<GridCriterion> cols;
  final String firstTurnParticipantId;
}

/// `round:start` of a `MINES` round: the burying phase begins (`08` §10.1).
class MinesRoundStarted extends BattleServerEvent {
  const MinesRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.criteria,
    required this.answerCount,
    required this.minesPerPlayer,
    required this.hearts,
    required this.buryDeadlineAt,
    required this.firstTurnParticipantId,
  });

  final int roundNo;
  final List<MinesCriterion> criteria;

  /// How many players fit the category, mines included.
  final int answerCount;
  final int minesPerPlayer;

  /// Hearts each player starts the round with.
  final int hearts;
  final DateTime buryDeadlineAt;
  final String firstTurnParticipantId;
}

/// `mines:turn`. The first one (`turnNo` 1) ends burying and carries your own final mines.
class MinesTurnStarted extends BattleServerEvent {
  const MinesTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.turnNo,
    required this.turnDeadlineAt,
    this.yourMines,
  });

  final int roundNo;
  final String participantId;
  final int turnNo;
  final DateTime turnDeadlineAt;
  final List<MineRef>? yourMines;
}

/// `mines:answered`: a judged answer or a timeout, with the public counts after it.
class MinesAnswered extends BattleServerEvent {
  const MinesAnswered({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.outcome,
    required this.heartsByParticipant,
    required this.answersLeft,
    required this.minesLeftByParticipant,
    this.player,
    this.buriedByParticipantId,
  });

  final int roundNo;
  final String participantId;
  final MinesAnswerOutcome outcome;

  /// Missing for a timeout, for your own mine, and for a wrong name when wrong answers are hidden.
  final EntityRef? player;

  /// Who buried the mine, for [MinesAnswerOutcome.mine].
  final String? buriedByParticipantId;
  final Map<String, int> heartsByParticipant;

  /// Unsaid players of the category, mines included.
  final int answersLeft;
  final Map<String, int> minesLeftByParticipant;
}

/// `mines:scanned`: someone used the detector. [result] is set only in the scanner's copy.
class MinesScanned extends BattleServerEvent {
  const MinesScanned({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.turnDeadlineAt,
    this.result,
  });

  final int roundNo;
  final String participantId;
  final DateTime turnDeadlineAt;
  final MineScanResult? result;
}

/// `round:start` of an `AUCTION` round: three lists to pick from (`08` §11.1).
class AuctionRoundStarted extends BattleServerEvent {
  const AuctionRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.lists,
    required this.pickerParticipantId,
    required this.pickDeadlineAt,
  });

  final int roundNo;
  final List<AuctionListOffer> lists;
  final String pickerParticipantId;
  final DateTime pickDeadlineAt;
}

/// `auction:picked`: the list this round plays.
class AuctionListPicked extends BattleServerEvent {
  const AuctionListPicked({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.list,
    required this.title,
    required this.answerCount,
    required this.wasPickedByServer,
  });

  final int roundNo;

  /// 0, 1 or 2: the index in [AuctionRoundStarted.lists].
  final int list;
  final String title;
  final int answerCount;

  /// The picker ran out of time, so the server picked (`auto`).
  final bool wasPickedByServer;
}

/// `auction:turn`: whose bidding turn it is.
class AuctionTurnStarted extends BattleServerEvent {
  const AuctionTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.turnDeadlineAt,
    this.currentBid,
    this.currentBidderId,
  });

  final int roundNo;
  final String participantId;
  final DateTime turnDeadlineAt;

  /// `null` before the opening bid.
  final int? currentBid;
  final String? currentBidderId;
}

/// `auction:bid`.
class AuctionBidPlaced extends BattleServerEvent {
  const AuctionBidPlaced({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.amount,
    required this.isAllIn,
  });

  final int roundNo;
  final String participantId;
  final int amount;

  /// A bid of the whole list ("كله يا عم"): the proof starts at once.
  final bool isAllIn;
}

/// `auction:proof`: the last bidder must now type that many names.
class AuctionProofStarted extends BattleServerEvent {
  const AuctionProofStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.proverParticipantId,
    required this.amount,
    required this.maxWrong,
    required this.proofDeadlineAt,
    required this.reason,
  });

  final int roundNo;
  final String proverParticipantId;
  final int amount;

  /// Wrong or repeated names allowed before a bust.
  final int maxWrong;
  final DateTime proofDeadlineAt;
  final AuctionProofReason reason;
}

/// `auction:answered`: a judged name during the proof or the steal.
class AuctionAnswered extends BattleServerEvent {
  const AuctionAnswered({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.phase,
    required this.outcome,
    required this.found,
    required this.strikes,
    this.player,
  });

  final int roundNo;
  final String participantId;
  final AuctionAnswerPhase phase;
  final AuctionAnswerOutcome outcome;

  /// Missing for a wrong name when wrong answers are hidden.
  final EntityRef? player;

  /// Right names so far in this phase (the proof, or the steal).
  final int found;
  final int strikes;
}

/// `auction:steal`: the prover busted; the other player may steal the round.
class AuctionStealStarted extends BattleServerEvent {
  const AuctionStealStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.stealerParticipantId,
    required this.names,
    required this.stealDeadlineAt,
  });

  final int roundNo;
  final String stealerParticipantId;

  /// How many unsaid names the steal needs (DEC-76: 1).
  final int names;
  final DateTime stealDeadlineAt;
}

enum HexSide { westEast, northSouth }

HexSide findHexSideByCode(String code) =>
    code == 'NORTH_SOUTH' ? HexSide.northSouth : HexSide.westEast;

/// `round:start` of a `HEX` board (`08` §13.1).
class HexRoundStarted extends BattleServerEvent {
  const HexRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.size,
    required this.board,
    required this.sides,
    required this.firstPickerParticipantId,
    required this.pickDeadlineAt,
    required this.clearsLeft,
  });

  final int roundNo;

  /// Cells per row and per column.
  final int size;

  /// Each cell's letter in the viewer's language, row by row.
  final List<String> board;
  final Map<String, HexSide> sides;
  final String firstPickerParticipantId;
  final DateTime pickDeadlineAt;

  /// "شيلها" uses left per participant.
  final Map<String, int> clearsLeft;
}

/// `hex:turn`: whose pick it is.
class HexTurnStarted extends BattleServerEvent {
  const HexTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.pickDeadlineAt,
  });

  final int roundNo;
  final String participantId;
  final DateTime pickDeadlineAt;
}

/// `hex:race`: a cell was picked; both players race on its question.
class HexRaceStarted extends BattleServerEvent {
  const HexRaceStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cell,
    required this.pickedBy,
    required this.wasPickedByServer,
    required this.wasCleared,
    required this.question,
    required this.letter,
    required this.answerDeadlineAt,
  });

  final int roundNo;
  final int cell;
  final String pickedBy;

  /// The picker ran out of time, so the server picked (`auto`).
  final bool wasPickedByServer;

  /// "شيلها": the cell was the opponent's and is open again.
  final bool wasCleared;
  final String question;

  /// The letter the answer must start with, in the viewer's language.
  final String letter;
  final DateTime answerDeadlineAt;
}

/// `hex:answered`: a wrong name; that player is locked out of this race until [lockedUntil].
class HexWrongAnswer extends BattleServerEvent {
  const HexWrongAnswer({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.lockedUntil,
    this.player,
  });

  final int roundNo;
  final String participantId;
  final DateTime lockedUntil;

  /// Only when `showWrongAnswers` is on.
  final EntityRef? player;
}

/// `hex:claimed`: a right name took the cell.
class HexCellClaimed extends BattleServerEvent {
  const HexCellClaimed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cell,
    required this.participantId,
    required this.player,
    required this.rightNames,
  });

  final int roundNo;
  final int cell;
  final String participantId;
  final EntityRef player;

  /// Other right names for the viewer's letter.
  final List<EntityRef> rightNames;
}

/// `hex:expired`: nobody answered; the cell stays open.
class HexRaceExpired extends BattleServerEvent {
  const HexRaceExpired({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cell,
    required this.rightNames,
  });

  final int roundNo;
  final int cell;
  final List<EntityRef> rightNames;
}

/// One slot of a `LINEUP` formation: where the app draws it. Names stay on the server until placed.
class LineupSlotSpec {
  const LineupSlotSpec({
    required this.slot,
    required this.line,
    required this.isCaptain,
    this.role,
  });

  final int slot;

  /// `GK`, `DEF`, `MID` or `FWD`.
  final String line;

  /// A role code to translate (`CB`, `LW`), or null when the source only knows the line.
  final String? role;

  /// The armband: this slot's player is worth more.
  final bool isCaptain;
}

/// `round:start` of a `LINEUP` round: one team's XI in a famous match (`08` §14.1).
class LineupRoundStarted extends BattleServerEvent {
  const LineupRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.title,
    required this.slots,
    required this.shown,
    required this.roundDeadlineAt,
    this.hintsAt,
  });

  final int roundNo;

  /// The match and the team, in the viewer's language.
  final String title;
  final List<LineupSlotSpec> slots;

  /// Three names beside the pitch; one of them was on the bench (the fake).
  final List<EntityRef> shown;
  final DateTime roundDeadlineAt;

  /// When the first letters come out; null when the round has no hints.
  final DateTime? hintsAt;
}

/// `lineup:placed`: a name went on the board. [participantId] is null for the real shown names
/// placed after the fake was unmasked.
class LineupNamePlaced extends BattleServerEvent {
  const LineupNamePlaced({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.slot,
    required this.player,
    this.participantId,
  });

  final int roundNo;
  final int slot;
  final EntityRef player;
  final String? participantId;
}

/// `lineup:wrong`: a name that is not in the XI; that player is locked out for a moment.
class LineupWrongName extends BattleServerEvent {
  const LineupWrongName({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    this.player,
  });

  final int roundNo;
  final String participantId;

  /// The player the name matched, only when `showWrongAnswers` is on; never the typed text.
  final EntityRef? player;
}

/// `lineup:accused`: someone typed a shown name. [player] (the fake) only when the accusation was right.
class LineupAccused extends BattleServerEvent {
  const LineupAccused({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.isRight,
    this.player,
  });

  final int roundNo;
  final String participantId;
  final bool isRight;
  final EntityRef? player;
}

/// `lineup:hint`: the first letter of each empty slot's player, in the viewer's language.
class LineupHintsGiven extends BattleServerEvent {
  const LineupHintsGiven({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.letters,
  });

  final int roundNo;

  /// Slot → letter.
  final Map<int, String> letters;
}

/// `round:start` of a `ONE_TWO` rally (`08` §15.1): the seed name and who passes first.
class OneTwoRoundStarted extends BattleServerEvent {
  const OneTwoRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.seed,
    required this.passerId,
  });

  final int roundNo;
  final EntityRef seed;
  final String passerId;
}

/// `oneTwo:offer`: the pass types the passer may pick for the next pass. Pass types are codes the
/// app translates: `FACED_IN_FINAL`, `FACED_IN_KNOCKOUT`, `SCORED_IN_SAME_MATCH`, `ASSIST_GIVEN`,
/// `ASSIST_RECEIVED`, `SCORED_AGAINST`, `CONCEDED_TO` (`08` §15.4). Answer counts are never sent.
class OneTwoOffered extends BattleServerEvent {
  const OneTwoOffered({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.ball,
    required this.passerId,
    required this.passTypes,
    required this.pickDeadlineAt,
  });

  final int roundNo;

  /// The name the receiver must link to: the seed, then each returned answer.
  final EntityRef ball;
  final String passerId;
  final List<String> passTypes;
  final DateTime pickDeadlineAt;
}

/// `oneTwo:passed`: the passer picked (or the server picked at the deadline, [isRandom]).
class OneTwoPassed extends BattleServerEvent {
  const OneTwoPassed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.passType,
    required this.receiverId,
    required this.answerDeadlineAt,
    required this.isRandom,
  });

  final int roundNo;
  final String passType;
  final String receiverId;
  final DateTime answerDeadlineAt;
  final bool isRandom;
}

/// `oneTwo:returned`: a right answer; it is the next ball and its sender passes next.
class OneTwoReturned extends BattleServerEvent {
  const OneTwoReturned({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.entity,
    required this.passType,
    required this.evidence,
    required this.participantId,
  });

  final int roundNo;
  final EntityRef entity;
  final String passType;

  /// The match that makes the link true, in the viewer's language.
  final String evidence;

  /// Who returned it: the new passer.
  final String participantId;
}

/// `oneTwo:missed`: the receiver lost the rally. [reason] is `WRONG`, `BURNED` or `TIME_UP`.
class OneTwoMissed extends BattleServerEvent {
  const OneTwoMissed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.reason,
    this.entity,
  });

  final int roundNo;
  final String participantId;
  final String reason;

  /// What the typed text matched, when the server shows wrong answers; never the text itself.
  final EntityRef? entity;
}

/// The room a `THREAD` player is in (`08` §17.1): 0-based, with its question (the jump question
/// while jumping) in the viewer's language. [letter] is the hint once it is out.
class ThreadRoomView {
  const ThreadRoomView({
    required this.room,
    required this.question,
    required this.isJumping,
    this.hintAt,
    this.letter,
  });

  final int room;
  final String question;
  final bool isJumping;
  final DateTime? hintAt;
  final String? letter;
}

ThreadRoomView? readThreadRoomView(JsonObjectReader? room) => room == null
    ? null
    : ThreadRoomView(
        room: room.readInt('room'),
        question: room.readString('question'),
        isJumping: room.readOptionalBool('jumping') ?? false,
        hintAt: room.readOptionalTimestamp('hintAt'),
        letter: room.readOptionalString('letter'),
      );

/// `round:start` of a `THREAD` (`08` §17.1): both players start in room 0.
class ThreadRoundStarted extends BattleServerEvent {
  const ThreadRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.roomCount,
    required this.room,
    required this.roundDeadlineAt,
    required this.jumpsLeft,
  });

  final int roundNo;
  final int roomCount;
  final ThreadRoomView room;
  final DateTime roundDeadlineAt;
  final int jumpsLeft;
}

/// `thread:progress`: a right answer moved [participantId] to [room] (`roomCount` = finished).
/// Only the mover gets [question], their new room.
class ThreadProgressed extends BattleServerEvent {
  const ThreadProgressed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.room,
    required this.hasJumped,
    this.question,
  });

  final int roundNo;
  final String participantId;
  final int room;
  final bool hasJumped;
  final ThreadRoomView? question;
}

/// `thread:locked`: a wrong answer; [participantId] may answer again at [lockedUntil].
class ThreadLockedOut extends BattleServerEvent {
  const ThreadLockedOut({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.lockedUntil,
    this.entity,
    this.question,
  });

  final int roundNo;
  final String participantId;
  final DateTime lockedUntil;

  /// What the text matched, only when the server shows wrong answers (off by default, DEC-86).
  final EntityRef? entity;

  /// Only to the locked player: the question now on their screen (after a wrong jump answer, the
  /// room's own question with the room's own hint).
  final ThreadRoomView? question;
}

/// `thread:jumped`: [participantId] asked for the jump question of [room].
class ThreadJumped extends BattleServerEvent {
  const ThreadJumped({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.room,
    this.question,
  });

  final int roundNo;
  final String participantId;
  final int room;

  /// Only to the jumper: the jump question, with its own hint clock (no letter yet).
  final ThreadRoomView? question;
}

/// `thread:hint`: [participantId] was stuck in [room]; only they get [letter].
class ThreadHinted extends BattleServerEvent {
  const ThreadHinted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.room,
    this.letter,
  });

  final int roundNo;
  final String participantId;
  final int room;
  final String? letter;
}

/// One clue of an `IMPOSTER` round (`08` §18.2): [text] is null when the player missed their turn.
class ImposterClue {
  const ImposterClue({
    required this.participantId,
    required this.clueRound,
    this.text,
  });

  final String participantId;

  /// 1-based.
  final int clueRound;
  final String? text;
}

ImposterClue readImposterClue(JsonObjectReader clue) => ImposterClue(
  participantId: clue.readString('participantId'),
  clueRound: clue.readInt('clueRound'),
  text: clue.readOptionalString('text'),
);

/// Whose clue it is and by when (`imposter:turn`, `08` §18.4).
class ImposterTurnView {
  const ImposterTurnView({
    required this.participantId,
    required this.clueRound,
    required this.clueDeadlineAt,
  });

  final String participantId;
  final int clueRound;
  final DateTime clueDeadlineAt;
}

/// Who each player voted for, `null` for no vote; only the reveal and the snapshot after it have it.
Map<String, String?> readImposterVotes(JsonObjectReader votes) => {
  for (final voter in votes.json.keys) voter: votes.readOptionalString(voter),
};

/// `round:start` of an `IMPOSTER` round (`08` §18.2). [secret] is null for the imposter, who is
/// told only [isImposter]; it is never sent to them (`08` §18.3).
class ImposterRoundStarted extends BattleServerEvent {
  const ImposterRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.order,
    required this.clueRounds,
    required this.maxClueLength,
    required this.isImposter,
    this.secret,
  });

  final int roundNo;

  /// The clue order, the same in every clue round.
  final List<String> order;
  final int clueRounds;
  final int maxClueLength;
  final bool isImposter;
  final EntityRef? secret;
}

/// `imposter:turn`: [participantId] gives clue number [clueRound] until [clueDeadlineAt].
class ImposterTurnStarted extends BattleServerEvent {
  const ImposterTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.turn,
  });

  final int roundNo;
  final ImposterTurnView turn;
}

/// `imposter:clue`: a clue, or a missed turn when [ImposterClue.text] is null.
class ImposterClueGiven extends BattleServerEvent {
  const ImposterClueGiven({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.clue,
  });

  final int roundNo;
  final ImposterClue clue;
}

/// `imposter:vote-open`: the clues are over; vote until [voteDeadlineAt].
class ImposterVoteOpened extends BattleServerEvent {
  const ImposterVoteOpened({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.voteDeadlineAt,
  });

  final int roundNo;
  final DateTime voteDeadlineAt;
}

/// `imposter:voted`: that [participantId] voted, never for whom.
class ImposterVoted extends BattleServerEvent {
  const ImposterVoted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
  });

  final int roundNo;
  final String participantId;
}

/// `imposter:revealed`: the vote is over. A caught imposter ([isCaught]) has until
/// [guessDeadlineAt] for one last guess.
class ImposterRevealed extends BattleServerEvent {
  const ImposterRevealed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.imposterId,
    required this.votes,
    required this.isCaught,
    this.guessDeadlineAt,
  });

  final int roundNo;
  final String imposterId;
  final Map<String, String?> votes;
  final bool isCaught;
  final DateTime? guessDeadlineAt;
}

/// A line of a `BRIDGE` board: the two clubs it joins, as indexes into the board's clubs.
class BridgeLine {
  const BridgeLine({required this.line, required this.from, required this.to});

  final int line;
  final int from;
  final int to;
}

/// `round:start` of a `BRIDGE` board (`08` §16.1): clubs row by row, the numbered lines, who picks
/// first, and the first season of the goals behind the answers (shown on the board, DEC-85).
class BridgeRoundStarted extends BattleServerEvent {
  const BridgeRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.size,
    required this.clubs,
    required this.lines,
    required this.firstPickerId,
    required this.goalsSince,
  });

  final int roundNo;
  final int size;
  final List<EntityRef> clubs;
  final List<BridgeLine> lines;
  final String firstPickerId;

  /// For example `2012-13`.
  final String goalsSince;
}

/// `bridge:turn`: who picks the next line, and until when.
class BridgeTurnStarted extends BattleServerEvent {
  const BridgeTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.pickDeadlineAt,
  });

  final int roundNo;
  final String participantId;
  final DateTime pickDeadlineAt;
}

/// `bridge:question`: the picked line and its two clubs; [wasPickedByServer] after a missed pick.
class BridgeQuestionAsked extends BattleServerEvent {
  const BridgeQuestionAsked({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.line,
    required this.clubs,
    required this.wasPickedByServer,
    required this.answerDeadlineAt,
  });

  final int roundNo;
  final int line;
  final List<EntityRef> clubs;
  final bool wasPickedByServer;
  final DateTime answerDeadlineAt;
}

/// A square a line closed, and who got it (null: nobody).
class BridgeSquareClosed {
  const BridgeSquareClosed({required this.square, this.ownerId});

  final int square;
  final String? ownerId;
}

/// `bridge:drawn`: a line is drawn, in the player's name when [isRight], grey otherwise.
class BridgeLineDrawn extends BattleServerEvent {
  const BridgeLineDrawn({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.line,
    required this.participantId,
    required this.isRight,
    required this.result,
    required this.closedSquares,
    required this.scores,
    this.scorer,
    this.evidence = const [],
    this.entity,
  });

  final int roundNo;
  final int line;

  /// Who answered: the line's owner when right, the one who drew it grey otherwise.
  final String participantId;
  final bool isRight;

  /// `RIGHT`, `WRONG`, `USED` (a scorer already named right on this board) or `TIME_UP`.
  final String result;

  /// The scorer of a right line.
  final EntityRef? scorer;

  /// The two matches that make a right line true, one per club, in the viewer's language.
  final List<String> evidence;

  /// What a wrong or used answer matched. A wrong known player is shown as "not in our records":
  /// the goals behind the answers start at the board's `goalsSince` (DEC-85).
  final EntityRef? entity;
  final List<BridgeSquareClosed> closedSquares;

  /// Squares won so far times the points per square, by participant.
  final Map<String, int> scores;
}

/// `round:start` of a `VAULT` round: one question per answer slot (`08` §12.1).
class VaultRoundStarted extends BattleServerEvent {
  const VaultRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.questions,
    required this.slotCount,
    required this.roundDeadlineAt,
    this.firstLeakAt,
  });

  final int roundNo;

  /// The questions in the viewer's language; question `i` answers slot `i`.
  final List<String> questions;
  final int slotCount;
  final DateTime roundDeadlineAt;

  /// `null` when the round has no leaks.
  final DateTime? firstLeakAt;
}

/// `vault:tried`: a player's wrong try. Only the count: never the answers (`08` §12.2).
class VaultTried extends BattleServerEvent {
  const VaultTried({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.tries,
  });

  final int roundNo;
  final String participantId;
  final int tries;
}

/// `vault:leak`: one slot's answer revealed to everyone.
class VaultAnswerLeaked extends BattleServerEvent {
  const VaultAnswerLeaked({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.position,
    required this.answer,
    this.nextLeakAt,
  });

  final int roundNo;

  /// 0-based, in question order.
  final int position;
  final int answer;

  /// `null` after the last leak.
  final DateTime? nextLeakAt;
}

class ClueRevealed extends BattleServerEvent {
  const ClueRevealed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.index,
    required this.clue,
    this.nextClueAt,
  });

  final int roundNo;

  /// 1-based step number.
  final int index;
  final String clue;

  /// For animations only; `null` after the last step (final window).
  final DateTime? nextClueAt;
}

class RoundBuzzed extends BattleServerEvent {
  const RoundBuzzed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.answerDeadlineAt,
  });

  final int roundNo;
  final String participantId;
  final DateTime answerDeadlineAt;
}

class WrongAnswerGiven extends BattleServerEvent {
  const WrongAnswerGiven({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.hasTimedOut,
    this.answer,
  });

  final int roundNo;
  final String participantId;

  /// Present only when wrong answers are shown (DEC-60).
  final ShownAnswer? answer;
  final bool hasTimedOut;
}

class RevealResumed extends BattleServerEvent {
  const RevealResumed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    this.nextClueAt,
  });

  final int roundNo;
  final DateTime? nextClueAt;
}

class GridTurnStarted extends BattleServerEvent {
  const GridTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.turnDeadlineAt,
    required this.attemptsLeft,
  });

  final int roundNo;
  final String participantId;
  final DateTime turnDeadlineAt;
  final int attemptsLeft;
}

class GridCellClaimed extends BattleServerEvent {
  const GridCellClaimed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cell,
    required this.participantId,
    required this.player,
  });

  final int roundNo;
  final GridCell cell;
  final String participantId;
  final EntityRef player;
}

class GridTurnMissed extends BattleServerEvent {
  const GridTurnMissed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.hasTimedOut,
    required this.wasSkipped,
    this.cell,
    this.answer,
  });

  final int roundNo;
  final GridCell? cell;
  final String participantId;
  final EntityRef? answer;
  final bool hasTimedOut;
  final bool wasSkipped;
}

class RoundEnded extends BattleServerEvent {
  const RoundEnded({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.questionId,
    required this.winnerParticipantIds,
    required this.reveal,
    required this.pointsByParticipant,
    required this.scores,
  });

  final int roundNo;

  /// What a report of this round's question names (`POST /v1/questions/{questionId}/reports`,
  /// `08` §5.7). The server sends it only once the round is over.
  final String questionId;

  /// Empty when nobody won (or a grid draw).
  final List<String> winnerParticipantIds;

  /// The round's solution, shaped by game type (`WEBSOCKET.md` §4.3); kept as JSON until a
  /// screen needs a typed form.
  final Map<String, Object?> reveal;
  final Map<String, int> pointsByParticipant;
  final List<ParticipantScore> scores;
}

class PlayerDisconnected extends BattleServerEvent {
  const PlayerDisconnected({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.participantId,
    required this.graceUntil,
  });

  final String participantId;
  final DateTime graceUntil;
}

class PlayerReconnected extends BattleServerEvent {
  const PlayerReconnected({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.participantId,
  });

  final String participantId;
}

class PlayerForfeited extends BattleServerEvent {
  const PlayerForfeited({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.participantId,
    required this.reason,
  });

  final String participantId;

  /// `GRACE_EXPIRED`, `FORFEIT` or `NOT_READY`.
  final String reason;
}

class BattleCompleted extends BattleServerEvent {
  const BattleCompleted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.endReason,
    required this.placements,
    required this.arePointsPending,
    this.yourPlacement,
    this.yourOutcome,
    this.yourScore,
    this.yourPoints,
  });

  /// `COMPLETED`, `FORFEIT` or `ABANDONED` (no placements).
  final String endReason;
  final int? yourPlacement;
  final BattleOutcome? yourOutcome;
  final int? yourScore;

  /// What this battle adds to the player's `BATTLES` leaderboards (`08` §6.1). They show it
  /// later, while [arePointsPending].
  final int? yourPoints;
  final List<ParticipantPlacement> placements;

  /// Ledger points arrive later; false when this mode earns none (DEC-41).
  final bool arePointsPending;
}

/// `error`: a protocol problem not tied to an ack, for example `NO_CONTENT`.
class BattleServerError extends BattleServerEvent {
  const BattleServerError({
    required super.serverTime,
    required this.code,
    required this.message,
  });

  final String code;
  final String message;
}

/// An event this app version does not know: ignored, not fatal.
class UnknownBattleEvent extends BattleServerEvent {
  const UnknownBattleEvent({
    required super.serverTime,
    required this.type,
    super.battleId,
    super.seq,
  });

  final String type;
}

/// Parses one server event. [eventName] is the Socket.IO event; the envelope repeats it in
/// `type`. Throws [FormatException] when a known event breaks the contract.
BattleServerEvent parseBattleServerEvent(String eventName, Object? payload) {
  final envelope = JsonObjectReader(payload, eventName);
  final serverTime = envelope.readTimestamp('serverTime');
  final data = envelope.readObject('data');

  switch (eventName) {
    case 'matchmaking:queued':
      return MatchmakingQueued(
        serverTime: serverTime,
        ticketId: data.readString('ticketId'),
        gameType: switch (data.readOptionalString('gameType')) {
          final code? => findGameTypeByCode(code),
          null => null,
        },
        queuedAt: data.readTimestamp('queuedAt'),
        botFallbackAt: data.readOptionalTimestamp('botFallbackAt'),
      );
    case 'matchmaking:timeout':
      return MatchmakingTimedOut(serverTime: serverTime);
    case 'room:updated':
      return RoomUpdated(
        serverTime: serverTime,
        roomId: envelope.readString('roomId'),
        version: envelope.readInt('version'),
        room: readBattleRoom(data.readObject('room')),
      );
    case 'room:removed':
      return RoomRemoved(
        serverTime: serverTime,
        roomId: data.readString('roomId'),
      );
    case 'room:closed':
      return RoomClosed(
        serverTime: serverTime,
        roomId: data.readString('roomId'),
        reason: data.readString('reason'),
      );
    case 'error':
      return BattleServerError(
        serverTime: serverTime,
        code: data.readString('code'),
        message: data.readOptionalString('message') ?? '',
      );
  }

  // Every other event belongs to a battle.
  final id = envelope.readString('battleId');
  final sequence = envelope.readInt('seq');
  switch (eventName) {
    case 'battle:found':
      return BattleFound(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        gameType: findGameTypeByCode(data.readString('gameType')),
        isRoomBattle: data.readOptionalString('mode') == 'ROOM',
        players: _readPlayers(data),
        youParticipantId: data.readString('youParticipantId'),
        publicConfig: data.readObject('config').json,
        readyDeadlineAt: data.readTimestamp('readyDeadlineAt'),
        segments: readBattleSegments(data),
      );
    case 'segment:start':
      return SegmentStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        segmentNo: data.readInt('segmentNo'),
        gameType: findGameTypeByCode(data.readString('gameType')),
        roundCount: data.readInt('roundCount'),
        firstRoundNo: data.readInt('firstRoundNo'),
        publicConfig: data.readObject('config').json,
      );
    case 'segment:end':
      return SegmentEnded(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        segmentNo: data.readInt('segmentNo'),
        results: readSegmentResults(data.readObjectList('results')),
      );
    case 'battle:cancelled':
      return BattleCancelled(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        reason: data.readString('reason'),
      );
    case 'battle:started':
      return BattleStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        startedAt: data.readTimestamp('startedAt'),
        players: _readPlayers(data),
      );
    case 'battle:rps-start':
      return RockPaperScissorsStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        attempt: data.readInt('attempt'),
        pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
      );
    case 'battle:rps-result':
      return RockPaperScissorsResult(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        attempt: data.readInt('attempt'),
        picks: readRockPaperScissorsPicks(data.readObjectList('picks')),
        winnerId: data.readOptionalString('winnerId'),
        decidedBy: data.readOptionalString('decidedBy'),
      );
    case 'round:start':
      if (data.json.containsKey('isImposter')) {
        final secret = data.readOptionalObject('secret');
        return ImposterRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          order: data.readStringList('order'),
          clueRounds: data.readInt('clueRounds'),
          maxClueLength: data.readInt('maxClueLength'),
          isImposter: data.readBool('isImposter'),
          secret: secret == null ? null : _readEntityRef(secret),
        );
      }
      if (data.json.containsKey('roomCount')) {
        return ThreadRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          roomCount: data.readInt('roomCount'),
          room: readThreadRoomView(data.readObject('room'))!,
          roundDeadlineAt: data.readTimestamp('roundDeadlineAt'),
          jumpsLeft: data.readInt('jumpsLeft'),
        );
      }
      if (data.json.containsKey('goalsSince')) {
        return BridgeRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          size: data.readInt('size'),
          clubs: [
            for (final club in data.readObjectList('clubs'))
              _readEntityRef(club),
          ],
          lines: readBridgeLines(data.readObjectList('lines')),
          firstPickerId: data.readString('firstPickerId'),
          goalsSince: data.readString('goalsSince'),
        );
      }
      if (data.json.containsKey('seed')) {
        return OneTwoRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          seed: _readEntityRef(data.readObject('seed')),
          passerId: data.readString('passerId'),
        );
      }
      if (data.json.containsKey('shown')) {
        return LineupRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          title: data.readString('title'),
          slots: readLineupSlots(data.readObjectList('slots')),
          shown: [
            for (final name in data.readObjectList('shown'))
              _readEntityRef(name),
          ],
          roundDeadlineAt: data.readTimestamp('roundDeadlineAt'),
          hintsAt: data.readOptionalTimestamp('hintsAt'),
        );
      }
      if (data.json.containsKey('sides')) {
        return HexRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          size: data.readInt('size'),
          board: data.readStringList('board'),
          sides: readHexSides(data.readObject('sides')),
          firstPickerParticipantId: data.readString('firstPickerParticipantId'),
          pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
          clearsLeft: readIntMap(data.readObject('clearsLeft')),
        );
      }
      if (data.json.containsKey('questions')) {
        return VaultRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          questions: data.readStringList('questions'),
          slotCount: data.readInt('slotCount'),
          roundDeadlineAt: data.readTimestamp('roundDeadlineAt'),
          firstLeakAt: data.readOptionalTimestamp('firstLeakAt'),
        );
      }
      if (data.json.containsKey('lists')) {
        return AuctionRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          lists: readAuctionListOffers(data.readObjectList('lists')),
          pickerParticipantId: data.readString('pickerParticipantId'),
          pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
        );
      }
      if (data.json.containsKey('criteria')) {
        return MinesRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          criteria: readMinesCriteria(data.readObjectList('criteria')),
          answerCount: data.readInt('answerCount'),
          minesPerPlayer: data.readInt('minesPerPlayer'),
          hearts: data.readInt('hearts'),
          buryDeadlineAt: data.readTimestamp('buryDeadlineAt'),
          firstTurnParticipantId: data.readString('firstTurnParticipantId'),
        );
      }
      if (data.json.containsKey('rows')) {
        return GridRoundStarted(
          serverTime: serverTime,
          battleId: id,
          seq: sequence,
          roundNo: data.readInt('roundNo'),
          rows: readGridCriteria(data.readObjectList('rows')),
          cols: readGridCriteria(data.readObjectList('cols')),
          firstTurnParticipantId: data.readString('firstTurnParticipantId'),
        );
      }
      return RevealRoundStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        answerKind: RoundAnswerKind(data.readString('answerKind')),
        stepCount: data.readInt('stepCount'),
      );
    case 'round:clue':
      return ClueRevealed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        index: data.readInt('index'),
        clue: data.readString('clue'),
        nextClueAt: data.readOptionalTimestamp('nextClueAt'),
      );
    case 'round:buzzed':
      return RoundBuzzed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        answerDeadlineAt: data.readTimestamp('answerDeadlineAt'),
      );
    case 'round:wrong':
      return WrongAnswerGiven(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        answer: _readShownAnswer(data.readOptionalObject('answer')),
        hasTimedOut: data.readBool('timedOut'),
      );
    case 'round:resumed':
      return RevealResumed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        nextClueAt: data.readOptionalTimestamp('nextClueAt'),
      );
    case 'grid:turn':
      return GridTurnStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        attemptsLeft: data.readInt('attemptsLeft'),
      );
    case 'grid:claimed':
      return GridCellClaimed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        cell: _readCell(data.readObject('cell')),
        participantId: data.readString('participantId'),
        player: _readEntityRef(data.readObject('player')),
      );
    case 'grid:missed':
      final cell = data.readOptionalObject('cell');
      final answer = data.readOptionalObject('answer');
      return GridTurnMissed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        cell: cell == null ? null : _readCell(cell),
        participantId: data.readString('participantId'),
        answer: answer == null ? null : _readEntityRef(answer),
        hasTimedOut: data.readBool('timedOut'),
        wasSkipped: data.readBool('skipped'),
      );
    case 'auction:picked':
      return AuctionListPicked(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        list: data.readInt('list'),
        title: data.readString('title'),
        answerCount: data.readInt('answerCount'),
        wasPickedByServer: data.readBool('auto'),
      );
    case 'auction:turn':
      return AuctionTurnStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        currentBid: data.readOptionalInt('currentBid'),
        currentBidderId: data.readOptionalString('currentBidderId'),
      );
    case 'auction:bid':
      return AuctionBidPlaced(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        amount: data.readInt('amount'),
        isAllIn: data.readBool('allIn'),
      );
    case 'auction:proof':
      return AuctionProofStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        proverParticipantId: data.readString('proverParticipantId'),
        amount: data.readInt('amount'),
        maxWrong: data.readInt('maxWrong'),
        proofDeadlineAt: data.readTimestamp('proofDeadlineAt'),
        reason: switch (data.readString('reason')) {
          'CALL' => AuctionProofReason.call,
          'ALL_IN' => AuctionProofReason.allIn,
          'TIMEOUT' => AuctionProofReason.timeout,
          _ => AuctionProofReason.unknown,
        },
      );
    case 'auction:answered':
      final answeredPlayer = data.readOptionalObject('player');
      return AuctionAnswered(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        phase: switch (data.readString('phase')) {
          'PROOF' => AuctionAnswerPhase.proof,
          'STEAL' => AuctionAnswerPhase.steal,
          _ => AuctionAnswerPhase.unknown,
        },
        outcome: switch (data.readString('outcome')) {
          'CORRECT' => AuctionAnswerOutcome.correct,
          'WRONG' => AuctionAnswerOutcome.wrong,
          'REPEATED' => AuctionAnswerOutcome.repeated,
          _ => AuctionAnswerOutcome.unknown,
        },
        player: answeredPlayer == null ? null : _readEntityRef(answeredPlayer),
        found: data.readInt('found'),
        strikes: data.readInt('strikes'),
      );
    case 'hex:turn':
      return HexTurnStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
      );
    case 'hex:race':
      return HexRaceStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        cell: data.readInt('cell'),
        pickedBy: data.readString('pickedBy'),
        wasPickedByServer: data.readBool('auto'),
        wasCleared: data.readBool('cleared'),
        question: data.readString('question'),
        letter: data.readString('letter'),
        answerDeadlineAt: data.readTimestamp('answerDeadlineAt'),
      );
    case 'hex:answered':
      final wrongPlayer = data.readOptionalObject('player');
      return HexWrongAnswer(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        lockedUntil: data.readTimestamp('lockedUntil'),
        player: wrongPlayer == null ? null : _readEntityRef(wrongPlayer),
      );
    case 'hex:claimed':
      return HexCellClaimed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        cell: data.readInt('cell'),
        participantId: data.readString('participantId'),
        player: _readEntityRef(data.readObject('player')),
        rightNames: [
          for (final name in data.readObjectList('rightNames'))
            _readEntityRef(name),
        ],
      );
    case 'hex:expired':
      return HexRaceExpired(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        cell: data.readInt('cell'),
        rightNames: [
          for (final name in data.readObjectList('rightNames'))
            _readEntityRef(name),
        ],
      );
    case 'oneTwo:offer':
      return OneTwoOffered(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        ball: _readEntityRef(data.readObject('ball')),
        passerId: data.readString('passerId'),
        passTypes: data.readStringList('passTypes'),
        pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
      );
    case 'oneTwo:passed':
      return OneTwoPassed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        passType: data.readString('passType'),
        receiverId: data.readString('receiverId'),
        answerDeadlineAt: data.readTimestamp('answerDeadlineAt'),
        isRandom: data.readBool('random'),
      );
    case 'oneTwo:returned':
      return OneTwoReturned(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        entity: _readEntityRef(data.readObject('entity')),
        passType: data.readString('passType'),
        evidence: data.readString('evidence'),
        participantId: data.readString('participantId'),
      );
    case 'oneTwo:missed':
      final entity = data.readOptionalObject('entity');
      return OneTwoMissed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        reason: data.readString('reason'),
        entity: entity == null ? null : _readEntityRef(entity),
      );
    case 'thread:progress':
      return ThreadProgressed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        room: data.readInt('room'),
        hasJumped: data.readBool('jumped'),
        question: readThreadRoomView(data.readOptionalObject('question')),
      );
    case 'thread:locked':
      final matched = data.readOptionalObject('entity');
      return ThreadLockedOut(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        lockedUntil: data.readTimestamp('lockedUntil'),
        entity: matched == null ? null : _readEntityRef(matched),
        question: readThreadRoomView(data.readOptionalObject('question')),
      );
    case 'thread:jumped':
      return ThreadJumped(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        room: data.readInt('room'),
        question: readThreadRoomView(data.readOptionalObject('question')),
      );
    case 'thread:hint':
      return ThreadHinted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        room: data.readInt('room'),
        letter: data.readOptionalString('letter'),
      );
    case 'imposter:turn':
      return ImposterTurnStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        turn: ImposterTurnView(
          participantId: data.readString('participantId'),
          clueRound: data.readInt('clueRound'),
          clueDeadlineAt: data.readTimestamp('clueDeadlineAt'),
        ),
      );
    case 'imposter:clue':
      return ImposterClueGiven(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        clue: readImposterClue(data),
      );
    case 'imposter:vote-open':
      return ImposterVoteOpened(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        voteDeadlineAt: data.readTimestamp('voteDeadlineAt'),
      );
    case 'imposter:voted':
      return ImposterVoted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
      );
    case 'imposter:revealed':
      return ImposterRevealed(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        imposterId: data.readString('imposterId'),
        votes: readImposterVotes(data.readObject('votes')),
        isCaught: data.readBool('caught'),
        guessDeadlineAt: data.readOptionalTimestamp('guessDeadlineAt'),
      );
    case 'bridge:turn':
      return BridgeTurnStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
      );
    case 'bridge:question':
      return BridgeQuestionAsked(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        line: data.readInt('line'),
        clubs: [
          for (final club in data.readObjectList('clubs')) _readEntityRef(club),
        ],
        wasPickedByServer: data.readBool('auto'),
        answerDeadlineAt: data.readTimestamp('answerDeadlineAt'),
      );
    case 'bridge:drawn':
      final scorer = data.readOptionalObject('scorer');
      final matched = data.readOptionalObject('entity');
      return BridgeLineDrawn(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        line: data.readInt('line'),
        participantId: data.readString('participantId'),
        isRight: data.readBool('right'),
        result: data.readString('result'),
        scorer: scorer == null ? null : _readEntityRef(scorer),
        evidence: data.json.containsKey('evidence')
            ? data.readStringList('evidence')
            : const [],
        entity: matched == null ? null : _readEntityRef(matched),
        closedSquares: [
          for (final square in data.readObjectList('squares'))
            BridgeSquareClosed(
              square: square.readInt('square'),
              ownerId: square.readOptionalString('ownerId'),
            ),
        ],
        scores: readIntMap(data.readObject('scores')),
      );
    case 'lineup:placed':
      return LineupNamePlaced(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        slot: data.readInt('slot'),
        player: _readEntityRef(data.readObject('player')),
        participantId: data.readOptionalString('participantId'),
      );
    case 'lineup:wrong':
      final wrongName = data.readOptionalObject('player');
      return LineupWrongName(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        player: wrongName == null ? null : _readEntityRef(wrongName),
      );
    case 'lineup:accused':
      final fake = data.readOptionalObject('player');
      return LineupAccused(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        isRight: data.readBool('right'),
        player: fake == null ? null : _readEntityRef(fake),
      );
    case 'lineup:hint':
      return LineupHintsGiven(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        letters: readLineupLetters(data.readObjectList('letters')),
      );
    case 'vault:tried':
      return VaultTried(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        tries: data.readInt('tries'),
      );
    case 'vault:leak':
      return VaultAnswerLeaked(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        position: data.readInt('position'),
        answer: data.readInt('answer'),
        nextLeakAt: data.readOptionalTimestamp('nextLeakAt'),
      );
    case 'auction:steal':
      return AuctionStealStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        stealerParticipantId: data.readString('stealerParticipantId'),
        names: data.readInt('names'),
        stealDeadlineAt: data.readTimestamp('stealDeadlineAt'),
      );
    case 'mines:turn':
      return MinesTurnStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        turnNo: data.readInt('turnNo'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        yourMines: data.json.containsKey('yourMines')
            ? readMines(data.readObjectList('yourMines'))
            : null,
      );
    case 'mines:answered':
      final player = data.readOptionalObject('player');
      return MinesAnswered(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        outcome: findMinesAnswerOutcomeByCode(data.readString('outcome')),
        player: player == null ? null : _readEntityRef(player),
        buriedByParticipantId: data.readOptionalString('buriedBy'),
        heartsByParticipant: readCountsByParticipant(
          data.readObjectList('hearts'),
          'hearts',
        ),
        answersLeft: data.readInt('answersLeft'),
        minesLeftByParticipant: readCountsByParticipant(
          data.readObjectList('minesLeft'),
          'minesLeft',
        ),
      );
    case 'mines:scanned':
      return MinesScanned(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        result: switch (data.readOptionalString('result')) {
          'MINE' => MineScanResult.mine,
          'CLEAR' => MineScanResult.clear,
          _ => null,
        },
      );
    case 'round:result':
      return RoundEnded(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        questionId: data.readString('questionId'),
        winnerParticipantIds: data.readStringList('winnerParticipantIds'),
        reveal: data.readObject('reveal').json,
        pointsByParticipant: {
          for (final points in data.readObjectList('points'))
            points.readString('participantId'): points.readInt('points'),
        },
        scores: readParticipantScores(data.readObjectList('scores')),
      );
    case 'player:disconnected':
      return PlayerDisconnected(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        participantId: data.readString('participantId'),
        graceUntil: data.readTimestamp('graceUntil'),
      );
    case 'player:reconnected':
      return PlayerReconnected(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        participantId: data.readString('participantId'),
      );
    case 'player:forfeited':
      return PlayerForfeited(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        participantId: data.readString('participantId'),
        reason: data.readString('reason'),
      );
    case 'battle:completed':
      final you = data.readOptionalObject('you');
      return BattleCompleted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        endReason: data.readString('endReason'),
        yourPlacement: you?.readOptionalInt('placement'),
        yourOutcome: switch (you?.readOptionalString('outcome')) {
          'WIN' => BattleOutcome.win,
          'LOSS' => BattleOutcome.loss,
          'DRAW' => BattleOutcome.draw,
          null => null,
          _ => BattleOutcome.unknown,
        },
        yourScore: you?.readOptionalInt('score'),
        yourPoints: you?.readOptionalInt('points'),
        placements: [
          for (final placement in data.readObjectList('placements'))
            ParticipantPlacement(
              participantId: placement.readString('participantId'),
              placement: placement.readInt('placement'),
              score: placement.readInt('score'),
            ),
        ],
        arePointsPending: data.readBool('pointsPending'),
      );
    default:
      return UnknownBattleEvent(
        serverTime: serverTime,
        type: eventName,
        battleId: id,
        seq: sequence,
      );
  }
}

List<RockPaperScissorsPick> readRockPaperScissorsPicks(
  List<JsonObjectReader> picks,
) => [
  for (final pick in picks)
    RockPaperScissorsPick(
      participantId: pick.readString('participantId'),
      choice: findRockPaperScissorsChoiceByCode(pick.readString('choice')),
      wasPickedByServer: pick.readBool('auto'),
    ),
];

List<ParticipantScore> readParticipantScores(List<JsonObjectReader> scores) => [
  for (final score in scores)
    ParticipantScore(
      participantId: score.readString('participantId'),
      score: score.readInt('score'),
    ),
];

List<BattlePlayer> readBattlePlayers(List<JsonObjectReader> players) => [
  for (final player in players)
    () {
      final user = player.readOptionalObject('user');
      final bot = player.readOptionalObject('bot');
      return BattlePlayer(
        participantId: player.readString('participantId'),
        kind: switch (player.readString('kind')) {
          'HUMAN' => BattlePlayerKind.human,
          'BOT' => BattlePlayerKind.bot,
          _ => BattlePlayerKind.unknown,
        },
        seat: player.readInt('seat'),
        displayName:
            user?.readString('displayName') ??
            bot?.readString('displayName') ??
            '',
        userId: user?.readString('id'),
        avatarUrl:
            user?.readOptionalString('avatarUrl') ??
            bot?.readOptionalString('avatarUrl'),
        hasForfeited: player.readOptionalBool('forfeited') ?? false,
      );
    }(),
];

List<BattlePlayer> _readPlayers(JsonObjectReader data) =>
    readBattlePlayers(data.readObjectList('players'));

List<GridCriterion> readGridCriteria(List<JsonObjectReader> criteria) => [
  for (final criterion in criteria)
    GridCriterion(
      kind: switch (criterion.readString('kind')) {
        'CLUB' => GridCriterionKind.club,
        'NATIONALITY' => GridCriterionKind.nationality,
        'COMPETITION_WON' => GridCriterionKind.competitionWon,
        _ => GridCriterionKind.unknown,
      },
      entity: _readEntityRef(criterion.readObject('entity')),
    ),
];

Map<String, HexSide> readHexSides(JsonObjectReader sides) => {
  for (final participantId in sides.json.keys)
    participantId.toString(): findHexSideByCode(
      sides.readString(participantId.toString()),
    ),
};

/// A room as the socket sends it (`room:updated`, the `room:resync` ack).
/// `segments` of `battle:found` or a snapshot; empty when the server sends none.
List<BattleSegment> readBattleSegments(JsonObjectReader data) => [
  if (data.json.containsKey('segments'))
    for (final segment in data.readObjectList('segments'))
      BattleSegment(
        segmentNo: segment.readInt('segmentNo'),
        gameType: findGameTypeByCode(segment.readString('gameType')),
        roundCount: segment.readInt('roundCount'),
        results: segment.json.containsKey('results')
            ? readSegmentResults(segment.readObjectList('results'))
            : null,
      ),
];

List<SegmentResult> readSegmentResults(List<JsonObjectReader> results) => [
  for (final line in results)
    SegmentResult(
      participantId: line.readString('participantId'),
      points: line.readInt('points'),
      place: line.readInt('place'),
      placePoints: line.readInt('placePoints'),
    ),
];

BattleRoom readBattleRoom(JsonObjectReader room) => BattleRoom(
  id: room.readString('id'),
  code: room.readString('code'),
  status: findRoomStatusByCode(room.readString('status')),
  host: _readPublicUser(room.readObject('host')),
  members: [
    for (final member in room.readObjectList('members'))
      BattleRoomMember(
        user: _readPublicUser(member.readObject('user')),
        joinedAt: member.readTimestamp('joinedAt'),
      ),
  ],
  maxPlayers: room.readInt('maxPlayers'),
  gameType: findGameTypeByCode(room.readString('gameType')),
  segments: room.json.containsKey('segments')
      ? [
          for (final segment in room.readObjectList('segments'))
            RoomSegment(
              gameType: findGameTypeByCode(segment.readString('gameType')),
              roundCount: segment.readInt('roundCount'),
            ),
        ]
      : const [],
  expiresAt: room.readTimestamp('expiresAt'),
  createdAt: room.readTimestamp('createdAt'),
  difficultyLevel: findRoomDifficultyLevelByCode(
    room.readOptionalString('difficultyLevel') ?? 'MIXED',
  ),
  topics: room.json.containsKey('topics')
      ? room.readStringList('topics')
      : const [],
  currentBattleId: room.readOptionalString('currentBattleId'),
);

PublicUser _readPublicUser(JsonObjectReader user) => PublicUser(
  id: user.readString('id'),
  displayName: user.readString('displayName'),
  username: user.readOptionalString('username'),
  avatarUrl: user.readOptionalString('avatarUrl'),
);

List<BridgeLine> readBridgeLines(List<JsonObjectReader> lines) => [
  for (final line in lines)
    BridgeLine(
      line: line.readInt('line'),
      from: line.readInt('from'),
      to: line.readInt('to'),
    ),
];

Map<String, int> readIntMap(JsonObjectReader values) => {
  for (final key in values.json.keys)
    key.toString(): values.readInt(key.toString()),
};

List<AuctionListOffer> readAuctionListOffers(List<JsonObjectReader> lists) => [
  for (final list in lists)
    AuctionListOffer(
      title: list.readString('title'),
      answerCount: list.readInt('answerCount'),
    ),
];

List<MinesCriterion> readMinesCriteria(List<JsonObjectReader> criteria) => [
  for (final criterion in criteria)
    MinesCriterion(
      kind: switch (criterion.readString('kind')) {
        'CLUB' => MinesCriterionKind.club,
        'NATIONALITY' => MinesCriterionKind.nationality,
        'DECADE' => MinesCriterionKind.decade,
        _ => MinesCriterionKind.unknown,
      },
      entity: switch (criterion.readOptionalObject('entity')) {
        final entity? => _readEntityRef(entity),
        null => null,
      },
      fromYear: criterion.readOptionalInt('fromYear'),
    ),
];

/// Mines as the server sends them in acks, events and snapshots (`exploded` may be missing).
List<MineRef> readMines(List<JsonObjectReader> mines) => [
  for (final mine in mines)
    MineRef(
      player: _readEntityRef(mine.readObject('player')),
      wasBuriedByServer: mine.readBool('auto'),
      hasExploded: mine.readOptionalBool('exploded') ?? false,
    ),
];

/// `[{ participantId, <field> }]` → participant id → count.
Map<String, int> readCountsByParticipant(
  List<JsonObjectReader> counts,
  String field,
) => {
  for (final count in counts)
    count.readString('participantId'): count.readInt(field),
};

EntityRef readEntityRef(JsonObjectReader entity) => _readEntityRef(entity);

List<LineupSlotSpec> readLineupSlots(List<JsonObjectReader> slots) => [
  for (final slot in slots)
    LineupSlotSpec(
      slot: slot.readInt('slot'),
      line: slot.readString('line'),
      role: slot.readOptionalString('role'),
      isCaptain: slot.readBool('captain'),
    ),
];

Map<int, String> readLineupLetters(List<JsonObjectReader> letters) => {
  for (final letter in letters)
    letter.readInt('slot'): letter.readString('letter'),
};

GridCell readGridCell(JsonObjectReader cell) => _readCell(cell);

GridCell _readCell(JsonObjectReader cell) =>
    GridCell(row: cell.readInt('row'), col: cell.readInt('col'));

EntityRef _readEntityRef(JsonObjectReader entity) => EntityRef(
  entityId: entity.readString('entityId'),
  name: entity.readString('name'),
);

ShownAnswer? _readShownAnswer(JsonObjectReader? answer) {
  if (answer == null) return null;
  if (answer.json.containsKey('number')) {
    return ShownAnswer(number: answer.readNumber('number'));
  }
  return ShownAnswer(entity: _readEntityRef(answer));
}

/// Reads typed fields from a decoded JSON object and names the event and field in every
/// [FormatException], so a contract break is easy to find in logs.
class JsonObjectReader {
  JsonObjectReader(Object? value, this.context)
    : json = value is Map
          ? value.cast<String, Object?>()
          : throw FormatException('$context: expected a JSON object');

  final Map<String, Object?> json;
  final String context;

  T _read<T>(String key) {
    final value = json[key];
    if (value is T) return value;
    throw FormatException('$context: "$key" should be $T, got $value');
  }

  T? _readOptional<T>(String key) {
    final value = json[key];
    if (value == null || value is T) return value as T?;
    throw FormatException('$context: "$key" should be $T, got $value');
  }

  String readString(String key) => _read<String>(key);
  String? readOptionalString(String key) => _readOptional<String>(key);
  int readInt(String key) => _read<num>(key).toInt();
  int? readOptionalInt(String key) => _readOptional<num>(key)?.toInt();
  num readNumber(String key) => _read<num>(key);
  bool readBool(String key) => _read<bool>(key);
  bool? readOptionalBool(String key) => _readOptional<bool>(key);

  DateTime readTimestamp(String key) {
    final timestamp = DateTime.tryParse(readString(key));
    if (timestamp == null) {
      throw FormatException('$context: "$key" is not a timestamp');
    }
    return timestamp.toUtc();
  }

  DateTime? readOptionalTimestamp(String key) =>
      json[key] == null ? null : readTimestamp(key);

  JsonObjectReader readObject(String key) =>
      JsonObjectReader(json[key], '$context.$key');

  JsonObjectReader? readOptionalObject(String key) =>
      json[key] == null ? null : readObject(key);

  List<JsonObjectReader> readObjectList(String key) => [
    for (final (index, item) in _read<List<Object?>>(key).indexed)
      JsonObjectReader(item, '$context.$key[$index]'),
  ];

  List<String> readStringList(String key) =>
      _read<List<Object?>>(key).cast<String>();
}
