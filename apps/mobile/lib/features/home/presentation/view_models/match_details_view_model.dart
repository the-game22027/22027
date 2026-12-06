import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/match_prediction_draft.dart';
import 'package:the_game/features/home/presentation/view_models/matches_week_overview.dart';

/// Loads the match details screen (`DetailsNext*` artboards) and saves the prediction draft:
/// the score and, once the lineups are out, the Man of the Match pick (ADR-0037).
class MatchDetailsViewModel extends AsyncNotifier<HubMatchDetailsBundle> {
  MatchDetailsViewModel(this.matchId);

  final String matchId;

  @override
  Future<HubMatchDetailsBundle> build() =>
      ref.read(matchesHubRepositoryProvider).fetchMatchDetails(matchId);

  /// Saves [draft]; the server decides whether it is still open. Returns whether it was saved.
  Future<bool> savePrediction(MatchPredictionDraft draft) async {
    final current = state.value;
    if (current == null) return false;
    final saved = await ref
        .read(matchesHubRepositoryProvider)
        .submitExactScorePrediction(
          matchId: matchId,
          homeGoals: draft.homeGoals,
          awayGoals: draft.awayGoals,
          motmPlayerId: draft.motmPlayerId,
          isDouble: draft.isDouble,
        );
    if (!ref.mounted) return false;
    // The week list shows the pick and where the double sits.
    ref.invalidate(predictionWeekProvider);
    if (state.value case final latest?) {
      state = AsyncData(latest.copyWith(ownPrediction: saved));
    }
    return true;
  }
}

final matchDetailsViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<MatchDetailsViewModel, HubMatchDetailsBundle, String>(
      MatchDetailsViewModel.new,
    );
