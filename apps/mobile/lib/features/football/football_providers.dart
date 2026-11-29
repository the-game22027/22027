/// The football composition root: which service and repository the app uses. Tests override
/// [footballRepositoryProvider] with a fake.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/features/football/data/repositories/api_football_repository.dart';
import 'package:the_game/features/football/data/services/football_service.dart';
import 'package:the_game/features/football/domain/repositories/football_repository.dart';

final footballServiceProvider = Provider<FootballService>(
  (ref) => FootballService(ref.watch(apiClientProvider).getFootballApi()),
);

final footballRepositoryProvider = Provider<FootballRepository>(
  (ref) => ApiFootballRepository(ref.watch(footballServiceProvider)),
);
