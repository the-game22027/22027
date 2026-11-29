import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_state.dart';
import 'package:the_game/features/home/presentation/widgets/matches_competition_group.dart';
import 'package:the_game/features/home/presentation/widgets/no_matches_view.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The part of the matches tab under the week bar and the sticky day title: matches grouped by
/// competition, or the empty, filtered-out, error, and loading states.
class MatchesDaySlivers extends StatelessWidget {
  const MatchesDaySlivers({
    required this.hub,
    required this.groups,
    required this.nowUtc,
    required this.onAdjustPrediction,
    required this.onOpenMatch,
    required this.onPlay,
    required this.onRetry,
    super.key,
  });

  final AsyncValue<MatchesHubState> hub;
  final List<MatchesCompetitionGroup> groups;
  final DateTime nowUtc;
  final void Function(
    HubMatch match, {
    required bool isHome,
    required int delta,
  })
  onAdjustPrediction;
  final ValueChanged<HubMatch> onOpenMatch;
  final VoidCallback onPlay;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (hub) {
      AsyncData(:final value) when value.dayMatches.isEmpty =>
        SliverToBoxAdapter(
          child: SizedBox(
            height: 420,
            child: NoMatchesView(onPlayPressed: onPlay),
          ),
        ),
      AsyncData() when groups.isEmpty => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: MatchSpacing.extraLarge),
          child: EmptyState(
            title: l10n.matchesEmptyFilteredTitle,
            message: l10n.matchesEmptyDayBody,
          ),
        ),
      ),
      AsyncData(:final value) => SliverList.builder(
        itemCount: groups.length,
        itemBuilder: (context, index) => MatchesCompetitionGroupSection(
          group: groups[index],
          ownPredictions: value.ownPredictions,
          nowUtc: nowUtc,
          onAdjustPrediction: onAdjustPrediction,
          onOpenMatch: onOpenMatch,
        ),
      ),
      AsyncError(:final error) => SliverToBoxAdapter(
        child: ErrorCard(
          title: l10n.matchesHeaderTitle,
          message: describeErrorForUser(error, l10n),
          retryLabel: l10n.tryAgainButton,
          onRetry: onRetry,
        ),
      ),
      _ => const SliverToBoxAdapter(child: LoadingCards(count: 3)),
    };
  }
}
