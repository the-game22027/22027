import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

/// A line of a `BRIDGE` board: the two clubs it joins, as indexes into the board's clubs.
class BridgeLine {
  const BridgeLine({required this.line, required this.from, required this.to});

  final int line;
  final int from;
  final int to;
}

/// A square a line closed, and who got it (null: nobody).
class BridgeSquareClosed {
  const BridgeSquareClosed({required this.square, this.ownerId});

  final int square;
  final String? ownerId;
}

enum BridgePhase { picking, answering, closed }

/// A drawn line of a `BRIDGE` board: right lines carry their scorer and the two matches.
class BridgeDrawnLine {
  const BridgeDrawnLine({
    required this.drawnBy,
    required this.isRight,
    this.scorer,
    this.evidence = const [],
  });

  final String drawnBy;
  final bool isRight;
  final EntityRef? scorer;
  final List<String> evidence;
}

/// A `BRIDGE` board (`08` §16): dots and boxes on clubs; a line needs a player who scored against
/// both of its clubs.
class BridgeRound extends CurrentRound {
  const BridgeRound({
    required int roundNo,
    required this.size,
    required this.clubs,
    required this.lines,
    required this.goalsSince,
    required this.turnId,
    required this.phase,
    required this.squares,
    this.drawn = const {},
    this.line,
    this.deadline,
    this.points = const {},
  }) : super(roundNo);

  final int size;

  /// Row by row.
  final List<EntityRef> clubs;
  final List<BridgeLine> lines;

  /// The first season of the goals behind the answers, e.g. `2012-13` (DEC-85).
  final String goalsSince;

  /// Who picks, or answers the picked line.
  final String turnId;
  final BridgePhase phase;

  /// Square owners row by row over `(size − 1)²`; null while open or closed for nobody.
  final List<String?> squares;

  /// Line number → the drawn line; open lines are missing.
  final Map<int, BridgeDrawnLine> drawn;

  /// The picked line, while [phase] is answering.
  final int? line;

  /// The pick or answer deadline from the server; null once the board is over.
  final DateTime? deadline;
  final Map<String, int> points;

  BridgeRound copyWith({
    String? turnId,
    BridgePhase? phase,
    List<String?>? squares,
    Map<int, BridgeDrawnLine>? drawn,
    int? Function()? line,
    DateTime? Function()? deadline,
    Map<String, int>? points,
  }) => BridgeRound(
    roundNo: roundNo,
    size: size,
    clubs: clubs,
    lines: lines,
    goalsSince: goalsSince,
    turnId: turnId ?? this.turnId,
    phase: phase ?? this.phase,
    squares: squares ?? this.squares,
    drawn: drawn ?? this.drawn,
    line: line != null ? line() : this.line,
    deadline: deadline != null ? deadline() : this.deadline,
    points: points ?? this.points,
  );
}
