import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_reveal_reader.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_starter_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Card showing the selected round's fake and all 11 starters (`LineupResult.dc.html`).
class LineupRoundLineupCard extends StatelessWidget {
  const LineupRoundLineupCard({
    required this.round,
    required this.youId,
    required this.rivalName,
    super.key,
  });

  final LineupRevealedRound round;
  final String youId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (unmaskText, unmaskColor) = switch (round.fakeUnmaskedBy) {
      final id? when id == youId => (
        l10n.lineupUnmaskedByMe(round.pointValues.accuseRight),
        NightMatchColors.accent,
      ),
      final _? => (
        l10n.lineupUnmaskedByRival(rivalName, round.pointValues.accuseRight),
        NightMatchColors.rival,
      ),
      null => (l10n.lineupUnmaskedByNobody, NightMatchColors.muted),
    };
    return Container(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  round.title.isEmpty
                      ? l10n.battleRoundNumber(round.roundNo)
                      : round.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.matchText.label.copyWith(fontSize: 13),
                ),
              ),
              const SizedBox(width: MatchSpacing.small),
              Text(
                round.isComplete
                    ? l10n.lineupCompleteReason
                    : l10n.lineupTimeUpReason,
                style: context.matchText.caption.copyWith(fontSize: 11.5),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
              vertical: MatchSpacing.small,
            ),
            decoration: BoxDecoration(
              color: NightMatchColors.raised,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              border: Border.all(
                color: NightMatchColors.wrong.withValues(alpha: 0.40),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.lineupFakeHeading(round.fakeName),
                        style: context.matchText.label.copyWith(fontSize: 13),
                      ),
                      Text(
                        l10n.lineupBenchReason,
                        style: context.matchText.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Text(
                  unmaskText,
                  style: context.matchText.caption.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: unmaskColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          for (final slot in round.slots) ...[
            LineupStarterRow(slot: slot, rivalName: rivalName),
            const SizedBox(height: 3),
          ],
          if (round.wrongEntries.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              l10n.lineupWrongTriesLine(
                round.wrongEntries
                    .map(
                      (entry) => l10n.lineupWrongEntry(
                        entry.playerName,
                        entry.isMine ? l10n.battleYou : rivalName,
                      ),
                    )
                    .join(l10n.lineupListSeparator),
              ),
              style: context.matchText.caption.copyWith(fontSize: 11.5),
            ),
          ],
        ],
      ),
    );
  }
}
