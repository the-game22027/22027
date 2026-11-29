import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/models/stored_session.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/account/domain/ports/local_session.dart';

/// [LocalSession] over the app's `SessionController`.
class SessionControllerLocalSession implements LocalSession {
  const SessionControllerLocalSession(this._ref);

  final Ref _ref;

  @override
  bool get isSignedIn => _ref.read(sessionControllerProvider).value != null;

  @override
  Future<void> start(StoredSession session) =>
      _ref.read(sessionControllerProvider.notifier).startSession(session);

  @override
  Future<void> end() =>
      _ref.read(sessionControllerProvider.notifier).endSession();
}
