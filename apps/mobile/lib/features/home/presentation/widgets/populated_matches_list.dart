import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/home_routes.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_state.dart';
import 'package:the_game/features/home/presentation/widgets/hub_match_card_tile.dart';
import 'package:the_game/features/home/presentation/widgets/matches_competition_strip.dart';
import 'package:the_game/features/home/presentation/widgets/matches_header_controls.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Populated scrollable body of `HomeScreen` (`Main.dc.html`).
class PopulatedMatchesList extends StatelessWidget {
  const PopulatedMatchesList({
    required this.state,
    required this.todayUtc,
    required this.nowUtc,
    required this.topInset,
    required this.bottomPadding,
    required this.onSelectDayOffset,
    required this.onSelectCompetition,
    required this.onAdjustPrediction,
    super.key,
  });

  final MatchesHubState state;
  final DateTime todayUtc;
  final DateTime nowUtc;
  final double topInset;
  final double bottomPadding;
  final ValueChanged<int> onSelectDayOffset;
  final ValueChanged<String?> onSelectCompetition;
  final void Function(
    HubMatch match, {
    required bool isHome,
    required int delta,
  })
  onAdjustPrediction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final groups = state.groupedMatches;
    return ListView(
      padding: EdgeInsetsDirectional.only(top: topInset, bottom: bottomPadding),
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.extraLarge,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MatchesTopHeader(totalPoints: state.totalPoints),
              const SizedBox(height: MatchSpacing.large),
              MatchesDateStrip(
                todayUtc: todayUtc,
                selectedDayOffset: state.selectedDayOffset,
                onSelectDayOffset: onSelectDayOffset,
              ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.large),
        MatchesCompetitionStrip(
          competitions: state.competitions,
          selectedCompetitionId: state.selectedCompetitionId,
          onSelectCompetition: onSelectCompetition,
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.extraLarge,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (groups.isEmpty) ...[
                const SizedBox(height: MatchSpacing.extraLarge),
                EmptyState(
                  title: l10n.matchesEmptyFilteredTitle,
                  message: l10n.matchesEmptyDayBody,
                ),
              ],
              for (final group in groups) ...[
                const SizedBox(height: MatchSpacing.large),
                Text(
                  group.headerLabel,
                  style: context.matchText.caption.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                for (final match in group.matches) ...[
                  const SizedBox(height: MatchSpacing.large),
                  HubMatchCardTile(
                    match: match,
                    ownPrediction: state.ownPredictions[match.id],
                    nowUtc: nowUtc,
                    onAdjustPrediction: ({required isHome, required delta}) =>
                        onAdjustPrediction(match, isHome: isHome, delta: delta),
                    onTap: () => context.push(HomePaths.matchDetails(match.id)),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
