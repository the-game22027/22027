import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

enum HexSide { westEast, northSouth }

HexSide findHexSideByCode(String code) =>
    code == 'NORTH_SOUTH' ? HexSide.northSouth : HexSide.westEast;

enum HexPhase { picking, racing, closed }

/// A `HEX` board (`08` §13): pick a cell, race on its question, connect your two sides.
class HexRound extends CurrentRound {
  const HexRound({
    required int roundNo,
    required this.size,
    required this.board,
    required this.owners,
    required this.sides,
    required this.phase,
    required this.turnParticipantId,
    required this.deadline,
    required this.clearsLeft,
    this.racingCell,
    this.question,
    this.letter,
    this.lockedUntil = const {},
    this.lastRightNames = const [],
  }) : super(roundNo);

  final int size;

  /// Each cell's letter in your language, row by row.
  final List<String> board;

  /// Owner of each cell; null when open.
  final List<String?> owners;
  final Map<String, HexSide> sides;
  final HexPhase phase;

  /// Whose pick it is, or who picked the cell being raced.
  final String turnParticipantId;

  /// The pick deadline or the answer deadline.
  final DateTime deadline;
  final Map<String, int> clearsLeft;
  final int? racingCell;
  final String? question;
  final String? letter;

  /// Lockouts of the current race, per participant.
  final Map<String, DateTime> lockedUntil;

  /// The other right names of the last race (for your letter).
  final List<EntityRef> lastRightNames;

  HexRound copyWith({
    List<String?>? owners,
    HexPhase? phase,
    String? turnParticipantId,
    DateTime? deadline,
    Map<String, int>? clearsLeft,
    int? Function()? racingCell,
    String? Function()? question,
    String? Function()? letter,
    Map<String, DateTime>? lockedUntil,
    List<EntityRef>? lastRightNames,
  }) => HexRound(
    roundNo: roundNo,
    size: size,
    board: board,
    owners: owners ?? this.owners,
    sides: sides,
    phase: phase ?? this.phase,
    turnParticipantId: turnParticipantId ?? this.turnParticipantId,
    deadline: deadline ?? this.deadline,
    clearsLeft: clearsLeft ?? this.clearsLeft,
    racingCell: racingCell != null ? racingCell() : this.racingCell,
    question: question != null ? question() : this.question,
    letter: letter != null ? letter() : this.letter,
    lockedUntil: lockedUntil ?? this.lockedUntil,
    lastRightNames: lastRightNames ?? this.lastRightNames,
  );
}
