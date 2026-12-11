import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/verdict_badge.dart';

/// A short notice under the question: a wrong answer (artboards `BuzzerRivalWrong`,
/// `BuzzerLockedOut`) or the rival typing (orange, `BuzzerRivalAnswering`).
class BuzzerNoticeCard extends StatelessWidget {
  const BuzzerNoticeCard({
    required this.title,
    required this.body,
    required this.leading,
    required this.edge,
    this.trailing,
    super.key,
  });

  /// The rival's wrong answer: a red card, so it reads before the text.
  factory BuzzerNoticeCard.wrong({
    required String title,
    required String body,
    Key? key,
  }) => BuzzerNoticeCard(
    key: key,
    title: title,
    body: body,
    edge: NightMatchColors.wrong,
    leading: Transform.rotate(
      angle: -0.17,
      child: Container(
        width: 16,
        height: 22,
        decoration: BoxDecoration(
          color: NightMatchColors.wrong,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    ),
  );

  /// My wrong answer (`BuzzerLockedOut`): the card pops in with a red ✕ that turns into place
  /// (`games-ux-pass.md` §2.3).
  factory BuzzerNoticeCard.myWrong({
    required String title,
    required String body,
    Key? key,
  }) => BuzzerNoticeCard(
    key: key,
    title: title,
    body: body,
    edge: NightMatchColors.wrong,
    leading: const VerdictBadge(isRight: false, size: 28),
  );

  final String title;
  final String body;
  final Widget leading;
  final Color edge;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(color: edge),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.matchText.label.copyWith(fontSize: 16),
                ),
                const SizedBox(height: MatchSpacing.tiny),
                Text(
                  body,
                  style: context.matchText.body.copyWith(
                    fontSize: 14,
                    color: NightMatchColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: MatchSpacing.medium),
            trailing!,
          ],
        ],
      ),
    ),
  );
}
