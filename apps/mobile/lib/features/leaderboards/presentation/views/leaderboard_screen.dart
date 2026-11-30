import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/pull_to_refresh.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/worlds/simple_worlds.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/navigation/nav_dock_compact.dart';
import 'package:the_game/core/session/player_profile_reload_request.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_view_model.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_header.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_podium.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_rows.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/my_rank_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The ranking tab (`AppRoutes.ranking`): the title with its period, the predictions / questions
/// switch, the podium of the first three, the rest in one list, and my rank on the nav bar.
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  /// The gap between my rank card and the play button above the nav bar.
  static const _gapOverNavBar = 4.0;

  /// How tall my rank card is, with room around it, for the list's end padding.
  static const _rankBarRoom = 96.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selection = ref.watch(leaderboardFilterProvider);
    final filterNotifier = ref.read(leaderboardFilterProvider.notifier);
    final boardAsync = ref.watch(leaderboardBoardProvider(selection));
    final isNavBarCompact = ref.watch(navDockCompactProvider);
    final topInset = math.max(
      MediaQuery.paddingOf(context).top + MatchSpacing.medium,
      60.0,
    );
    // The shell's bottom padding is what the full nav bar covers; the rank card sits on the bar as
    // it is now and follows it down when it shrinks.
    final covered = MediaQuery.paddingOf(context).bottom;
    final rankBarBottom =
        covered -
        (isNavBarCompact ? MatchNavBar.shrinkOffset : 0) +
        MatchNavBar.playButtonRise +
        _gapOverNavBar;
    return WorldScaffold(
      reservesFloodlightBand: false,
      world: const SimpleWorldView(SimpleWorld.podiumGlow),
      body: Stack(
        fit: StackFit.expand,
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < 200) {
                unawaited(
                  ref
                      .read(leaderboardBoardProvider(selection).notifier)
                      .loadNextPage(),
                );
              }
              return false;
            },
            child: PullToRefresh(
              edgeOffset: MediaQuery.paddingOf(context).top,
              onRefresh: () async {
                ref
                  ..read(
                    playerProfileReloadRequestProvider.notifier,
                  ).requestReload()
                  ..invalidate(leaderboardBoardProvider(selection));
                await ref.read(leaderboardBoardProvider(selection).future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsetsDirectional.fromSTEB(
                  MatchSpacing.screenGutter,
                  topInset,
                  MatchSpacing.screenGutter,
                  covered + _rankBarRoom,
                ),
                children: [
                  LeaderboardHeader(
                    selection: selection,
                    onCategorySelected: filterNotifier.selectCategory,
                    onKindSelected: filterNotifier.selectKind,
                  ),
                  const SizedBox(height: MatchSpacing.extraLarge),
                  switch (boardAsync) {
                    AsyncData(:final value) when value.rows.isEmpty =>
                      EmptyState(
                        title: l10n.rankingEmptyTitle,
                        message: l10n.rankingEmptyMessage,
                      ),
                    AsyncData(:final value) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LeaderboardPodium(rows: value.rows.take(3).toList()),
                        if (value.rows.length > 3) ...[
                          const SizedBox(height: MatchSpacing.large),
                          LeaderboardList(rows: value.rows.sublist(3)),
                        ],
                      ],
                    ),
                    AsyncError(:final error) => ErrorCard(
                      title: l10n.rankingTitle,
                      message: describeErrorForUser(error, l10n),
                      retryLabel: l10n.tryAgainButton,
                      onRetry: () =>
                          ref.invalidate(leaderboardBoardProvider(selection)),
                    ),
                    _ => const LoadingCards(count: 5),
                  },
                ],
              ),
            ),
          ),
          if (boardAsync case AsyncData(:final value))
            AnimatedPositionedDirectional(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              start: 10,
              end: 10,
              bottom: rankBarBottom,
              child: MyRankBar(board: value),
            ),
        ],
      ),
    );
  }
}
