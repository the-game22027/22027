import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pulse_ring.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/verdict_badge.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/buzzer_reveal.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_answer_crest.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The question in full and its answer, from the server's `round:result` (artboards
/// `BuzzerResult`, `BuzzerRoundLost`), with the server's «ليه؟» when it sent one. When I won,
/// a green ✓ pops on the answer and one ring of light leaves the card (`games-ux-pass.md` §2.4).
class BuzzerAnswerCard extends StatelessWidget {
  const BuzzerAnswerCard({
    required this.reveal,
    this.answerKind,
    this.isMyWin = false,
    this.isAnimated = true,
    super.key,
  });

  final BuzzerReveal reveal;
  final RoundAnswerKind? answerKind;
  final bool isMyWin;

  /// False when this result was already shown once: no pop and no ring again.
  final bool isAnimated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final explanation = reveal.explanation;
    final card = SolidCard(
      padding: const EdgeInsetsDirectional.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            reveal.question,
            style: context.matchText.body.copyWith(fontSize: 17),
          ),
          const Divider(height: 24, color: NightMatchColors.faintLine),
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  BuzzerAnswerCrest(
                    answer: reveal.answer,
                    answerKind: answerKind,
                  ),
                  if (isMyWin)
                    PositionedDirectional(
                      end: -4,
                      bottom: -4,
                      child: VerdictBadge(
                        isRight: true,
                        isAnimated: isAnimated,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: MatchSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.battleBuzzerAnswerLabel,
                      style: context.matchText.caption.copyWith(
                        color: NightMatchColors.muted,
                      ),
                    ),
                    Text(
                      reveal.answer?.label ?? '',
                      style: context.matchText.title.copyWith(fontSize: 22),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (explanation != null) ...[
            const SizedBox(height: MatchSpacing.large),
            Text(
              l10n.battleBuzzerWhyLabel,
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.muted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              explanation,
              style: context.matchText.body.copyWith(fontSize: 15, height: 1.6),
            ),
          ],
        ],
      ),
    );
    return PulseRing(
      color: NightMatchColors.right,
      playsOnFirstShow: isMyWin && isAnimated,
      cornerRadius: MatchRadius.card,
      spread: 28,
      duration: const Duration(milliseconds: 700),
      child: card,
    );
  }
}
