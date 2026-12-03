import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The tabs at the top of `OneTwoResult`, one per finished rally; the shown one is accent.
class OneTwoResultTabs extends StatelessWidget {
  const OneTwoResultTabs({
    required this.roundNumbers,
    required this.shown,
    required this.onPick,
    super.key,
  });

  final List<int> roundNumbers;
  final int shown;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (final (index, roundNo) in roundNumbers.indexed) ...[
          if (index > 0) const SizedBox(width: 6),
          Expanded(
            child: Material(
              color: index == shown
                  ? NightMatchColors.accent
                  : NightMatchColors.raised,
              shape: const StadiumBorder(
                side: BorderSide(color: NightMatchColors.line),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => onPick(index),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: MatchSizes.touchTarget,
                  ),
                  child: Center(
                    child: Text(
                      l10n.oneTwoTabTitle(roundNo),
                      maxLines: 1,
                      style: context.matchText.label.copyWith(
                        fontSize: 12,
                        color: index == shown
                            ? NightMatchColors.onAccent
                            : NightMatchColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
