import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_cell_prompt.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Red-card alert box when the previous turn missed (`GridRivalMissed.dc.html`).
class GridMissedAlertCard extends StatelessWidget {
  const GridMissedAlertCard({
    required this.miss,
    required this.rows,
    required this.cols,
    required this.youId,
    required this.rivalName,
    super.key,
  });

  final GridTurnMissed miss;
  final List<GridCriterion> rows;
  final List<GridCriterion> cols;
  final String youId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMine = miss.participantId == youId;
    final answerName = miss.answer?.name;
    // My own miss is told in the second person («خلص وقتك»), never «… على انت».
    final headline = switch ((isMine, answerName)) {
      _ when miss.hasTimedOut && !miss.wasSkipped =>
        isMine
            ? l10n.gridMyTimeoutHeadline
            : l10n.gridMissTimeoutHeadline(rivalName),
      (true, final answer?) when !miss.wasSkipped => l10n.gridMyMissHeadline(
        answer,
      ),
      (false, final answer?) when !miss.wasSkipped => l10n.gridMissHeadline(
        rivalName,
        answer,
      ),
      (true, _) => l10n.gridMySkippedHeadline,
      (false, _) => l10n.gridMissSkippedHeadline(rivalName),
    };

    final cell = miss.cell;
    final hasCellNames =
        cell != null &&
        cell.row >= 0 &&
        cell.row < rows.length &&
        cell.col >= 0 &&
        cell.col < cols.length;
    final detail = answerName != null && hasCellNames
        ? l10n.gridMissNotThisCell(
            answerName,
            describeGridCellPrompt(l10n, rows[cell.row], cols[cell.col]),
          )
        : null;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(color: NightMatchColors.wrong),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 2),
            child: Transform.rotate(
              angle: -10 * math.pi / 180,
              child: Container(
                width: 16,
                height: 22,
                decoration: BoxDecoration(
                  color: NightMatchColors.wrong,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: context.matchText.label.copyWith(fontSize: 16),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: context.matchText.caption.copyWith(
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
