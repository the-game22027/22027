import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/server_status/domain/models/server_health.dart';
import 'package:the_game/features/server_status/server_status_providers.dart';

/// Checks whether the backend is ready and lets the screen ask again.
class ServerStatusViewModel extends AsyncNotifier<ServerHealth> {
  @override
  Future<ServerHealth> build() =>
      ref.watch(healthRepositoryProvider).checkServerHealth();

  void checkAgain() => ref.invalidateSelf();
}

final serverStatusViewModelProvider =
    AsyncNotifierProvider.autoDispose<ServerStatusViewModel, ServerHealth>(
      ServerStatusViewModel.new,
    );
