import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_reveal_reader.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Bottom result sheet of `GridResult.dc.html`.
class GridResultSheet extends StatelessWidget {
  const GridResultSheet({
    required this.revealed,
    required this.rows,
    required this.cols,
    required this.cellOwners,
    required this.claimedNames,
    required this.youId,
    required this.rivalName,
    this.hasReportedQuestion = false,
    this.onReportQuestion,
    super.key,
  });

  final GridRevealedRound revealed;
  final List<GridCriterion> rows;
  final List<GridCriterion> cols;
  final Map<GridCell, String> cellOwners;
  final Map<GridCell, String> claimedNames;
  final String youId;
  final String rivalName;
  final bool hasReportedQuestion;
  final VoidCallback? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (headline, accent) = revealed.didIWin
        ? (l10n.gridResultWonHeadline, NightMatchColors.accent)
        : revealed.didRivalWin
        ? (l10n.gridResultRivalWonHeadline(rivalName), NightMatchColors.rival)
        : (l10n.gridResultDrawHeadline, NightMatchColors.ink);
    final summary = _describeSummary(l10n);

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.screenGutter,
        20,
        MatchSpacing.screenGutter,
        MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: NightMatchColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  headline,
                  style: context.matchText.headline.copyWith(
                    fontSize: 36,
                    height: 1.2,
                    color: accent,
                  ),
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  l10n.gridPointsAdded(revealed.myPoints),
                  style: context.matchText.digits.copyWith(
                    fontSize: 24,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            summary,
            style: context.matchText.body.copyWith(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.gridResultBreakdown,
            style: context.matchText.caption.copyWith(
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: MatchSpacing.medium),
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: NightMatchColors.accent,
              borderRadius: BorderRadius.circular(MatchRadius.medium),
            ),
            alignment: Alignment.center,
            child: Text(
              l10n.gridContinueButton,
              style: context.matchText.button.copyWith(
                color: NightMatchColors.onAccent,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              key: const Key('grid-report-question'),
              onPressed: hasReportedQuestion ? null : onReportQuestion,
              style: TextButton.styleFrom(
                foregroundColor: NightMatchColors.muted,
                minimumSize: const Size(0, 36),
              ),
              child: Text(
                hasReportedQuestion
                    ? l10n.gridReportedConfirmation
                    : l10n.gridReportLink,
                style: context.matchText.caption.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _describeSummary(AppLocalizations l10n) {
    final line = revealed.winningLine;
    if (line.length == 3) {
      final names = line
          .map((cell) => claimedNames[cell])
          .whereType<String>()
          .toList();
      final playersText = names.isNotEmpty ? names.join(' · ') : '3 / 3';
      final sameRow = line.every((c) => c.row == line.first.row);
      final sameCol = line.every((c) => c.col == line.first.col);
      if (sameRow && line.first.row < rows.length) {
        return l10n.gridResultLineSummary(
          rows[line.first.row].entity.name,
          playersText,
        );
      }
      if (sameCol && line.first.col < cols.length) {
        return l10n.gridResultLineSummary(
          cols[line.first.col].entity.name,
          playersText,
        );
      }
      return l10n.gridResultLinePlayers(playersText);
    }
    final myCount = cellOwners.values.where((id) => id == youId).length;
    final rivalCount = cellOwners.values.where((id) => id != youId).length;
    return l10n.gridResultMostCellsSummary(myCount, rivalCount);
  }
}
