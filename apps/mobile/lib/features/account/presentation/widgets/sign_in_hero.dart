import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/logo_placeholder.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The logo spot, the app's name and its line, in the middle of `SignIn.dc.html`.
class SignInHero extends StatelessWidget {
  const SignInHero({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoPlaceholder(size: 120, label: l10n.signInLogoPlaceholder),
        const SizedBox(height: MatchSpacing.medium),
        Text(
          l10n.appTitle,
          textAlign: TextAlign.center,
          style: context.matchText.headlineLarge.copyWith(
            fontSize: 52,
            height: 1.1,
          ),
        ),
        const SizedBox(height: MatchSpacing.small),
        Text(
          l10n.signInTagline,
          textAlign: TextAlign.center,
          style: context.matchText.body.copyWith(
            fontSize: 15,
            color: NightMatchColors.muted,
          ),
        ),
      ],
    );
  }
}
