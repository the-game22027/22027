import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_boot_icon.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The goals as a timeline, one row each: the home team's goals run from the start edge, the away
/// team's run from the end edge, mirrored (the row is laid out the other way round). A row reads minute, ball, the scorer in a glass pill, then a
/// boot and the assister in plain muted text, so the balls line up down each side.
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
            padding: const EdgeInsetsDirectional.only(bottom: 6),
            child: _row(context, goal, l10n, caption),
          ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    ForgedGoal goal,
    AppLocalizations l10n,
    TextStyle caption,
  ) {
    final isHome = goal.team == ForgedTeam.home;
    final scorer = marks.nameOn(card, goal.scorerSlotId)?.name ?? '';
    final assist = goal.assist == null
        ? null
        : marks.nameOn(card, goal.assistSlotId)?.name;
    // The scorer and the assister share the room left on the line by the length of their names,
    // so a short name never leaves a gap and a long one is cut with an ellipsis, on one line.
    return Row(
      textDirection: isHome ? null : _flip(context),
      children: [
        SizedBox(
          width: 40,
          child: Text(
            "${goal.minute}'",
            style: context.matchText.digits.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const AppIcon(AppIcons.ball, size: 20, color: NightMatchColors.ink),
        const SizedBox(width: 6),
        Flexible(
          flex: scorer.length + 1,
          child:
              marks.chipOf(
                card,
                goal.scorerSlotId,
                describe: describe,
                fontSize: 14,
                isCompact: true,
                isOneLine: true,
              ) ??
              const SizedBox.shrink(),
        ),
        if (goal.isPenalty) ...[
          const SizedBox(width: 6),
          Text(l10n.forgedPenalty, style: caption),
        ],
        if (goal.isOwnGoal) ...[
          const SizedBox(width: 6),
          Text(l10n.forgedOwnGoal, style: caption),
        ],
        if (assist != null) ...[
          const SizedBox(width: 8),
          const ForgedBootIcon(color: NightMatchColors.muted, size: 15),
          const SizedBox(width: 2),
          Flexible(
            flex: assist.length + 1,
            child:
                marks.chipOf(
                  card,
                  goal.assistSlotId,
                  describe: describe,
                  fontSize: 12,
                  isCompact: true,
                  isOneLine: true,
                  isPlain: true,
                  plainColor: NightMatchColors.muted,
                ) ??
                const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }

  TextDirection _flip(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl
      ? TextDirection.ltr
      : TextDirection.rtl;
}
