/// The battles composition root: which services and repositories the app uses. Tests override
/// the repository providers with fakes.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/features/battles/lobby/data/repositories/api_play_state_repository.dart';
import 'package:the_game/features/battles/lobby/data/repositories/api_rooms_repository.dart';
import 'package:the_game/features/battles/lobby/data/services/play_state_service.dart';
import 'package:the_game/features/battles/lobby/data/services/rooms_service.dart';
import 'package:the_game/features/battles/lobby/domain/repositories/play_state_repository.dart';
import 'package:the_game/features/battles/lobby/domain/repositories/rooms_repository.dart';

final roomsRepositoryProvider = Provider<RoomsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ApiRoomsRepository(
    RoomsService(
      roomsApi: apiClient.getBattleRoomsApi(),
      battlesApi: apiClient.getBattlesApi(),
    ),
  );
});

final playStateRepositoryProvider = Provider<PlayStateRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ApiPlayStateRepository(
    PlayStateService(
      battlesApi: apiClient.getBattlesApi(),
      meApi: apiClient.getMeApi(),
    ),
  );
});
