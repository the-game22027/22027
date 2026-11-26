import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/account/domain/models/account_deletion_outcome.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/presentation/view_models/account_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/account_dialogs.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Everything about the signed-in player's identity: profile, sessions, deletion, sign-out.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  Future<void> _confirmAndDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context);
    final isConfirmed = await askToConfirmAccountDeletion(context);
    if (isConfirmed != true || !context.mounted) return;

    final config = ref.read(appConfigProvider);
    void showMessage(String message) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isBusy = ref.watch(accountViewModelProvider);
    final errorColor = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: ListView(
        children: [
          ListTile(
            key: const Key('open-profile'),
            leading: const Icon(Icons.badge_outlined),
            title: Text(l10n.profileTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.accountProfile),
          ),
          ListTile(
            key: const Key('open-sessions'),
            leading: const Icon(Icons.devices_outlined),
            title: Text(l10n.sessionsTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.accountSessions),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.all(24),
            child: FilledButton.tonal(
              key: const Key('sign-out'),
              onPressed: isBusy
                  ? null
                  : () => ref.read(accountViewModelProvider.notifier).signOut(),
              child: Text(l10n.signOutButton),
            ),
          ),
          const Divider(),
          ListTile(
            key: const Key('delete-account'),
            enabled: !isBusy,
            leading: Icon(Icons.delete_forever_outlined, color: errorColor),
            title: Text(
              l10n.deleteAccountTitle,
              style: TextStyle(color: errorColor),
            ),
            onTap: () => _confirmAndDeleteAccount(context, ref),
          ),
        ],
      ),
    );
  }
}
