import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The score in the middle of the hero; after the final whistle the losing side is dimmed.
class MatchHeroScore extends StatelessWidget {
  const MatchHeroScore({
    required this.home,
    required this.away,
    required this.isFinished,
    super.key,
  });

  final int home;
  final int away;
  final bool isFinished;

  @override
  Widget build(BuildContext context) {
    final style = context.matchText.digits.copyWith(fontSize: 48, height: 1);
    final loser = style.copyWith(color: NightMatchColors.muted);
    // Follows the reading direction, like the team columns: the home team's goals sit on the
    // home team's side in Arabic and in English.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$home', style: isFinished && home < away ? loser : style),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MatchSpacing.small + 2,
          ),
          child: Text(
            '-',
            style: style.copyWith(
              fontSize: 28,
              color: NightMatchColors.disabled,
            ),
          ),
        ),
        Text('$away', style: isFinished && away < home ? loser : style),
      ],
    );
  }
}

/// Kickoff time (in the user's local timezone, with period attached) and clean date underneath.
class MatchHeroKickoff extends StatelessWidget {
  const MatchHeroKickoff({required this.match, super.key});

  final HubMatch match;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localKickoff = match.kickoffAt.toLocal();
    final (clock, period) = switch (formatMatchKickoffTime(
      localKickoff,
      l10n,
    ).split(' ')) {
      [final time, final suffix] => (time, suffix),
      final parts => (parts.join(' '), ''),
    };
    final dateText =
        '${formatMatchStripWeekday(localKickoff, l10n)} · \u2066${localKickoff.day}/${localKickoff.month}\u2069';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              clock,
              textDirection: TextDirection.ltr,
              style: context.matchText.digits.copyWith(fontSize: 34, height: 1),
            ),
            if (period.isNotEmpty) ...[
              const SizedBox(width: MatchSpacing.tiny + 2),
              Text(
                period,
                style: context.matchText.label.copyWith(
                  fontSize: 15,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: NightMatchColors.muted,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(
          dateText,
          textAlign: TextAlign.center,
          style: context.matchText.caption.copyWith(
            fontSize: 12.5,
            color: NightMatchColors.muted,
          ),
        ),
      ],
    );
  }
}
