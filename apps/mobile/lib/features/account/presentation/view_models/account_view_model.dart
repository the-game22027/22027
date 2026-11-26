import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/account_deletion_outcome.dart';
import 'package:the_game/features/account/presentation/view_models/account_deletion_notice.dart';

/// How the player chose to prove it is them before a deletion (ADR-0017 §6).
sealed class ReauthenticationChoice {
  const ReauthenticationChoice();
}

class ReauthenticateWithGoogle extends ReauthenticationChoice {
  const ReauthenticateWithGoogle();
}

class ReauthenticateWithDevAccount extends ReauthenticationChoice {
  const ReauthenticateWithDevAccount(this.subject);

  final String subject;
}

/// The account screen's commands. The state is true while one runs, so its buttons stay off.
class AccountViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  /// On success the router leaves the account screens, so the state is not reset.
  Future<void> signOut() async {
    state = true;
    await ref.read(signOutOfThisDeviceProvider)();
  }

  /// Requests the deletion; when the server wants a fresh sign-in, [askHowToReauthenticate]
  /// lets the player choose one (null = cancelled) and the deletion is tried once more.
  /// Failures are rethrown for the screen to show.
  Future<AccountDeletionOutcome> deleteAccount({
    required Future<ReauthenticationChoice?> Function() askHowToReauthenticate,
  }) async {
    state = true;
    // Read before any await: a deletion ends the session, the router leaves this screen and
    // this view model may be disposed before the notice is shown.
    final deletion = ref.read(requestAccountDeletionProvider);
    final notice = ref.read(accountDeletionNoticeProvider.notifier);
    try {
      var outcome = await deletion();
      if (outcome is ReauthenticationRequired) {
        outcome = switch (await askHowToReauthenticate()) {
          ReauthenticateWithGoogle() => await deletion.afterGoogleSignIn(),
          ReauthenticateWithDevAccount(:final subject) =>
            await deletion.afterDevSignIn(subject),
          null => const ReauthenticationCancelled(),
        };
      }
      if (outcome is AccountDeletionRequested) notice.showNotice();
      return outcome;
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

final accountViewModelProvider =
    NotifierProvider.autoDispose<AccountViewModel, bool>(AccountViewModel.new);
