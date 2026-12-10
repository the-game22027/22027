import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_mode_tabs.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The small print under the ways in: the terms and privacy line, and when making an account a
/// word on how quick it is.
class SignInLegalText extends StatelessWidget {
  const SignInLegalText({required this.mode, super.key});

  final SignInMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const linkStyle = TextStyle(
      color: NightMatchColors.ink,
      decoration: TextDecoration.underline,
      decorationColor: NightMatchColors.muted,
    );
    return Text.rich(
      TextSpan(
        children: [
          if (mode == SignInMode.register)
            TextSpan(text: '${l10n.signInRegisterHint} '),
          TextSpan(text: l10n.signInLegalPrefix),
          TextSpan(text: l10n.signInLegalTerms, style: linkStyle),
          TextSpan(text: l10n.signInLegalAnd),
          TextSpan(text: l10n.signInLegalPrivacy, style: linkStyle),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
      style: context.matchText.caption,
    );
  }
}
