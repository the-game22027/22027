import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Notice shown on sign-in right after the player requests account deletion.
class AccountDeletionNoticeBanner extends StatelessWidget {
  const AccountDeletionNoticeBanner({
    required this.message,
    required this.dismissLabel,
    required this.onDismiss,
    super.key,
  });

  final String message;
  final String dismissLabel;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) => SolidCard(
    key: const Key('account-deletion-notice'),
    isHighlighted: true,
    padding: const EdgeInsetsDirectional.fromSTEB(
      MatchSpacing.large,
      MatchSpacing.medium,
      MatchSpacing.small,
      MatchSpacing.small,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: context.matchText.body.copyWith(fontSize: 14)),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(onPressed: onDismiss, child: Text(dismissLabel)),
        ),
      ],
    ),
  );
}

/// Red-card error banner shown above the provider buttons when sign-in fails.
class SignInErrorBanner extends StatelessWidget {
  const SignInErrorBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      border: Border.all(color: NightMatchColors.wrong, width: 1.5),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: context.matchText.caption.copyWith(
          fontSize: 13,
          color: NightMatchColors.wrong,
        ),
      ),
    ),
  );
}
