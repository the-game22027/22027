/// The battles composition root: which services and repositories the app uses. Tests override
/// the repository providers with fakes.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/engine/data/services/socket_io_battle_connection.dart';
import 'package:the_game/features/battles/engine/domain/ports/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/engine/domain/ports/battle_socket_connection.dart';
import 'package:the_game/features/battles/lobby/data/repositories/api_play_state_repository.dart';
import 'package:the_game/features/battles/lobby/data/repositories/api_room_invites_repository.dart';
import 'package:the_game/features/battles/lobby/data/repositories/api_rooms_repository.dart';
import 'package:the_game/features/battles/lobby/data/services/play_state_service.dart';
import 'package:the_game/features/battles/lobby/data/services/room_invites_service.dart';
import 'package:the_game/features/battles/lobby/data/services/rooms_service.dart';
import 'package:the_game/features/battles/lobby/domain/repositories/play_state_repository.dart';
import 'package:the_game/features/battles/lobby/domain/repositories/room_invites_repository.dart';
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

final roomInvitesRepositoryProvider = Provider<RoomInvitesRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ApiRoomInvitesRepository(
    RoomInvitesService(apiClient.getBattleRoomsApi(), apiClient.getSocialApi()),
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

final battleSocketConnectionProvider = Provider<BattleSocketConnection>((ref) {
  final connection = SocketIoBattleConnection(
    apiBaseUrl: ref.watch(appConfigProvider).apiBaseUrl,
    readAccessToken: () =>
        ref.read(sessionControllerProvider).value?.accessToken,
  );
  ref.onDispose(connection.dispose);
  return connection;
});

/// The device clock, replaceable in tests.
final deviceClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// How a `battle:snapshot` becomes a battle state; tests may replace it.
final battleSnapshotReaderProvider = Provider<ReadBattleSnapshot>(
  (ref) => applyBattleSnapshot,
);

/// Opens the phone's share sheet with a room link; tests replace it.
final roomLinkSharerProvider = Provider<Future<void> Function(String link)>(
  (ref) =>
      (link) => SharePlus.instance.share(ShareParams(text: link)),
);
