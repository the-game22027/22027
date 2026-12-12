import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';

/// Numbered list of vault questions (`VaultPlay.dc.html`), highlighting the active slot
/// and showing `= <answer>` pills on leaked slots.
class VaultQuestionsList extends StatelessWidget {
  const VaultQuestionsList({
    required this.questions,
    required this.leakedByPosition,
    required this.activeSlot,
    required this.isLocked,
    required this.onSelectSlot,
    super.key,
  });

  final List<String> questions;
  final Map<int, int> leakedByPosition;
  final int activeSlot;
  final bool isLocked;
  final ValueChanged<int> onSelectSlot;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < questions.length; i++) ...[
        if (i > 0) const SizedBox(height: 6),
        _VaultQuestionItem(
          index: i,
          text: questions[i],
          leakedAnswer: leakedByPosition[i],
          isActive: !isLocked && i == activeSlot,
          onTap: leakedByPosition.containsKey(i) || isLocked
              ? null
              : () => onSelectSlot(i),
        ),
      ],
    ],
  );
}

class _VaultQuestionItem extends StatelessWidget {
  const _VaultQuestionItem({
    required this.index,
    required this.text,
    required this.leakedAnswer,
    required this.isActive,
    required this.onTap,
  });

  final int index;
  final String text;
  final int? leakedAnswer;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: NightMatchColors.card.withValues(alpha: 0.92),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.small + 2),
      side: BorderSide(
        color: isActive
            ? NightMatchColors.accent.withValues(alpha: 0.7)
            : NightMatchColors.faintLine,
      ),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MatchRadius.small + 2),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 8,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: NightMatchColors.raisedHigh,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${index + 1}',
                style: context.matchText.digits.copyWith(
                  fontSize: 13,
                  color: isActive
                      ? NightMatchColors.accent
                      : NightMatchColors.muted,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: context.matchText.body.copyWith(
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ),
            if (leakedAnswer case final answer?) ...[
              const SizedBox(width: MatchSpacing.small),
              // Pops in when the server leaks it (games UX pass §12.1).
              PopIn(
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.small,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: NightMatchColors.yellowCard,
                    borderRadius: BorderRadius.circular(MatchRadius.pill),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '= $answer',
                      style: context.matchText.digits.copyWith(
                        fontSize: 13,
                        color: NightMatchColors.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
