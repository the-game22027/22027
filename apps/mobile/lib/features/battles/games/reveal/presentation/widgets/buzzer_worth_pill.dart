import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "لو جاوبت صح دلوقتي: 14": the server's value of a correct answer now.
class BuzzerWorthPill extends StatelessWidget {
  const BuzzerWorthPill({required this.points, super.key});

  final int points;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 6),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppLocalizations.of(context).battleBuzzerWorthNow,
          style: context.matchText.caption.copyWith(
            fontSize: 14,
            color: NightMatchColors.muted,
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        Text(
          '$points',
          style: context.matchText.digits.copyWith(
            fontSize: 20,
            color: NightMatchColors.accent,
          ),
        ),
      ],
    ),
  );
}
