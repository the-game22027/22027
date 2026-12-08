import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_formatters.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_hero_center.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_status_chip.dart';

/// The match at the top of the details screen, the same in every phase: both crests and names
/// (scorers under them once played), kickoff or score in the middle, and one status chip under it.
class MatchHero extends StatelessWidget {
  const MatchHero({required this.details, required this.phase, super.key});

  final HubMatchDetailsBundle details;
  final PredictionPhase phase;

  @override
  Widget build(BuildContext context) {
    final match = details.match;
    final score = match.score;
    final isPlayed =
        score != null &&
        (phase == PredictionPhase.live || phase == PredictionPhase.finished);
    return Column(
      children: [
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
              padding: const EdgeInsets.only(top: 18),
              child: isPlayed
                  ? MatchHeroScore(
                      home: score.home,
                      away: score.away,
                      isFinished: phase == PredictionPhase.finished,
                    )
                  : MatchHeroKickoff(match: match),
            ),
            Expanded(
              child: _TeamColumn(
                team: match.awayTeam,
                scorers: _scorers(HubSide.away),
              ),
            ),
          ],
        ),
        const SizedBox(height: MatchSpacing.medium),
        MatchStatusChip(details: details, phase: phase),
        if (details.venue case final venue? when phase == PredictionPhase.open)
          Padding(
            padding: const EdgeInsets.only(top: MatchSpacing.small),
            child: Text(
              venue,
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(fontSize: 12),
            ),
          ),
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
      DecoratedBox(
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
            size: 52,
          ),
        ),
      ),
      const SizedBox(height: MatchSpacing.small),
      Text(
        team.name,
        textAlign: TextAlign.center,
        style: context.matchText.label.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
      ),
      for (final scorer in scorers)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            scorer,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
        ),
    ],
  );
}
