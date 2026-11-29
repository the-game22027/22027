import 'package:the_game/core/models/stored_session.dart';

/// The session kept on this device (`core/session`), as the account use cases need it.
abstract interface class LocalSession {
  bool get isSignedIn;

  /// Stores [session]; the router then leaves the sign-in screens.
  Future<void> start(StoredSession session);

  /// Forgets the tokens here; the router then shows the sign-in screen.
  Future<void> end();
}
