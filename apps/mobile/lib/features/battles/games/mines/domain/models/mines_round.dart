import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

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

/// Mines as the server sends them in acks, events and snapshots (`exploded` may be missing).
List<MineRef> readMines(List<JsonObjectReader> mines) => [
  for (final mine in mines)
    MineRef(
      player: readEntityRef(mine.readObject('player')),
      wasBuriedByServer: mine.readBool('auto'),
      hasExploded: mine.readOptionalBool('exploded') ?? false,
    ),
];

enum MinesPhase { burying, turns, closed }

/// A name said in a `MINES` round; [player] is missing when the server hides it.
class MinesSaidAnswer {
  const MinesSaidAnswer({
    required this.participantId,
    required this.outcome,
    this.player,
  });

  final String participantId;
  final MinesAnswerOutcome outcome;
  final EntityRef? player;
}

/// A mine that went off, and who buried it.
class ExplodedMine {
  const ExplodedMine({
    required this.buriedByParticipantId,
    required this.player,
  });

  final String buriedByParticipantId;
  final EntityRef player;
}

/// A `MINES` round (`08` §10): secret burying, then turns with hearts.
class MinesRound extends CurrentRound {
  const MinesRound({
    required int roundNo,
    required this.criteria,
    required this.answerCount,
    required this.phase,
    this.minesPerPlayer,
    this.maxHearts,
    this.buryDeadlineAt,
    this.yourMines = const [],
    this.wrongTriesLeft,
    this.explodedMines = const [],
    this.saidAnswers = const [],
    this.heartsByParticipant = const {},
    this.answersLeft,
    this.minesLeftByParticipant = const {},
    this.turnParticipantId,
    this.turnNo = 0,
    this.turnDeadlineAt,
    this.detectorUsesLeft,
    this.lastScanResult,
    this.yourScanCount = 0,
  }) : super(roundNo);

  final List<MinesCriterion> criteria;
  final int answerCount;
  final MinesPhase phase;

  /// Mines each player buries; from `round:start`, `null` after a snapshot that does not say.
  final int? minesPerPlayer;

  /// Hearts each player starts the round with; from `round:start` only.
  final int? maxHearts;
  final DateTime? buryDeadlineAt;

  /// Only your own mines: the other player's stay on the server until they explode.
  final List<MineRef> yourMines;

  /// `null` until the server says (bury ack or snapshot).
  final int? wrongTriesLeft;
  final List<ExplodedMine> explodedMines;
  final List<MinesSaidAnswer> saidAnswers;
  final Map<String, int> heartsByParticipant;
  final int? answersLeft;
  final Map<String, int> minesLeftByParticipant;
  final String? turnParticipantId;
  final int turnNo;
  final DateTime? turnDeadlineAt;

  /// Your detector uses left; `null` until the server says (snapshot).
  final int? detectorUsesLeft;

  /// Your last detector answer in this round.
  final MineScanResult? lastScanResult;

  /// Detector answers you got in this round, so two answers in a row count even when equal.
  final int yourScanCount;

  MinesRound copyWith({
    MinesPhase? phase,
    List<MineRef>? yourMines,
    int? wrongTriesLeft,
    List<ExplodedMine>? explodedMines,
    List<MinesSaidAnswer>? saidAnswers,
    Map<String, int>? heartsByParticipant,
    int? answersLeft,
    Map<String, int>? minesLeftByParticipant,
    String? turnParticipantId,
    int? turnNo,
    DateTime? turnDeadlineAt,
    int? detectorUsesLeft,
    MineScanResult? lastScanResult,
    int? yourScanCount,
  }) => MinesRound(
    roundNo: roundNo,
    criteria: criteria,
    answerCount: answerCount,
    phase: phase ?? this.phase,
    minesPerPlayer: minesPerPlayer,
    maxHearts: maxHearts,
    buryDeadlineAt: buryDeadlineAt,
    yourMines: yourMines ?? this.yourMines,
    wrongTriesLeft: wrongTriesLeft ?? this.wrongTriesLeft,
    explodedMines: explodedMines ?? this.explodedMines,
    saidAnswers: saidAnswers ?? this.saidAnswers,
    heartsByParticipant: heartsByParticipant ?? this.heartsByParticipant,
    answersLeft: answersLeft ?? this.answersLeft,
    minesLeftByParticipant:
        minesLeftByParticipant ?? this.minesLeftByParticipant,
    turnParticipantId: turnParticipantId ?? this.turnParticipantId,
    turnNo: turnNo ?? this.turnNo,
    turnDeadlineAt: turnDeadlineAt ?? this.turnDeadlineAt,
    detectorUsesLeft: detectorUsesLeft ?? this.detectorUsesLeft,
    lastScanResult: lastScanResult ?? this.lastScanResult,
    yourScanCount: yourScanCount ?? this.yourScanCount,
  );
}
