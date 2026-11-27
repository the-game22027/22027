import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Holds a tab's place until its screen is built (screens-plan phase 1). Never shipped: each
/// track replaces it with the artboard's screen.
class ScreenComingSoon extends StatelessWidget {
  const ScreenComingSoon({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MatchSpacing.screenGutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.matchText.headline),
            const SizedBox(height: MatchSpacing.small),
            Text(
              AppLocalizations.of(context).commonScreenComingSoon,
              style: context.matchText.body.copyWith(
                color: NightMatchColors.muted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
