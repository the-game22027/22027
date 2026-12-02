import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_reveal.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_category_format.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_result_reveal.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_samples_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Round-end reveal for `MINES` (`MinesResult.dc.html`): outcome, revealed mines
/// for both players, and sample unsaid safe answers from `RoundEnded.reveal`.
class MinesResultView extends StatelessWidget {
  const MinesResultView({
    required this.battle,
    required this.result,
    required this.criteria,
    required this.isAnotherRoundComing,
    super.key,
  });

  final BattleState battle;
  final RoundEnded result;
  final List<MinesCriterion> criteria;

  /// Whether the segment has rounds left; after the last one its end screen follows.
  final bool isAnotherRoundComing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rival = findRivalPlayer(battle);
    final rivalName = rival?.displayName ?? '';
    final winnerId = result.winnerParticipantIds.firstOrNull;
    final iWon = winnerId == battle.youParticipantId;
    final isDraw = winnerId == null;

    final headline = iWon
        ? l10n.minesResultWinHeadline
        : isDraw
        ? l10n.minesResultDrawHeadline
        : l10n.minesResultLossHeadline(rivalName);
    final headlineColor = iWon
        ? NightMatchColors.right
        : isDraw
        ? NightMatchColors.accent
        : NightMatchColors.rival;
    final reveal = readMinesReveal(result.reveal);
    final reason = switch (reveal.reason) {
      MinesRoundEndReason.lastHeart =>
        iWon
            ? l10n.minesResultReasonLastHeartWin(rivalName)
            : l10n.minesResultReasonLastHeartLoss,
      MinesRoundEndReason.noSafeAnswers => l10n.minesResultReasonNoSafe,
      MinesRoundEndReason.maxTurns => l10n.minesResultReasonMaxTurns,
      MinesRoundEndReason.forfeit => l10n.minesResultReasonForfeit,
      MinesRoundEndReason.unknown => null,
    };

    final yourPoints = result.pointsByParticipant[battle.youParticipantId] ?? 0;
    final myMines =
        reveal.minesByParticipant[battle.youParticipantId] ?? const [];
    final rivalMines = rival == null
        ? const <MineRef>[]
        : reveal.minesByParticipant[rival.participantId] ?? const [];
    final samples = [for (final answer in reveal.unsaidAnswers) answer.name];
    final category = formatMinesCategory(criteria, l10n);

    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.extraLarge,
        MatchSpacing.large,
        MatchSpacing.extraLarge,
        MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Text(
                headline,
                textAlign: TextAlign.center,
                style: context.matchText.headlineLarge.copyWith(
                  fontSize: 40,
                  height: 1.1,
                  color: headlineColor,
                ),
              ),
              if (reason != null) ...[
                const SizedBox(height: 4),
                Text(
                  reason,
                  textAlign: TextAlign.center,
                  style: context.matchText.caption,
                ),
              ],
              const SizedBox(height: 4),
              Text(
                l10n.minesResultPoints(yourPoints),
                style: context.matchText.digits.copyWith(
                  fontSize: 22,
                  fontFamilyFallback: [?context.matchText.label.fontFamily],
                  color: NightMatchColors.accent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.large),
        Container(
          padding: const EdgeInsetsDirectional.all(14),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.large),
            border: Border.all(
              color: NightMatchColors.chalk.withValues(alpha: 0.14),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      category.isEmpty
                          ? l10n.minesResultRevealTag
                          : l10n.minesResultRevealHeader(category),
                      style: context.matchText.label.copyWith(fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  Text(
                    l10n.minesResultRevealTag,
                    style: context.matchText.caption.copyWith(fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: MatchSpacing.medium),
              MinesRevealGroup(
                title: l10n.minesResultYourMines,
                titleColor: NightMatchColors.accent,
                mines: myMines,
                accent: NightMatchColors.accent,
              ),
              if (rival != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: NightMatchColors.chalk.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  child: MinesRevealGroup(
                    title: l10n.minesResultRivalMines(rivalName),
                    titleColor: NightMatchColors.rival,
                    mines: rivalMines,
                    accent: NightMatchColors.rival,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (samples.isNotEmpty) ...[
          const SizedBox(height: MatchSpacing.medium),
          MinesSamplesCard(samples: samples),
        ],
        if (isAnotherRoundComing) ...[
          const SizedBox(height: MatchSpacing.large),
          Container(
            padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
            decoration: BoxDecoration(
              color: NightMatchColors.card,
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              border: Border.all(color: NightMatchColors.line),
            ),
            child: Text(
              l10n.minesResultWaiting,
              textAlign: TextAlign.center,
              style: context.matchText.caption,
            ),
          ),
        ],
      ],
    );
  }
}
