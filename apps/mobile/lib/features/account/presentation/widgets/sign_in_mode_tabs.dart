import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/segmented_tabs.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Whether the player came to sign in or to make a new account.
enum SignInMode { signIn, register }

/// The "دخول / حساب جديد" switch of the sign-in and username screens.
class SignInModeTabs extends StatelessWidget {
  const SignInModeTabs({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final SignInMode selected;
  final ValueChanged<SignInMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedTabs<SignInMode>(
      options: [
        (SignInMode.signIn, l10n.signInModeSignIn),
        (SignInMode.register, l10n.signInModeRegister),
      ],
      selected: selected,
      onSelected: (mode) {
        if (mode != selected) onSelected(mode);
      },
    );
  }
}
