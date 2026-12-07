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
    final caption = context.matchText.caption.copyWith(fontSize: 14);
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
    final items = <Widget>[
      Text(
        "${goal.minute}'",
        style: context.matchText.digits.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      const AppIcon(AppIcons.ball, size: 22, color: NightMatchColors.ink),
      ?marks.chipOf(
        card,
        goal.scorerSlotId,
        describe: describe,
        fontSize: 17,
        isCompact: true,
      ),
      if (goal.isPenalty) Text(l10n.forgedPenalty, style: caption),
      if (goal.isOwnGoal) Text(l10n.forgedOwnGoal, style: caption),
      if (goal.assist != null) ...[
        const ForgedBootIcon(color: NightMatchColors.muted, size: 18),
        ?marks.chipOf(
          card,
          goal.assistSlotId,
          describe: describe,
          fontSize: 15,
          isCompact: true,
          isPlain: true,
          plainColor: NightMatchColors.muted,
        ),
      ],
    ];
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      textDirection: isHome ? null : _flip(context),
      children: items,
    );
  }

  TextDirection _flip(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl
      ? TextDirection.ltr
      : TextDirection.rtl;
}
