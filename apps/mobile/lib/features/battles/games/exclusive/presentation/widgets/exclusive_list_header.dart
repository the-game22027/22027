import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The list of the round at the top of the write screen: who picked it, its title and how many
/// answers it has (artboard `ExclusiveWrite`).
class ExclusiveListHeader extends StatelessWidget {
  const ExclusiveListHeader({
    required this.pickedByLabel,
    required this.title,
    this.answerCount,
    super.key,
  });

  final String pickedByLabel;
  final String title;
  final int? answerCount;

  @override
  Widget build(BuildContext context) => SolidCard(
    radius: 16,
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: 14,
      vertical: MatchSpacing.medium,
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pickedByLabel,
                style: context.matchText.caption.copyWith(fontSize: 11),
              ),
              Text(
                title,
                style: context.matchText.headline.copyWith(
                  fontSize: 20,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        if (answerCount != null)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$answerCount',
                style: context.matchText.digits.copyWith(
                  fontSize: 28,
                  color: NightMatchColors.accent,
                ),
              ),
              Text(
                AppLocalizations.of(context).exclusiveAnswerCountLabel,
                style: context.matchText.caption.copyWith(fontSize: 10),
              ),
            ],
          ),
      ],
    ),
  );
}
