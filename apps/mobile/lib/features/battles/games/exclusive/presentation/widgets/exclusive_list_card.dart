import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One list the captain may pick (artboard `ExclusivePick`): its title and how many answers it
/// has, which the server sends (`showAnswerCount`, DEC-94 c). A short list means more clashes.
class ExclusiveListCard extends StatelessWidget {
  const ExclusiveListCard({
    required this.title,
    required this.isSelected,
    this.answerCount,
    this.onTap,
    super.key,
  });

  final String title;
  final int? answerCount;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: onTap != null,
      selected: isSelected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: MatchSpacing.medium,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? NightMatchColors.accent.withValues(alpha: 0.08)
                : NightMatchColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? NightMatchColors.accent
                  : NightMatchColors.faintLine,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.matchText.label.copyWith(
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ),
              if (answerCount != null) ...[
                const SizedBox(width: MatchSpacing.medium),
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
                      l10n.exclusiveAnswerCountLabel,
                      style: context.matchText.caption.copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
