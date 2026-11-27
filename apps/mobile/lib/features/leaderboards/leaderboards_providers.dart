/// The leaderboards composition root: which service and repository the app uses. Tests override
/// [leaderboardsRepositoryProvider] with a fake.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/features/leaderboards/data/repositories/api_leaderboards_repository.dart';
import 'package:the_game/features/leaderboards/data/services/leaderboards_service.dart';
import 'package:the_game/features/leaderboards/domain/repositories/leaderboards_repository.dart';

final leaderboardsServiceProvider = Provider<LeaderboardsService>(
  (ref) =>
      LeaderboardsService(ref.watch(apiClientProvider).getLeaderboardsApi()),
);

final leaderboardsRepositoryProvider = Provider<LeaderboardsRepository>(
  (ref) => ApiLeaderboardsRepository(ref.watch(leaderboardsServiceProvider)),
);
