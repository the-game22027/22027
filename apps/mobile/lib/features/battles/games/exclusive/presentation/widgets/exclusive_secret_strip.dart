import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Nobody sees what you write" and who already handed in, above your boxes.
class ExclusiveSecretStrip extends StatelessWidget {
  const ExclusiveSecretStrip({required this.lockedNames, super.key});

  final List<String> lockedNames;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.exclusiveSecretHint,
            style: context.matchText.label.copyWith(
              fontSize: 12,
              color: NightMatchColors.accent,
            ),
          ),
        ),
        if (lockedNames.isNotEmpty)
          Text(
            l10n.exclusiveWhoLocked(
              lockedNames.join(l10n.exclusiveNameSeparator),
            ),
            style: context.matchText.caption,
          ),
      ],
    );
  }
}
