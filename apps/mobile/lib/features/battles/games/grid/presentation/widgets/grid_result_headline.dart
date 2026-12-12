import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/route_memory.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_reveal_reader.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The round's end over the board, instead of a result sheet (games UX pass §11.1): «كسبت
/// الجولة!», «{rival} كسب الجولة» or «تعادل» pops in like a stamp, how it was won under it, and
/// a flag to report a cell. The `yes` or `no` haptic plays once per result, even if the screen
/// is rebuilt. The points fly to the score on their own (§10.1).
class GridResultHeadline extends StatefulWidget {
  const GridResultHeadline({
    required this.momentKey,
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

  /// One key per round's result, so its moment plays once.
  final String momentKey;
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
  State<GridResultHeadline> createState() => _GridResultHeadlineState();
}

class _GridResultHeadlineState extends State<GridResultHeadline> {
  bool _isFirstShow = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!claimFirstShowOfMoment(context, widget.momentKey)) return;
    _isFirstShow = true;
    if (widget.revealed.didIWin) playYesHaptic();
    if (widget.revealed.didRivalWin) playNoHaptic();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final revealed = widget.revealed;
    final (headline, color) = revealed.didIWin
        ? (l10n.gridResultWonHeadline, NightMatchColors.accent)
        : revealed.didRivalWin
        ? (
            l10n.gridResultRivalWonHeadline(widget.rivalName),
            NightMatchColors.rival,
          )
        : (l10n.gridResultDrawHeadline, NightMatchColors.ink);
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PopIn(
                  isAnimated: _isFirstShow,
                  fromScale: 0.5,
                  overshootScale: 1.12,
                  duration: const Duration(milliseconds: 420),
                  child: Text(
                    headline,
                    style: context.matchText.headline.copyWith(
                      fontSize: 34,
                      height: 1.15,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: MatchSpacing.tiny),
                Text(
                  _describeHowItEnded(l10n),
                  style: context.matchText.caption.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            key: const Key('grid-report-question'),
            tooltip: widget.hasReportedQuestion
                ? l10n.gridReportedConfirmation
                : l10n.gridReportLink,
            onPressed: widget.hasReportedQuestion
                ? null
                : widget.onReportQuestion,
            icon: AppIcon(
              widget.hasReportedQuestion ? AppIcons.check : AppIcons.flag,
              size: 20,
              color: NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  String _describeHowItEnded(AppLocalizations l10n) {
    final line = widget.revealed.winningLine;
    if (line.length == 3) {
      final names = [for (final cell in line) ?widget.claimedNames[cell]];
      final players = names.isNotEmpty ? names.join(' · ') : '3 / 3';
      final isRow = line.every((cell) => cell.row == line.first.row);
      final isCol = line.every((cell) => cell.col == line.first.col);
      if (isRow && line.first.row < widget.rows.length) {
        return l10n.gridResultLineSummary(
          widget.rows[line.first.row].entity.name,
          players,
        );
      }
      if (isCol && line.first.col < widget.cols.length) {
        return l10n.gridResultLineSummary(
          widget.cols[line.first.col].entity.name,
          players,
        );
      }
      return l10n.gridResultLinePlayers(players);
    }
    final owners = widget.cellOwners.values;
    return l10n.gridResultMostCellsSummary(
      owners.where((id) => id == widget.youId).length,
      owners.where((id) => id != widget.youId).length,
    );
  }
}
