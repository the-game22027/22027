import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The accent warning on `PasswordRegister.dc.html`: a forgotten password cannot be recovered yet.
class NoPasswordRecoveryWarning extends StatelessWidget {
  const NoPasswordRecoveryWarning({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => SolidCard(
    key: const Key('no-password-recovery-warning'),
    isHighlighted: true,
    padding: const EdgeInsets.symmetric(
      horizontal: MatchSpacing.medium + 2,
      vertical: MatchSpacing.medium,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.warning_amber_rounded,
          size: 20,
          color: NightMatchColors.accent,
        ),
        const SizedBox(width: MatchSpacing.small + 2),
        Expanded(
          child: Text(
            message,
            style: context.matchText.body.copyWith(fontSize: 13, height: 1.6),
          ),
        ),
      ],
    ),
  );
}

/// "معندكش حساب؟ اعمل حساب" under the main button: muted text and an accent link.
class PasswordFormSwitchLink extends StatelessWidget {
  const PasswordFormSwitchLink({
    required this.prompt,
    required this.linkLabel,
    required this.onPressed,
    super.key,
  });

  final String prompt;
  final String linkLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(prompt, style: context.matchText.caption.copyWith(fontSize: 14)),
      TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, MatchSizes.touchTarget),
          foregroundColor: NightMatchColors.accent,
        ),
        child: Text(
          linkLabel,
          style: context.matchText.label.copyWith(
            color: NightMatchColors.accent,
          ),
        ),
      ),
    ],
  );
}
