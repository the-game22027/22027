import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Tone of the live status strip (`LineupPlay.dc.html`).
enum LineupFeedTone { muted, me, rival, wrong, win, hint }

/// A single live status message on the lineup board.
class LineupFeedEntry {
  const LineupFeedEntry({required this.text, required this.tone});

  final String text;
  final LineupFeedTone tone;
}

/// Live status strip showing the latest move and current round points (`LineupPlay.dc.html`).
class LineupFeedBar extends StatelessWidget {
  const LineupFeedBar({
    required this.feed,
    required this.roundMePoints,
    required this.roundRivalPoints,
    super.key,
  });

  final LineupFeedEntry feed;
  final int roundMePoints;
  final int roundRivalPoints;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final feedColor = switch (feed.tone) {
      LineupFeedTone.me || LineupFeedTone.hint => NightMatchColors.accent,
      LineupFeedTone.rival => NightMatchColors.rival,
      LineupFeedTone.wrong => NightMatchColors.wrong,
      LineupFeedTone.win => NightMatchColors.right,
      LineupFeedTone.muted => NightMatchColors.muted,
    };
    return Container(
      height: 40,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: feed.tone == LineupFeedTone.muted
              ? NightMatchColors.line
              : feedColor.withValues(alpha: 0.40),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: feedColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: Text(
              feed.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.caption.copyWith(
                fontSize: 12.5,
                color: feedColor,
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Text(
            '${l10n.lineupRoundScoreLabel} ',
            style: context.matchText.caption.copyWith(fontSize: 11),
          ),
          Text(
            '$roundMePoints',
            style: context.matchText.digits.copyWith(
              fontSize: 13,
              color: NightMatchColors.accent,
            ),
          ),
          Text(' · ', style: context.matchText.caption.copyWith(fontSize: 11)),
          Text(
            '$roundRivalPoints',
            style: context.matchText.digits.copyWith(
              fontSize: 13,
              color: NightMatchColors.rival,
            ),
          ),
        ],
      ),
    );
  }
}
