import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';

part 'high_press_round.freezed.dart';

enum HighPressPhase { turn, proving, closed }

/// The proof that closes a round: who called it and who must name a player.
@freezed
abstract class HighPressProof with _$HighPressProof {
  const factory HighPressProof({
    required PressProofKind kind,
    required String callerId,
    required String proverId,
  }) = _HighPressProof;
}

/// A `HIGH_PRESS` round (`08` §20): cards stacked turn by turn, then one proof. What the player on
/// turn may do ([canStack], [canChallenge], [canClaim]) is the server's, never worked out here.
@freezed
abstract class HighPressRound with _$HighPressRound implements CurrentRound {
  const HighPressRound._();

  const factory HighPressRound({
    required int roundNo,
    required PressCard base,

    /// `pots[depth - 1]` is the pot at that depth.
    @Default(<int>[]) List<int> pots,

    /// Null in a snapshot taken before the round started.
    int? maxDepth,

    /// Not in a snapshot; [canClaim] says whether a claim is allowed now.
    int? claimMinDepth,

    /// The base card first.
    @Default(<StackedPressCard>[]) List<StackedPressCard> stack,
    @Default(0) int pot,
    @Default(HighPressPhase.turn) HighPressPhase phase,
    String? turnParticipantId,
    DateTime? turnDeadlineAt,

    /// The cards dealt to you for this turn; empty when it is not your turn.
    @Default(<PressCard>[]) List<PressCard> yourCards,
    @Default(false) bool canStack,
    @Default(false) bool canChallenge,
    @Default(false) bool canClaim,
    @Default(<String, int>{}) Map<String, int> claimsLeft,

    /// Names said in earlier proofs of this battle; they no longer prove anything.
    @Default(<EntityRef>[]) List<EntityRef> burned,
    HighPressProof? proof,
    DateTime? proveDeadlineAt,
  }) = _HighPressRound;

  int get depth => stack.length;
}
