import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/pull_to_refresh.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/simple_worlds.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/session/player_profile_reload_request.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_view_model.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_controls.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_rows.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The ranking tab (`AppRoutes.ranking`, artboard `Leaderboard`): predictions vs battles boards,
/// weekly/monthly/seasonal/all-time periods, monthly prize notice, endless rows, and my rank bar.
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selection = ref.watch(leaderboardFilterProvider);
    final filterNotifier = ref.read(leaderboardFilterProvider.notifier);
    final boardAsync = ref.watch(leaderboardBoardProvider(selection));
    final topInset = math.max(
      MediaQuery.paddingOf(context).top + MatchSpacing.medium,
      60.0,
    );
    // Leaves room for the shell's extended MatchNavBar (when inside AppShell) plus MyRankBar.
    final myRankBottom =
        MediaQuery.paddingOf(context).bottom + MatchSpacing.medium;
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
                  myRankBottom + 88,
                ),
                children: [
                  Text(l10n.rankingTitle, style: context.matchText.pageTitle),
                  const SizedBox(height: 14),
                  LeaderboardControls(
                    selection: selection,
                    onCategorySelected: filterNotifier.selectCategory,
                    onKindSelected: filterNotifier.selectKind,
                  ),
                  const SizedBox(height: 14),
                  switch (boardAsync) {
                    AsyncData(:final value) when value.rows.isEmpty =>
                      EmptyState(
                        title: l10n.rankingEmptyTitle,
                        message: l10n.rankingEmptyMessage,
                      ),
                    AsyncData(:final value) => Column(
                      children: [
                        for (
                          var index = 0;
                          index < value.rows.length;
                          index++
                        ) ...[
                          if (index > 0) const SizedBox(height: 6),
                          LeaderboardEntryTile(row: value.rows[index]),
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
            PositionedDirectional(
              start: MatchSpacing.screenGutter,
              end: MatchSpacing.screenGutter,
              bottom: myRankBottom,
              child: MyRankBar(board: value),
            ),
        ],
      ),
    );
  }
}
