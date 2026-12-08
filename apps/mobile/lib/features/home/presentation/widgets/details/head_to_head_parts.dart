import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_preview_models.dart';

/// One past meeting: home name, home score, away score, away name, in the reading direction, so
/// each score sits beside its own team in Arabic and in English.
class LastMeetingRow extends StatelessWidget {
  const LastMeetingRow({required this.meeting, super.key});

  final HubMeeting meeting;

  @override
  Widget build(BuildContext context) {
    final scoreStyle = context.matchText.digits.copyWith(
      fontSize: 26,
      height: 1,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: MatchSpacing.medium,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(meeting.homeTeamName, style: context.matchText.label),
            ),
            const SizedBox(width: MatchSpacing.small),
            Text('${meeting.homeScore}', style: scoreStyle),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MatchSpacing.small,
              ),
              child: Text('-', style: scoreStyle),
            ),
            Text('${meeting.awayScore}', style: scoreStyle),
            const SizedBox(width: MatchSpacing.small),
            Expanded(
              child: Text(
                meeting.awayTeamName,
                textAlign: TextAlign.end,
                style: context.matchText.label,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A big number over what it counts (a team's wins, or the draws); the label wraps.
class TallyColumn extends StatelessWidget {
  const TallyColumn({
    required this.count,
    required this.label,
    required this.color,
    super.key,
  });

  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        '$count',
        style: context.matchText.digits.copyWith(
          fontSize: 24,
          height: 1.1,
          color: color,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        textAlign: TextAlign.center,
        style: context.matchText.caption.copyWith(fontSize: 12, height: 1.3),
      ),
    ],
  );
}

/// One part of the tally bar, as wide as its count; nothing when the count is zero.
class TallySegment extends StatelessWidget {
  const TallySegment({required this.flex, required this.color, super.key});

  final int flex;
  final Color color;

  @override
  Widget build(BuildContext context) => flex == 0
      ? const SizedBox.shrink()
      : Expanded(
          flex: flex,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        );
}
