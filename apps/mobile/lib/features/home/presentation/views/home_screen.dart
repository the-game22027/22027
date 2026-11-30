import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/pull_to_refresh.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/worlds/art_world.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/session/player_profile_reload_request.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/home_routes.dart';
import 'package:the_game/features/home/presentation/view_models/matches_competition_filter.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_state.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_view_model.dart';
import 'package:the_game/features/home/presentation/view_models/matches_week_overview.dart';
import 'package:the_game/features/home/presentation/widgets/matches_competition_sheet.dart';
import 'package:the_game/features/home/presentation/widgets/matches_day_header.dart';
import 'package:the_game/features/home/presentation/widgets/matches_day_slivers.dart';
import 'package:the_game/features/home/presentation/widgets/matches_title_row.dart';
import 'package:the_game/features/home/presentation/widgets/matches_week_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Root of the Matches tab (`AppRoutes.home`): week bar, sticky day header, matches grouped by
/// competition with compact cards, and `CompetitionSheet` (league filter) on the stadium world.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final nowUtc = ref.watch(homeClockProvider)();
    final todayUtc = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
    final dayOffset = ref.watch(matchesDayOffsetProvider);
    final hub = ref.watch(matchesHubViewModelProvider);
    final chosen = ref.watch(matchesCompetitionFilterProvider);
    final overview =
        ref.watch(matchesWeekOverviewProvider).value ??
        MatchesWeekOverview.empty;
    final groups =
        hub.value?.competitionGroupsFor(chosen) ??
        const <MatchesCompetitionGroup>[];
    final top = math.max(
      MediaQuery.paddingOf(context).top + MatchSpacing.tiny,
      56.0,
    );
    final navBottom = MediaQuery.paddingOf(context).bottom;
    final bottomPadding = math.max(navBottom + 14, 132.0);
    final hubState = hub.value;
    ref.listen(
      matchesHubViewModelProvider.select(
        (hub) => hub.value?.isShowingSavedToast ?? false,
      ),
      (was, isShowing) {
        if (isShowing && !(was ?? false)) {
          TopNotice.show(
            context,
            l10n.predictionsSavedToastTitle,
            detail: l10n.predictionsSavedToastBody,
          );
        }
      },
    );

    return WorldScaffold(
      reservesFloodlightBand: false,
      world: const ArtWorld(WorldArts.stadium),
      body: Stack(
        fit: StackFit.expand,
        children: [
          PullToRefresh(
            edgeOffset: MediaQuery.paddingOf(context).top,
            onRefresh: () async {
              ref
                ..read(
                  playerProfileReloadRequestProvider.notifier,
                ).requestReload()
                ..invalidate(matchesHubViewModelProvider)
                ..invalidate(matchesWeekOverviewProvider);
              await ref.read(matchesHubViewModelProvider.future);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    MatchSpacing.screenGutter,
                    top,
                    MatchSpacing.screenGutter,
                    MatchSpacing.medium,
                  ),
                  sliver: SliverList.list(
                    children: [
                      const SizedBox(height: MatchSpacing.medium),
                      MatchesTitleRow(
                        chosenCount: chosen.length,
                        onOpenFilter: hubState == null
                            ? null
                            : () =>
                                  _openFilter(context, ref, hubState, overview),
                      ),
                      const SizedBox(height: MatchSpacing.medium),
                      MatchesWeekBar(
                        todayUtc: todayUtc,
                        selectedDayOffset: dayOffset,
                        overview: overview,
                        onSelectDayOffset: ref
                            .read(matchesDayOffsetProvider.notifier)
                            .selectDayOffset,
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.screenGutter,
                  ),
                  sliver: SliverPersistentHeader(
                    pinned: true,
                    delegate: MatchesDayHeaderDelegate(
                      dayUtc: todayUtc.add(Duration(days: dayOffset)),
                      isToday: dayOffset == 0,
                      matchCount: hubState == null
                          ? null
                          : groups.fold<int>(
                              0,
                              (sum, group) => sum + group.matches.length,
                            ),
                      l10n: l10n,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    MatchSpacing.screenGutter,
                    MatchSpacing.small,
                    MatchSpacing.screenGutter,
                    bottomPadding,
                  ),
                  sliver: MatchesDaySlivers(
                    hub: hub,
                    groups: groups,
                    nowUtc: nowUtc,
                    onAdjustPrediction:
                        (match, {required isHome, required delta}) {
                          unawaited(
                            ref
                                .read(matchesHubViewModelProvider.notifier)
                                .adjustPrediction(
                                  match,
                                  isHome: isHome,
                                  delta: delta,
                                ),
                          );
                        },
                    onOpenMatch: (match) =>
                        context.push(HomePaths.matchDetails(match.id)),
                    onPlay: () => context.push(AppRoutes.play),
                    onRetry: () => ref.invalidate(matchesHubViewModelProvider),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFilter(
    BuildContext context,
    WidgetRef ref,
    MatchesHubState hubState,
    MatchesWeekOverview overview,
  ) async {
    final result = await showMatchesCompetitionSheet(
      context,
      competitions: hubState.competitions,
      matchesPerCompetition: overview.matchesPerCompetition,
      chosen: ref.read(matchesCompetitionFilterProvider),
    );
    if (result != null) {
      ref.read(matchesCompetitionFilterProvider.notifier).choose(result);
    }
  }
}
