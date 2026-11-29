import 'package:flutter/material.dart';

import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/features/account/presentation/view_models/account_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Delete your account?": true when the player confirms.
Future<bool?> askToConfirmAccountDeletion(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleteAccountTitle),
      content: Text(l10n.deleteAccountConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          key: const Key('confirm-delete-account'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.deleteAccountConfirmButton),
        ),
      ],
    ),
  );
}

/// "Confirm it's you": Google, or a dev account on the dev flavor. Null when cancelled.
Future<ReauthenticationChoice?> askHowToReauthenticate(
  BuildContext context,
  AppConfig config,
) async {
  final l10n = AppLocalizations.of(context);
  final choice = await showDialog<_ReauthenticationMethod>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.confirmIdentityTitle),
      content: Text(l10n.confirmIdentityBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.cancelButton),
        ),
        if (config.isDevFlavor)
          TextButton(
            key: const Key('reauthenticate-with-dev-account'),
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(_ReauthenticationMethod.devAccount),
            child: Text(l10n.openDevSignInButton),
          ),
        if (config.isGoogleSignInConfigured)
          FilledButton(
            key: const Key('reauthenticate-with-google'),
            onPressed: () =>
                Navigator.of(dialogContext).pop(_ReauthenticationMethod.google),
            child: Text(l10n.continueWithGoogleButton),
          ),
      ],
    ),
  );
  switch (choice) {
    case _ReauthenticationMethod.google:
      return const ReauthenticateWithGoogle();
    case _ReauthenticationMethod.devAccount:
      if (!context.mounted) return null;
      final subject = await showDialog<String>(
        context: context,
        builder: (_) => const _DevSubjectDialog(),
      );
      return subject == null ? null : ReauthenticateWithDevAccount(subject);
    case null:
      return null;
  }
}

enum _ReauthenticationMethod { google, devAccount }

/// Owns its text controller: `showDialog` completes when the dialog is popped, but the field
/// stays on screen during the closing animation, so the controller is disposed with the
/// dialog's state, not when the future completes.
class _DevSubjectDialog extends StatefulWidget {
  const _DevSubjectDialog();

  @override
  State<_DevSubjectDialog> createState() => _DevSubjectDialogState();
}

class _DevSubjectDialogState extends State<_DevSubjectDialog> {
  final _subjectController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.devSignInTitle),
      content: TextField(
        key: const Key('reauthenticate-dev-subject'),
        controller: _subjectController,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.devSignInSubjectLabel),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          key: const Key('reauthenticate-dev-submit'),
          onPressed: () {
            final subject = _subjectController.text.trim();
            Navigator.of(context).pop(subject.isEmpty ? null : subject);
          },
          child: Text(l10n.signInButton),
        ),
      ],
    );
  }
}
