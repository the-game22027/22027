import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Whether the reveal is running, stopped by a buzz, or going on after a wrong answer.
enum BuzzerRevealFlow { running, paused, goingOn }

/// The question as far as it is revealed, the rest as grey bars (artboards `BuzzerReveal`,
/// `BuzzerAnswering`, `BuzzerRivalWrong`). Accent edge while I hold the buzz.
class BuzzerQuestionCard extends StatelessWidget {
  const BuzzerQuestionCard({
    required this.round,
    this.flow = BuzzerRevealFlow.running,
    this.isHighlighted = false,
    super.key,
  });

  final RevealRound round;
  final BuzzerRevealFlow flow;
  final bool isHighlighted;

  /// Widths of the hidden steps, so the bar line looks like words of different lengths.
  static const _hiddenWidths = [96.0, 80.0, 64.0, 72.0, 88.0, 84.0];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shown = round.revealedClues.length;
    final counter = Text(
      l10n.battleBuzzerRevealed(shown, round.stepCount),
      style: context.matchText.caption.copyWith(color: NightMatchColors.muted),
    );
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 220),
        padding: const EdgeInsetsDirectional.all(20),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.card),
          border: Border.all(
            color: isHighlighted
                ? NightMatchColors.accent
                : NightMatchColors.line,
            width: isHighlighted ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: switch (flow) {
                BuzzerRevealFlow.running => [
                  counter,
                  _StepDots(shown, round.stepCount),
                ],
                BuzzerRevealFlow.paused => [
                  Pill(label: l10n.battleBuzzerPaused),
                  counter,
                ],
                BuzzerRevealFlow.goingOn => [
                  Pill(
                    label: l10n.battleBuzzerGoingOn,
                    color: NightMatchColors.right,
                    dotColor: NightMatchColors.right,
                  ),
                  counter,
                ],
              },
            ),
            const SizedBox(height: MatchSpacing.large),
            Wrap(
              spacing: 10,
              runSpacing: MatchSpacing.small,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final clue in round.revealedClues)
                  Text(
                    clue,
                    style: context.matchText.title.copyWith(fontSize: 24),
                  ),
                for (var step = shown; step < round.stepCount; step++)
                  Container(
                    width: _hiddenWidths[step % _hiddenWidths.length],
                    height: 22,
                    decoration: BoxDecoration(
                      color: NightMatchColors.raised,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots(this.shown, this.total);

  final int shown;
  final int total;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var step = 0; step < total; step++)
        Container(
          width: 14,
          height: 4,
          margin: const EdgeInsetsDirectional.only(start: MatchSpacing.tiny),
          decoration: BoxDecoration(
            color: step < shown
                ? NightMatchColors.accent
                : NightMatchColors.line,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
    ],
  );
}
