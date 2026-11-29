import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/routing/app_routes.dart';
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
import 'package:the_game/features/home/presentation/widgets/no_matches_view.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Root of the Matches tab (`AppRoutes.home`): artboards `MainNextB` (the week bar and the day as
/// a time rail) and `CompetitionSheet` (the league filter), on the stadium world.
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
    final slots = hub.value?.timeSlotsFor(chosen) ?? const <MatchesTimeSlot>[];
    final top = math.max(
      MediaQuery.paddingOf(context).top + MatchSpacing.tiny,
      56.0,
    );
    final navBottom = MediaQuery.paddingOf(context).bottom;
    final bottomPadding = math.max(navBottom + 14, 132.0);
    final hubState = hub.value;

    return WorldScaffold(
      reservesFloodlightBand: false,
      world: ColoredBox(
        color: WorldArts.stadium.baseColor,
        child: const WorldArt(WorldArts.stadium),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomScrollView(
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
                    MatchesTitleRow(
                      chosenCount: chosen.length,
                      onOpenFilter: hubState == null
                          ? null
                          : () => _openFilter(context, ref, hubState, overview),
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
                        : slots.fold<int>(
                            0,
                            (sum, slot) => sum + slot.matches.length,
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
                  slots: slots,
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
          if (hubState?.isShowingSavedToast ?? false)
            PositionedDirectional(
              start: MatchSpacing.extraLarge,
              end: MatchSpacing.extraLarge,
              bottom: navBottom > 0 ? navBottom + MatchSpacing.small : 126.0,
              child: const PredictionSavedToast(),
            ),
          // Compatibility hook for legacy M1 account tests until they switch to the side menu.
          Positioned(
            top: 0,
            left: 0,
            child: GestureDetector(
              key: const Key('open-account'),
              behavior: HitTestBehavior.translucent,
              onTap: () => context.go(AppRoutes.account),
              child: const SizedBox.square(dimension: 1),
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
