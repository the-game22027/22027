import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// «الأهداف»: each goal's minute (locked), its scorer and its assister as names you can tap, and
/// the team.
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
    final heading = caption.copyWith(fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.forgedGoals, style: heading),
            Text(l10n.forgedMinutesLocked, style: heading),
          ],
        ),
        for (final goal in card.goals)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 2,
              children: [
                SizedBox(
                  width: 38,
                  child: Text(
                    "${goal.minute}'",
                    style: context.matchText.digits.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: caption.color,
                    ),
                  ),
                ),
                ?marks.chipOf(
                  card,
                  goal.scorerSlotId,
                  describe: describe,
                  fontSize: 14,
                ),
                if (goal.isPenalty) Text(l10n.forgedPenalty, style: caption),
                if (goal.isOwnGoal) Text(l10n.forgedOwnGoal, style: caption),
                if (goal.assist != null) ...[
                  Text(l10n.forgedAssist, style: caption),
                  ?marks.chipOf(card, goal.assistSlotId, describe: describe),
                ],
                Text(
                  goal.team == ForgedTeam.home
                      ? card.home.name
                      : card.away.name,
                  style: caption,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
