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
    final style = context.matchText.digits.copyWith(fontSize: 56, height: 1);
    final loser = style.copyWith(color: NightMatchColors.muted);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$home', style: isFinished && home < away ? loser : style),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MatchSpacing.medium,
            ),
            child: Text(
              '-',
              style: style.copyWith(
                fontSize: 32,
                color: NightMatchColors.disabled,
              ),
            ),
          ),
          Text('$away', style: isFinished && away < home ? loser : style),
        ],
      ),
    );
  }
}

/// Kickoff time and day in the middle of the hero before the match.
class MatchHeroKickoff extends StatelessWidget {
  const MatchHeroKickoff({required this.match, required this.l10n, super.key});

  final HubMatch match;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    // Same time as the match card in the list (formatMatchKickoffTime), so both screens agree.
    final kickoff = match.kickoffAt;
    // "10:00" big, "م" / "PM" small on the line under it, as the artboard sets them.
    final (clock, period) = switch (formatMatchKickoffTime(
      kickoff,
      l10n,
    ).split(' ')) {
      [final time, final suffix] => (time, suffix),
      final parts => (parts.join(' '), ''),
    };
    return Column(
      children: [
        Text(
          clock,
          textDirection: TextDirection.ltr,
          style: context.matchText.digits.copyWith(fontSize: 36, height: 1),
        ),
        const SizedBox(height: MatchSpacing.tiny),
        Text(
          '$period · ${formatMatchStripWeekday(kickoff, l10n)} ${kickoff.day}/${kickoff.month}',
          style: context.matchText.caption.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
