import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The goals as a timeline, one row each: the home team's goals sit at the start edge under its
/// name in the header, the away team's at the end edge. Minute (locked), scorer and assister
/// are names you can tap.
class ForgedGoalsSection extends StatelessWidget {
  const ForgedGoalsSection({
    required this.card,
    required this.marks,
    required this.describe,
    super.key,
  });

  final ForgedCard card;
  final ForgedCardMarks marks;
  final String Function(ForgedSlotKind kind, String name) describe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caption = context.matchText.caption.copyWith(fontSize: 11);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final goal in card.goals)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 3),
            child: Align(
              alignment: goal.team == ForgedTeam.home
                  ? AlignmentDirectional.centerStart
                  : AlignmentDirectional.centerEnd,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "${goal.minute}'",
                      style: context.matchText.digits.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: caption.color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ?marks.chipOf(
                      card,
                      goal.scorerSlotId,
                      describe: describe,
                      isCompact: true,
                    ),
                    if (goal.isPenalty) ...[
                      const SizedBox(width: 4),
                      Text(l10n.forgedPenalty, style: caption),
                    ],
                    if (goal.isOwnGoal) ...[
                      const SizedBox(width: 4),
                      Text(l10n.forgedOwnGoal, style: caption),
                    ],
                    if (goal.assist != null) ...[
                      const SizedBox(width: 6),
                      Text(l10n.forgedAssist, style: caption),
                      const SizedBox(width: 4),
                      ?marks.chipOf(
                        card,
                        goal.assistSlotId,
                        describe: describe,
                        fontSize: 12,
                        isCompact: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
