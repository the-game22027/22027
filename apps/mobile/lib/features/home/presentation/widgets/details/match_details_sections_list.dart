import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_motm_models.dart';
import 'package:the_game/features/home/presentation/view_models/match_prediction_draft.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';
import 'package:the_game/features/home/presentation/widgets/details/head_to_head_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/lineup_pitch_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_events_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_hero.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_stats_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/motm_pick_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/motm_pick_parts.dart';
import 'package:the_game/features/home/presentation/widgets/details/motm_standing_cards.dart';
import 'package:the_game/features/home/presentation/widgets/details/prediction_editor_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/prediction_summary_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/team_form_card.dart';
import 'package:the_game/features/home/presentation/widgets/friends_predictions_section.dart';

/// The details screen under its hero, by the match's [PredictionPhase]. The same order in every
/// phase: your prediction first, then the Man of the Match, then the match itself (events, numbers,
/// lineups) or its preview (head-to-head, form). A section without data is left out.
class MatchDetailsSectionsList extends StatelessWidget {
  const MatchDetailsSectionsList({
    required this.details,
    required this.phase,
    required this.draft,
    required this.onChangeGoals,
    required this.onToggleDouble,
    required this.onPickManOfTheMatch,
    required this.onSave,
    super.key,
  });

  final HubMatchDetailsBundle details;
  final PredictionPhase phase;
  final MatchPredictionDraft? draft;
  final void Function({required bool isHome, required int delta}) onChangeGoals;
  final VoidCallback onToggleDouble;
  final ValueChanged<String> onPickManOfTheMatch;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final sections = [
      _prediction(),
      ..._manOfTheMatch(),
      if (phase == PredictionPhase.live || phase == PredictionPhase.finished)
        ..._played()
      else
        ..._preview(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MatchHero(details: details, phase: phase),
        for (final section in sections) ...[
          const SizedBox(height: MatchSpacing.large),
          section,
        ],
      ],
    );
  }

  Widget _prediction() => switch ((phase, draft)) {
    (PredictionPhase.open, final draft?) => PredictionEditorCard(
      match: details.match,
      draft: draft,
      onChangeGoals: onChangeGoals,
      onToggleDouble: onToggleDouble,
      onSave: onSave,
    ),
    _ => PredictionSummaryCard(details: details, phase: phase),
  };

  List<Widget> _manOfTheMatch() {
    final motm = details.motm;
    final draft = this.draft;
    return switch (phase) {
      PredictionPhase.open
          when draft != null &&
              details.hasLineups &&
              motm?.status == HubMotmStatus.open =>
        [
          MotmPickCard(
            match: details.match,
            lineups: details.lineups,
            draft: draft,
            onPick: onPickManOfTheMatch,
            onSave: onSave,
          ),
        ],
      PredictionPhase.open => [const MotmWaitingCard()],
      PredictionPhase.live when motm?.leaders.isNotEmpty ?? false => [
        MotmRaceCard(
          leaders: motm!.leaders,
          myPickId: details.ownPrediction?.motmPlayerId,
        ),
      ],
      PredictionPhase.finished
          when motm != null &&
              (motm.status == HubMotmStatus.decided ||
                  motm.status == HubMotmStatus.noResult) =>
        [
          MotmWinnerCard(
            standing: motm,
            myPickId: details.ownPrediction?.motmPlayerId,
            myPickName: details.findPlayerName(
              details.ownPrediction?.motmPlayerId,
            ),
          ),
        ],
      _ => const [],
    };
  }

  List<Widget> _played() => [
    if (details.events.isNotEmpty) MatchEventsCard(events: details.events),
    if (details.stats.isNotEmpty)
      MatchStatsCard(
        stats: details.stats,
        isLive: phase == PredictionPhase.live,
      ),
    if (details.friendsPredictions.isNotEmpty)
      FriendsPredictionsSection(
        match: details.match,
        friends: details.friendsPredictions,
      ),
    if (details.lineups.isNotEmpty)
      LineupPitchCard(match: details.match, lineups: details.lineups),
  ];

  List<Widget> _preview() {
    final preview = details.preview;
    return [
      if (preview?.headToHead case final headToHead?
          when headToHead.meetings.isNotEmpty)
        HeadToHeadCard(match: details.match, headToHead: headToHead),
      if (preview != null &&
          (preview.homeForm.results.isNotEmpty ||
              preview.awayForm.results.isNotEmpty))
        TeamFormCard(match: details.match, preview: preview),
      if (details.lineups.isNotEmpty && phase != PredictionPhase.open)
        LineupPitchCard(match: details.match, lineups: details.lineups),
    ];
  }
}
