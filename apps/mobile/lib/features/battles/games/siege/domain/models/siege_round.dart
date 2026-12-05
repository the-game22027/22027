import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';

part 'siege_round.freezed.dart';

/// Sentinel in [SiegeRound.closedBy] for cells that are still open (`WEBSOCKET.md` §4.3).
const siegeCellOpen = 'OPEN';

enum SiegePhase { playing, closed }

enum SiegeMissReason { wrong, playerAlreadyUsed, timeout, unknown }

/// The most recent successful move on the board (`siege:moved`).
@freezed
abstract class SiegeLastMove with _$SiegeLastMove {
  const factory SiegeLastMove({
    required int turnNo,
    required String participantId,
    required SiegeCoord from,
    required SiegeCoord to,
    required EntityRef answer,
  }) = _SiegeLastMove;
}

/// The most recent miss or timeout on the board (`siege:missed`).
@freezed
abstract class SiegeLastMiss with _$SiegeLastMiss {
  const factory SiegeLastMiss({
    required int turnNo,
    required String participantId,
    required SiegeCoord cell,
    required SiegeMissReason reason,
    String? text,
    String? usedName,
  }) = _SiegeLastMiss;
}

/// One board of الحصار (`SIEGE`, `08` §25): public state driven purely by server events.
@freezed
abstract class SiegeRound with _$SiegeRound implements CurrentRound {
  const SiegeRound._();

  const factory SiegeRound({
    required int roundNo,
    required SiegeBoard board,
    required String firstMoverId,
    @Default(SiegePhase.playing) SiegePhase phase,

    /// Length `size * size`: `'OPEN'`, a `participantId` who moved off the cell, or `null` (burnt).
    required List<String?> closedBy,
    required Map<String, SiegeCoord> positions,
    required Map<String, List<SiegeCoord>> paths,
    @Default(<EntityRef>[]) List<EntityRef> usedNames,
    String? turnParticipantId,
    @Default(0) int turnNo,
    DateTime? turnDeadlineAt,
    @Default(<SiegeCoord>[]) List<SiegeCoord> reachable,
    SiegeLastMove? lastMove,
    SiegeLastMiss? lastMiss,
  }) = _SiegeRound;

  bool isOpenAt(SiegeCoord coord) {
    final index = coord.indexIn(board.size);
    if (index < 0 || index >= closedBy.length) return false;
    return closedBy[index] == siegeCellOpen;
  }

  bool isReachable(SiegeCoord coord) => reachable.contains(coord);
}
