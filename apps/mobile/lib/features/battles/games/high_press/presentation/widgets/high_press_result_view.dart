import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_check_row.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_reveal_reader.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Post-round result screen (`PressResult.dc.html`): proof verdict, per-card evidence & examples.
class HighPressResultView extends StatelessWidget {
  const HighPressResultView({
    required this.round,
    required this.youId,
    required this.rivalName,
    super.key,
  });

  final HighPressRevealedRound round;
  final String youId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (headline, whyLine) = _describeVerdict(l10n);
    final headlineColor = round.didIWin
        ? NightMatchColors.right
        : NightMatchColors.wrong;
    final pointsLine = round.didIWin
        ? l10n.highPressPointsForMe(round.pot)
        : l10n.highPressPointsForRival(round.pot, rivalName);
    final pointsColor = round.didIWin
        ? NightMatchColors.accent
        : NightMatchColors.rival;
    final hasProof = round.outcome != 'TURN_TIMEOUT' && round.proverId != null;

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
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            whyLine,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 13),
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            pointsLine,
            textAlign: TextAlign.center,
            style: context.matchText.digits.copyWith(
              fontSize: 22,
              color: pointsColor,
            ),
          ),
          const SizedBox(height: MatchSpacing.medium),
          Expanded(
            child: Container(
              padding: const EdgeInsetsDirectional.all(14),
              decoration: BoxDecoration(
                color: NightMatchColors.card,
                borderRadius: BorderRadius.circular(MatchRadius.large),
                border: Border.all(color: NightMatchColors.line),
              ),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  if (hasProof) ...[
                    HighPressNamedPlayerBanner(
                      proverLabel: round.proverId == youId
                          ? l10n.highPressNamedByMe
                          : l10n.highPressNamedByRival(rivalName),
                      playerName:
                          round.namedPlayer?.name ?? l10n.highPressNamedNone,
                      borderColor: headlineColor.withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: MatchSpacing.small),
                  ],
                  for (final check in round.checks) ...[
                    HighPressCheckRow(
                      check: check,
                      youId: youId,
                      rivalName: rivalName,
                      hasNamedPlayer: round.namedPlayer != null,
                    ),
                    const SizedBox(height: MatchSpacing.tiny),
                  ],
                  const SizedBox(height: MatchSpacing.small),
                  HighPressExamplesCard(
                    title: l10n.highPressExamplesTitle,
                    names: round.examples.isEmpty
                        ? l10n.highPressExamplesEmpty
                        : round.examples.map((e) => e.name).join('، '),
                  ),
                  if (round.namedPlayer != null) ...[
                    const SizedBox(height: MatchSpacing.small),
                    Text(
                      l10n.highPressBurnedNotice(round.namedPlayer!.name),
                      style: context.matchText.caption.copyWith(fontSize: 11.5),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  (String, String) _describeVerdict(AppLocalizations l10n) {
    if (round.outcome == 'TURN_TIMEOUT') {
      return round.didIWin
          ? (
              l10n.highPressResultRivalTimeout(rivalName),
              l10n.highPressResultRivalTimeoutWhy,
            )
          : (l10n.highPressResultMyTimeout, l10n.highPressResultMyTimeoutWhy);
    }
    final isClaim = round.proofKind == PressProofKind.claim;
    final headline = round.outcome == 'PROVEN'
        ? (round.didIWin
              ? (isClaim
                    ? l10n.highPressResultClaimWon
                    : l10n.highPressResultProvenByMe)
              : (isClaim
                    ? l10n.highPressResultRivalClaimWon(rivalName)
                    : l10n.highPressResultProvenByRival(rivalName)))
        : (round.didIWin
              ? l10n.highPressResultRivalFailed(rivalName)
              : (isClaim
                    ? l10n.highPressResultClaimFailed
                    : l10n.highPressResultMyFailed));
    final why = switch (round.proofResult) {
      'BURNED' => l10n.highPressResultBurnedWhy,
      'TIME_UP' => l10n.highPressResultNoNameWhy,
      'RIGHT' => l10n.highPressResultFitsAllWhy,
      _ =>
        round.namedPlayer == null
            ? l10n.highPressNotInRecords
            : l10n.highPressResultMissedCardsWhy,
    };
    return (headline, why);
  }
}
