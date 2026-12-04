import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_formatters.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_hero_center.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The two teams and the middle: kickoff time and countdown before the match, the score while it is
/// played and after; scorers under each crest; the venue before kickoff.
class MatchHero extends StatelessWidget {
  const MatchHero({required this.details, super.key});

  final HubMatchDetailsBundle details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final match = details.match;
    final score = match.score;
    final isPlayed =
        score != null &&
        (match.status == HubMatchStatus.live ||
            match.status == HubMatchStatus.finished);
    final countdown = match.status == HubMatchStatus.scheduled
        ? formatKickoffCountdown(match.kickoffAt, details.serverTime, l10n)
        : null;
    return Column(
      children: [
        if (match.status == HubMatchStatus.live)
          Pill(
            label: details.liveMinute == null
                ? l10n.matchDetailsLiveNoMinute
                : l10n.matchDetailsLivePill(details.liveMinute!),
            color: NightMatchColors.wrong,
            dotColor: NightMatchColors.wrong,
          )
        else if (match.status == HubMatchStatus.finished)
          Pill(label: l10n.matchDetailsEndedPill)
        else if (match.status != HubMatchStatus.scheduled)
          Pill(
            label: formatMatchDetailsStatus(match, l10n),
            color: NightMatchColors.yellowCard,
          ),
        const SizedBox(height: MatchSpacing.medium),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _TeamColumn(
                team: match.homeTeam,
                scorers: _scorers(HubSide.home),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: MatchSpacing.medium),
              child: isPlayed
                  ? MatchHeroScore(
                      home: score.home,
                      away: score.away,
                      isFinished: match.status == HubMatchStatus.finished,
                    )
                  : MatchHeroKickoff(match: match, l10n: l10n),
            ),
            Expanded(
              child: _TeamColumn(
                team: match.awayTeam,
                scorers: _scorers(HubSide.away),
              ),
            ),
          ],
        ),
        if (countdown != null) ...[
          const SizedBox(height: MatchSpacing.medium),
          Pill(label: countdown, color: NightMatchColors.right),
        ],
        if (details.venue case final venue?
            when match.status == HubMatchStatus.scheduled) ...[
          const SizedBox(height: MatchSpacing.small),
          Text(venue, style: context.matchText.caption.copyWith(fontSize: 12)),
        ],
      ],
    );
  }

  List<String> _scorers(HubSide side) => [
    for (final event in details.events.reversed)
      if (event.type.isGoal && event.side == side)
        '${event.playerName} ${formatEventMinute(event)}',
  ];
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({required this.team, required this.scorers});

  final HubTeam team;
  final List<String> scorers;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      NetworkCrest(code: team.badgeCode, imageUrl: team.crestUrl, size: 68),
      const SizedBox(height: MatchSpacing.small),
      Text(
        team.name,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: context.matchText.label.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      for (final scorer in scorers)
        Text(
          scorer,
          textAlign: TextAlign.center,
          style: context.matchText.caption.copyWith(fontSize: 12),
        ),
    ],
  );
}
