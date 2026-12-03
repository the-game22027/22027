import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_provider_buttons.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The ways in on `SignIn.dc.html`: Google, Facebook and X, then "or" and the username +
/// password button (ADR-0031).
class SignInButtons extends StatelessWidget {
  const SignInButtons({
    required this.isGoogleBusy,
    required this.onGoogle,
    required this.onUsernameAndPassword,
    super.key,
  });

  final bool isGoogleBusy;

  /// Null while Google sign-in is not configured.
  final VoidCallback? onGoogle;
  final VoidCallback onUsernameAndPassword;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OAuthProviderButton(
          key: const Key('continue-with-google'),
          badgeText: 'G',
          label: l10n.signInContinueWithGoogle,
          isPrimary: true,
          isBusy: isGoogleBusy,
          onPressed: onGoogle,
        ),
        const SizedBox(height: MatchSpacing.medium),
        // Facebook and X auth endpoints are pending in the backend (DEC-26).
        Row(
          children: [
            Expanded(
              child: OAuthProviderButton(
                key: const Key('continue-with-facebook'),
                badgeText: 'f',
                label: l10n.signInFacebookShort,
                onPressed: null,
              ),
            ),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(
              child: OAuthProviderButton(
                key: const Key('continue-with-x'),
                badgeText: 'X',
                label: l10n.signInXShort,
                onPressed: null,
              ),
            ),
          ],
        ),
        const SizedBox(height: MatchSpacing.medium),
        Row(
          children: [
            const Expanded(child: Divider(color: NightMatchColors.line)),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MatchSpacing.medium,
              ),
              child: Text(
                l10n.signInOr,
                style: context.matchText.caption.copyWith(fontSize: 13),
              ),
            ),
            const Expanded(child: Divider(color: NightMatchColors.line)),
          ],
        ),
        const SizedBox(height: MatchSpacing.medium),
        SizedBox(
          height: MatchSizes.buttonHeight,
          child: OutlinedButton(
            key: const Key('continue-with-username'),
            onPressed: onUsernameAndPassword,
            style: OutlinedButton.styleFrom(
              foregroundColor: NightMatchColors.accent,
              side: const BorderSide(
                color: NightMatchColors.accent,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(MatchRadius.medium),
              ),
            ),
            child: Text(
              '@  ${l10n.signInWithUsernameButton}',
              style: context.matchText.button.copyWith(
                color: NightMatchColors.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
