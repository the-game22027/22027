import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/account/domain/models/account_deletion_outcome.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/presentation/view_models/account_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/account_dialogs.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Asks the player to confirm, asks them to sign in again when the server wants it, then requests
/// the deletion. Used by the account screen and by the settings account group, so both do the same.
Future<void> confirmAndDeleteAccount(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final isConfirmed = await askToConfirmAccountDeletion(context);
  if (isConfirmed != true || !context.mounted) return;

  final config = ref.read(appConfigProvider);
  void showMessage(String message) {
    if (!context.mounted) return;
    TopNotice.show(context, message);
  }

  try {
    final outcome = await ref
        .read(accountViewModelProvider.notifier)
        .deleteAccount(
          askHowToReauthenticate: () => context.mounted
              ? askHowToReauthenticate(context, config)
              : Future.value(),
        );
    switch (outcome) {
      case AccountDeletionRequested():
        return; // Signed out: the router shows the sign-in screen and its notice.
      case ReauthenticatedAsDifferentAccount():
        showMessage(l10n.reauthenticatedAsDifferentAccount);
      case ReauthenticationRequired():
        showMessage(l10n.errorRecentSignInRequired);
      case ReauthenticationCancelled():
        break;
    }
  } on GoogleSignInUnavailableError {
    showMessage(l10n.googleSignInUnavailable);
  } on Object catch (error) {
    showMessage(describeErrorForUser(error, l10n));
  }
}
