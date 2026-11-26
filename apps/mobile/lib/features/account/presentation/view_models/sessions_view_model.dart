import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_session.dart';

/// The player's signed-in devices, and signing one of them out.
class SessionsViewModel extends AsyncNotifier<List<PlayerSession>> {
  @override
  Future<List<PlayerSession>> build() =>
      ref.read(sessionsRepositoryProvider).fetchSignedInSessions();

  /// Signs [session] out, then reloads the list. This device is the same as signing out here
  /// (the router then leaves the account screens). A device already signed out elsewhere
  /// (`404`) is not an error; any other failure is returned for the screen to show.
  Future<AppError?> revoke(PlayerSession session) async {
    if (session.isThisDevice) {
      await ref.read(signOutOfThisDeviceProvider)();
      return null;
    }
    try {
      await ref
          .read(sessionsRepositoryProvider)
          .revokeSessionOnServer(session.id);
    } on AppError catch (error) {
      final wasAlreadySignedOut =
          error is ApiProblemError && error.problem.status == 404;
      if (!wasAlreadySignedOut) return error;
    }
    ref.invalidateSelf();
    return null;
  }
}

final sessionsViewModelProvider =
    AsyncNotifierProvider.autoDispose<SessionsViewModel, List<PlayerSession>>(
      SessionsViewModel.new,
    );
