import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';

part 'who_holds_round.freezed.dart';

/// A `WHO_HOLDS` (مين معاه؟, `08` §24) round: open-ended room match from pick to host end.
/// Non-owner cards never contain hidden player names or closed tile values.
@freezed
abstract class WhoHoldsRound with _$WhoHoldsRound implements CurrentRound {
  const WhoHoldsRound._();

  const factory WhoHoldsRound({
    required int roundNo,
    @Default(WhoHoldsPhase.picking) WhoHoldsPhase phase,
    String? hostParticipantId,
    required DateTime pickDeadlineAt,
    DateTime? chooseDeadlineAt,
    DateTime? repickDeadlineAt,
    DateTime? nextFlipAt,
    DateTime? lockedUntil,
    DateTime? endsAt,
    @Default(5000) int flipMs,
    @Default(15) int starAt,
    @Default(4000) int wrongLockMs,
    @Default(<String>[]) List<String> seatOrder,
    @Default(<String, WhoHoldsSeat>{}) Map<String, WhoHoldsSeat> seats,
    @Default(<String, WhoHoldsCard>{}) Map<String, WhoHoldsCard> cards,
    WhoHoldsMyCard? myCard,
    WhoHoldsPendingConditions? pendingConditions,
    WhoHoldsNotice? lastNotice,
    WhoHoldsStarMoment? starMoment,
    @Default(<String, WhoHoldsCaughtCard>{})
    Map<String, WhoHoldsCaughtCard> recentCaught,
    WhoHoldsEndSummary? endSummary,
    String? endReason,
  }) = _WhoHoldsRound;

  WhoHoldsSeat seatOf(String participantId) =>
      seats[participantId] ?? WhoHoldsSeat(participantId: participantId);

  WhoHoldsCard? cardOf(String participantId) => cards[participantId];

  bool isHost(String participantId) => hostParticipantId == participantId;

  List<String> get activeSeatIds => [
    for (final id in seatOrder)
      if (seatOf(id).state != WhoHoldsSeatState.left) id,
  ];

  int get readyCount => activeSeatIds
      .where(
        (id) =>
            seatOf(id).state == WhoHoldsSeatState.ready ||
            seatOf(id).state == WhoHoldsSeatState.onTable,
      )
      .length;
}
