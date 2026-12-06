import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';

part 'match_prediction_draft.freezed.dart';

/// What the player is editing on the details screen before saving: the score and the MOTM pick.
@freezed
abstract class MatchPredictionDraft with _$MatchPredictionDraft {
  const MatchPredictionDraft._();

  const factory MatchPredictionDraft({
    required int homeGoals,
    required int awayGoals,
    String? motmPlayerId,

    /// This prediction should hold the week's double (DEC-104).
    @Default(false) bool isDouble,

    /// The draft equals what the server last confirmed.
    @Default(false) bool isSaved,
    @Default(false) bool isSaving,
  }) = _MatchPredictionDraft;

  /// No saved prediction yet: 0-0 as the design's starting point, not saved.
  factory MatchPredictionDraft.fromSaved(HubOwnPrediction? saved) =>
      saved == null
      ? const MatchPredictionDraft(homeGoals: 0, awayGoals: 0)
      : MatchPredictionDraft(
          homeGoals: saved.homeGoals,
          awayGoals: saved.awayGoals,
          motmPlayerId: saved.motmPlayerId,
          isDouble: saved.isDouble,
          isSaved: true,
        );
}

/// The draft of one match; the screen seeds it from the saved prediction when the bundle loads.
class MatchPredictionDraftNotifier extends Notifier<MatchPredictionDraft?> {
  MatchPredictionDraftNotifier(this.matchId);

  final String matchId;

  /// Goal counts the stepper allows; the server checks its own limit again.
  static const maxGoals = 20;

  @override
  MatchPredictionDraft? build() => null;

  void seedFromSaved(HubOwnPrediction? saved) {
    if (state == null) state = MatchPredictionDraft.fromSaved(saved);
  }

  void changeGoals({required bool isHome, required int delta}) {
    final draft = state;
    if (draft == null) return;
    int clamp(int goals) => (goals + delta).clamp(0, maxGoals);
    state = draft.copyWith(
      homeGoals: isHome ? clamp(draft.homeGoals) : draft.homeGoals,
      awayGoals: isHome ? draft.awayGoals : clamp(draft.awayGoals),
      isSaved: false,
    );
  }

  void pickManOfTheMatch(String playerId) {
    final draft = state;
    if (draft == null) return;
    state = draft.copyWith(motmPlayerId: playerId, isSaved: false);
  }

  void toggleDouble() {
    final draft = state;
    if (draft == null) return;
    state = draft.copyWith(isDouble: !draft.isDouble, isSaved: false);
  }

  void markSaving({required bool isSaving}) {
    final draft = state;
    if (draft != null) state = draft.copyWith(isSaving: isSaving);
  }

  void markSaved() {
    final draft = state;
    if (draft != null) state = draft.copyWith(isSaved: true, isSaving: false);
  }
}

final matchPredictionDraftProvider = NotifierProvider.autoDispose
    .family<MatchPredictionDraftNotifier, MatchPredictionDraft?, String>(
      MatchPredictionDraftNotifier.new,
    );
