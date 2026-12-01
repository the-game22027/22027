import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

/// Keeps the battle socket open while the player is signed in (WEBSOCKET.md §1, P8e): rooms,
/// invites and battles all speak through it, so a lobby hears who joins, who leaves and the
/// start, and an invite arrives as a banner, wherever the player is in the app. It connects at
/// sign-in and again when the app comes back to the foreground, and closes at sign-out.
///
/// Watched by the root widget so it lives as long as the app.
final foregroundBattleSocketProvider = Provider<void>((ref) {
  bool isSignedIn() => ref.read(sessionControllerProvider).value != null;

  void connectWhenDisconnected() {
    final session = ref.read(battleSessionProvider);
    if (session.connection == BattleSocketStatus.disconnected) {
      ref.read(battleSessionProvider.notifier).connect();
    }
  }

  ref.listen(
    sessionControllerProvider.select((session) => session.value != null),
    (_, hasSession) {
      if (hasSession) {
        connectWhenDisconnected();
      } else {
        ref.read(battleSessionProvider.notifier).disconnect();
      }
    },
    fireImmediately: true,
  );

  final lifecycle = AppLifecycleListener(
    onResume: () {
      if (isSignedIn()) connectWhenDisconnected();
    },
  );
  ref.onDispose(lifecycle.dispose);
});
