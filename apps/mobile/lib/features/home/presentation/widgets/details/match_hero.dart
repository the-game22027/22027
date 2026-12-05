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
import 'package:the_game/features/home/presentation/widgets/details/match_league_banner.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Full-width league banner, status badge, crests, kickoff/score, countdown and venue.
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
        MatchLeagueBanner(match: match),
        if (_statusPill(l10n) case final pill?) ...[
          const SizedBox(height: MatchSpacing.medium),
          pill,
        ],
        const SizedBox(height: MatchSpacing.large),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: _TeamCrestBadge(team: match.homeTeam)),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MatchSpacing.small,
              ),
              child: isPlayed
                  ? MatchHeroScore(
                      home: score.home,
                      away: score.away,
                      isFinished: match.status == HubMatchStatus.finished,
                    )
                  : MatchHeroKickoff(match: match, l10n: l10n),
            ),
            Expanded(child: _TeamCrestBadge(team: match.awayTeam)),
          ],
        ),
        const SizedBox(height: MatchSpacing.small + 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _TeamMeta(
                name: match.homeTeam.name,
                scorers: _scorers(HubSide.home),
              ),
            ),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(
              child: _TeamMeta(
                name: match.awayTeam.name,
                scorers: _scorers(HubSide.away),
              ),
            ),
          ],
        ),
        if (countdown != null) ...[
          const SizedBox(height: MatchSpacing.medium + 2),
          Pill(
            label: countdown,
            color: NightMatchColors.right,
            background: NightMatchColors.right.withValues(alpha: 0.14),
          ),
        ],
        if (details.venue case final venue?
            when match.status == HubMatchStatus.scheduled) ...[
          const SizedBox(height: MatchSpacing.small),
          Text(
            venue,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget? _statusPill(AppLocalizations l10n) => switch (details.match.status) {
    HubMatchStatus.live => Pill(
      label: details.liveMinute == null
          ? l10n.matchDetailsLiveNoMinute
          : l10n.matchDetailsLivePill(details.liveMinute!),
      color: NightMatchColors.wrong,
      background: NightMatchColors.wrong.withValues(alpha: 0.14),
      dotColor: NightMatchColors.wrong,
    ),
    HubMatchStatus.finished => Pill(label: l10n.matchDetailsEndedPill),
    HubMatchStatus.scheduled => null,
    _ => Pill(
      label: formatMatchDetailsStatus(details.match, l10n),
      color: NightMatchColors.yellowCard,
    ),
  };

  List<String> _scorers(HubSide side) => [
    for (final event in details.events.reversed)
      if (event.type.isGoal && event.side == side)
        '${event.playerName} ${formatEventMinute(event)}',
  ];
}

class _TeamCrestBadge extends StatelessWidget {
  const _TeamCrestBadge({required this.team});

  final HubTeam team;

  @override
  Widget build(BuildContext context) => Center(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.card.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(MatchSpacing.small),
        child: NetworkCrest(
          code: team.badgeCode,
          imageUrl: team.crestUrl,
          size: 56,
        ),
      ),
    ),
  );
}

class _TeamMeta extends StatelessWidget {
  const _TeamMeta({required this.name, required this.scorers});

  final String name;
  final List<String> scorers;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        name,
        textAlign: TextAlign.center,
        style: context.matchText.label.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
      ),
      for (final scorer in scorers) ...[
        const SizedBox(height: 2),
        Text(
          scorer,
          textAlign: TextAlign.center,
          style: context.matchText.caption.copyWith(fontSize: 12),
        ),
      ],
    ],
  );
}
