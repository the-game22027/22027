/// The home composition root: which services and repositories the Matches tab uses.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/features/home/data/repositories/api_home_repository.dart';
import 'package:the_game/features/home/data/repositories/api_matches_hub_repository.dart';
import 'package:the_game/features/home/data/services/home_service.dart';
import 'package:the_game/features/home/data/services/matches_hub_service.dart';
import 'package:the_game/features/home/domain/repositories/home_repository.dart';
import 'package:the_game/features/home/domain/repositories/matches_hub_repository.dart';

/// Injectable UTC clock for date-strip alignment on `HomeScreen` (never raw `DateTime.now()` in UI).
final homeClockProvider = Provider<DateTime Function()>(
  (_) =>
      () => DateTime.now().toUtc(),
);

final homeServiceProvider = Provider<HomeService>(
  (ref) => HomeService(ref.watch(apiClientProvider).getMeApi()),
);

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => ApiHomeRepository(ref.watch(homeServiceProvider)),
);

final matchesHubServiceProvider = Provider<MatchesHubService>((ref) {
  final client = ref.watch(apiClientProvider);
  return MatchesHubService(
    footballApi: client.getFootballApi(),
    predictionsApi: client.getPredictionsApi(),
    leaderboardsApi: client.getLeaderboardsApi(),
  );
});

final matchesHubRepositoryProvider = Provider<MatchesHubRepository>(
  (ref) => ApiMatchesHubRepository(ref.watch(matchesHubServiceProvider)),
);
