import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_row.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_captain_badge.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_lineup_row.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_swap_target.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_team_switch.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

const _linesFromAttack = ['FWD', 'MID', 'DEF', 'GK'];

/// The line-ups: a pill switch between the teams, a hint that a card shows one starter per line,
/// then the shown team's starters, one row per line: the line, the shirt number, the name, and
/// the gold armband on the captain's row.
class ForgedLineupSection extends StatelessWidget {
  const ForgedLineupSection({
    required this.card,
    required this.marks,
    required this.describe,
    required this.shownTeam,
    required this.onShowTeam,
    super.key,
  });

  final ForgedCard card;
  final ForgedCardMarks marks;
  final String Function(ForgedSlotKind kind, String name) describe;
  final ForgedTeam shownTeam;
  final ValueChanged<ForgedTeam> onShowTeam;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = {
      'GK': l10n.forgedLineGk,
      'DEF': l10n.forgedLineDef,
      'MID': l10n.forgedLineMid,
      'FWD': l10n.forgedLineFwd,
    };
    final starters = card.lineupOf(shownTeam).starters;
    final captainSlotId = ForgedCard.captainSlotIdOf(shownTeam);
    final captainName = marks.nameOn(card, captainSlotId)?.name;
    final rows = [
      for (final line in _linesFromAttack)
        for (final starter in starters.where((s) => s.line == line))
          (line, starter),
    ];
    // The armband sits on the row showing the captain's name; when none does (a forged
    // captain who is not among the shown starters) it gets a row of its own.
    final hasCaptainRow = rows.any(
      (row) => marks.nameOn(card, row.$2.slotId)?.name == captainName,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ForgedTeamSwitch(
          card: card,
          shownTeam: shownTeam,
          onShowTeam: onShowTeam,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const AppIcon(
              AppIcons.infoCircle,
              size: 15,
              color: NightMatchColors.muted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.forgedLineupHint,
                style: context.matchText.caption.copyWith(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (final (line, starter) in rows)
          ForgedSwapTarget(
            starter: starter,
            swap: marks.benchSwap,
            canSwap: !starter.isCaptain,
            child: ForgedLineupRow(
              lineLabel: labels[line]!,
              number: starter.shirtNumber,
              name:
                  marks.chipOf(
                    card,
                    starter.slotId,
                    describe: describe,
                    fontSize: 15,
                    isPlain: true,
                  ) ??
                  const SizedBox.shrink(),
              badge: marks.nameOn(card, starter.slotId)?.name == captainName
                  ? ForgedCaptainBadge(
                      marks: marks,
                      slotId: captainSlotId,
                      semanticLabel: describe(
                        ForgedSlotKind.captain,
                        captainName ?? '',
                      ),
                    )
                  : null,
            ),
          ),
        if (!hasCaptainRow && captainName != null)
          ForgedLineupRow(
            lineLabel: l10n.forgedCaptain,
            number: null,
            name: Text(
              captainName,
              style: context.matchText.label.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            badge: ForgedCaptainBadge(
              marks: marks,
              slotId: captainSlotId,
              semanticLabel: describe(ForgedSlotKind.captain, captainName),
            ),
          ),
        ForgedBenchRow(lineup: card.lineupOf(shownTeam), swap: marks.benchSwap),
      ],
    );
  }
}
