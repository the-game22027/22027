import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_motm_models.dart';
import 'package:the_game/features/home/presentation/view_models/match_prediction_draft.dart';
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

/// The sections of the details screen for the match's state, in the artboards' order: before
/// kickoff (`DetailsNextUpcoming` / `DetailsNextLineups`), live (`DetailsNextLive`) and finished
/// (`DetailsNextFinished`). A section without data is left out.
class MatchDetailsSectionsList extends StatelessWidget {
  const MatchDetailsSectionsList({
    required this.details,
    required this.draft,
    required this.onChangeGoals,
    required this.onPickManOfTheMatch,
    required this.onSave,
    super.key,
  });

  final HubMatchDetailsBundle details;
  final MatchPredictionDraft? draft;
  final void Function({required bool isHome, required int delta}) onChangeGoals;
  final ValueChanged<String> onPickManOfTheMatch;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final match = details.match;
    final sections = switch (match.status) {
      HubMatchStatus.scheduled when match.isPredictable => _beforeKickoff(),
      HubMatchStatus.live => _live(),
      HubMatchStatus.finished => _finished(),
      _ => [PredictionSummaryCard(details: details)],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MatchHero(details: details),
        for (final section in sections) ...[
          const SizedBox(height: MatchSpacing.large),
          section,
        ],
      ],
    );
  }

  List<Widget> _beforeKickoff() {
    final draft = this.draft;
    final match = details.match;
    final preview = details.preview;
    final isMotmOpen =
        details.hasLineups && details.motm?.status == HubMotmStatus.open;
    return [
      if (draft != null && isMotmOpen)
        MotmPickCard(
          match: match,
          lineups: details.lineups,
          draft: draft,
          onPick: onPickManOfTheMatch,
          onSave: onSave,
        ),
      if (draft != null)
        PredictionEditorCard(
          match: match,
          draft: draft,
          onChangeGoals: onChangeGoals,
          onSave: onSave,
        ),
      if (preview?.headToHead case final headToHead?
          when headToHead.meetings.isNotEmpty)
        HeadToHeadCard(match: match, headToHead: headToHead),
      if (preview != null &&
          (preview.homeForm.results.isNotEmpty ||
              preview.awayForm.results.isNotEmpty))
        TeamFormCard(match: match, preview: preview),
      if (!isMotmOpen) const MotmWaitingCard(),
    ];
  }

  List<Widget> _live() => [
    PredictionSummaryCard(details: details),
    if (details.motm?.leaders case final leaders? when leaders.isNotEmpty)
      MotmRaceCard(
        leaders: leaders,
        myPickId: details.ownPrediction?.motmPlayerId,
      ),
    if (details.events.isNotEmpty) MatchEventsCard(events: details.events),
    if (details.stats.isNotEmpty)
      MatchStatsCard(stats: details.stats, isLive: true),
    if (details.lineups.isNotEmpty)
      LineupPitchCard(match: details.match, lineups: details.lineups),
  ];

  List<Widget> _finished() {
    final motm = details.motm;
    final pickId = details.ownPrediction?.motmPlayerId;
    return [
      PredictionSummaryCard(details: details),
      if (motm != null &&
          (motm.status == HubMotmStatus.decided ||
              motm.status == HubMotmStatus.noResult))
        MotmWinnerCard(
          standing: motm,
          myPickId: pickId,
          myPickName: _playerName(pickId),
        ),
      if (details.friendsPredictions.isNotEmpty)
        FriendsPredictionsSection(
          match: details.match,
          friends: details.friendsPredictions,
        ),
    ];
  }

  String? _playerName(String? playerId) {
    for (final lineup in details.lineups) {
      for (final player in [...lineup.starters, ...lineup.bench]) {
        if (player.playerId == playerId) return player.name;
      }
    }
    return null;
  }
}
