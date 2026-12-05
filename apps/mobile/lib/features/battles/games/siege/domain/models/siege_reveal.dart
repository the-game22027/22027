import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';

part 'siege_reveal.freezed.dart';

enum SiegeOutcome { trapped, maxTurns, forfeit, unknown }

/// The `round:result` reveal of a `SIEGE` board (`WEBSOCKET.md` §4.3).
@freezed
abstract class SiegeReveal with _$SiegeReveal {
  const factory SiegeReveal({
    required int roundNo,
    required SiegeOutcome outcome,
    String? trappedId,
    required List<String?> closedBy,
    required Map<String, List<SiegeCoord>> paths,

    /// Up to `revealAnswersPerCell` right names per burnt cell index when `revealAnswersAtEnd` is on.
    @Default(<int, List<String>>{}) Map<int, List<String>> answers,
    @Default(<String>[]) List<String> winnerIds,
    @Default(<String, int>{}) Map<String, int> pointsByParticipant,
  }) = _SiegeReveal;
}
