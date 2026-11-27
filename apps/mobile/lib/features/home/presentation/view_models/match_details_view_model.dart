import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/home_providers.dart';

/// Loads `Details` (`MatchDetailsScreen`) and submits Man-of-the-Match votes.
class MatchDetailsViewModel extends AsyncNotifier<HubMatchDetailsBundle> {
  MatchDetailsViewModel(this.matchId);

  final String matchId;

  @override
  Future<HubMatchDetailsBundle> build() =>
      ref.read(matchesHubRepositoryProvider).fetchMatchDetails(matchId);

  Future<void> voteForMotm(String playerId) async {
    final current = state.value;
    final poll = current?.motmPoll;
    if (current == null || poll == null) return;

    final optimisticPoll = poll.copyWith(selectedPlayerId: playerId);
    state = AsyncData(current.copyWith(motmPoll: optimisticPoll));

    final updatedPoll = await ref
        .read(matchesHubRepositoryProvider)
        .submitMotmVote(matchId: matchId, playerId: playerId);
    if (!ref.mounted || updatedPoll == null) return;
    if (state.value case final latest?) {
      state = AsyncData(latest.copyWith(motmPoll: updatedPoll));
    }
  }
}

final matchDetailsViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<MatchDetailsViewModel, HubMatchDetailsBundle, String>(
      MatchDetailsViewModel.new,
    );
