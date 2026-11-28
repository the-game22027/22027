import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_match_header.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_reveal_reader.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_round_lineup_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Full segment result view (`LineupResult.dc.html`): round tabs, 11-starter list, fake and report.
class LineupSegmentResultView extends StatefulWidget {
  const LineupSegmentResultView({
    required this.rounds,
    required this.youId,
    required this.rivalName,
    required this.accuseRightPoints,
    this.onReportQuestion,
    super.key,
  });

  final List<LineupRevealedRound> rounds;
  final String youId;
  final String rivalName;
  final int accuseRightPoints;
  final ValueChanged<String>? onReportQuestion;

  @override
  State<LineupSegmentResultView> createState() =>
      _LineupSegmentResultViewState();
}

class _LineupSegmentResultViewState extends State<LineupSegmentResultView> {
  int _selectedIndex = 0;
  final Set<String> _reportedQuestions = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final safeIndex = _selectedIndex.clamp(0, widget.rounds.length - 1);
    final current = widget.rounds[safeIndex];
    final totalMe = widget.rounds.fold(0, (sum, r) => sum + r.mePoints);
    final totalRival = widget.rounds.fold(0, (sum, r) => sum + r.rivalPoints);
    final unmaskedMine = widget.rounds
        .where((r) => r.fakeUnmaskedBy == widget.youId)
        .length;
    final (headline, headlineColor) = totalMe > totalRival
        ? (l10n.lineupSegmentWon, NightMatchColors.right)
        : totalMe < totalRival
        ? (l10n.lineupSegmentLost, NightMatchColors.wrong)
        : (l10n.lineupSegmentDraw, NightMatchColors.ink);
    final isReported = _reportedQuestions.contains(current.questionId);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.screenGutter,
        MatchSpacing.small,
        MatchSpacing.screenGutter,
        MatchSpacing.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            headline,
            textAlign: TextAlign.center,
            style: context.matchText.headline.copyWith(
              fontSize: 34,
              height: 1.1,
              color: headlineColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.lineupSegmentSummary(
              totalMe,
              widget.rivalName,
              totalRival,
              unmaskedMine,
              widget.rounds.length,
            ),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 12.5),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < widget.rounds.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _RoundTabButton(
                    key: Key('lineup-round-tab-$i'),
                    round: widget.rounds[i],
                    isSelected: i == safeIndex,
                    onTap: () => setState(() => _selectedIndex = i),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: LineupRoundLineupCard(
              round: current,
              youId: widget.youId,
              rivalName: widget.rivalName,
              accuseRightPoints: widget.accuseRightPoints,
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            key: const Key('lineup-report-question'),
            onPressed: isReported
                ? null
                : () {
                    setState(() => _reportedQuestions.add(current.questionId));
                    widget.onReportQuestion?.call(current.questionId);
                  },
            child: Text(
              isReported ? l10n.lineupReportSent : l10n.lineupReportButton,
              style: context.matchText.caption.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundTabButton extends StatelessWidget {
  const _RoundTabButton({
    required this.round,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final LineupRevealedRound round;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabTitle = round.title.isEmpty
        ? l10n.battleRoundNumber(round.roundNo)
        : splitLineupTitle(round.title, l10n).heading;
    final fg = isSelected ? NightMatchColors.onAmber : NightMatchColors.ink;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: MatchSizes.touchTarget),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 6,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: isSelected ? NightMatchColors.amber : NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.pill),
          border: Border.all(color: NightMatchColors.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              tabTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${round.mePoints} – ${round.rivalPoints}',
              style: context.matchText.digits.copyWith(fontSize: 11, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
