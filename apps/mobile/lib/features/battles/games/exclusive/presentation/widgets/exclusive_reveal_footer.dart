import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_panel.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The bottom of the reveal (artboard `ExclusiveReveal`): "the reveal · name after name" and a
/// way to skip to the end of the rows. Skipping only changes what this screen shows.
class ExclusiveRevealFooter extends StatelessWidget {
  const ExclusiveRevealFooter({
    required this.isDone,
    required this.onSkip,
    super.key,
  });

  final bool isDone;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ExclusivePanelFrame(
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: l10n.exclusiveRevealFooterTitle,
                children: [
                  TextSpan(
                    text: ' · ${l10n.exclusiveRevealFooterHint}',
                    style: context.matchText.label.copyWith(
                      fontWeight: FontWeight.w400,
                      color: NightMatchColors.muted,
                    ),
                  ),
                ],
              ),
              style: context.matchText.label.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (!isDone)
            TextButton.icon(
              onPressed: onSkip,
              iconAlignment: IconAlignment.end,
              style: TextButton.styleFrom(
                foregroundColor: NightMatchColors.muted,
              ),
              icon: const AppIcon(AppIcons.arrowEndSmall, size: 14),
              label: Text(l10n.exclusiveRevealContinue),
            ),
        ],
      ),
    );
  }
}
