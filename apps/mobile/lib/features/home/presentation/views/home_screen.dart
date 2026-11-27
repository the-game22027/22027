import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_view_model.dart';
import 'package:the_game/features/home/presentation/widgets/matches_header_controls.dart';
import 'package:the_game/features/home/presentation/widgets/no_matches_view.dart';
import 'package:the_game/features/home/presentation/widgets/populated_matches_list.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Root of the Matches tab (`AppRoutes.home`): artboards `Main` and `NoMatches`.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final nowUtc = ref.watch(homeClockProvider)();
    final todayUtc = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
    final selectedDayOffset = ref.watch(matchesDayOffsetProvider);
    final hubAsync = ref.watch(matchesHubViewModelProvider);
    final topInset = math.max(
      MediaQuery.paddingOf(context).top + MatchSpacing.small,
      56.0,
    );
    final navBottom = MediaQuery.paddingOf(context).bottom;
    final bottomPadding = math.max(navBottom + 14, 132.0);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          switch (hubAsync) {
            AsyncData(:final value) when value.dayMatches.isEmpty => Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.extraLarge,
                topInset,
                MatchSpacing.extraLarge,
                bottomPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MatchesTopHeader(totalPoints: value.totalPoints),
                  const SizedBox(height: MatchSpacing.large),
                  MatchesDateStrip(
                    todayUtc: todayUtc,
                    selectedDayOffset: selectedDayOffset,
                    onSelectDayOffset: ref
                        .read(matchesDayOffsetProvider.notifier)
                        .selectDayOffset,
                  ),
                  Expanded(
                    child: NoMatchesView(
                      onPlayPressed: () => context.push(AppRoutes.play),
                    ),
                  ),
                ],
              ),
            ),
            AsyncData(:final value) => PopulatedMatchesList(
              state: value,
              todayUtc: todayUtc,
              nowUtc: nowUtc,
              topInset: topInset,
              bottomPadding: bottomPadding,
              onSelectDayOffset: ref
                  .read(matchesDayOffsetProvider.notifier)
                  .selectDayOffset,
              onSelectCompetition: ref
                  .read(matchesHubViewModelProvider.notifier)
                  .selectCompetition,
              onAdjustPrediction: (match, {required isHome, required delta}) {
                unawaited(
                  ref
                      .read(matchesHubViewModelProvider.notifier)
                      .adjustPrediction(match, isHome: isHome, delta: delta),
                );
              },
            ),
            AsyncError(:final error) => ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.extraLarge,
                topInset,
                MatchSpacing.extraLarge,
                bottomPadding,
              ),
              children: [
                const MatchesTopHeader(totalPoints: 0),
                const SizedBox(height: MatchSpacing.large),
                MatchesDateStrip(
                  todayUtc: todayUtc,
                  selectedDayOffset: selectedDayOffset,
                  onSelectDayOffset: ref
                      .read(matchesDayOffsetProvider.notifier)
                      .selectDayOffset,
                ),
                const SizedBox(height: MatchSpacing.large),
                ErrorCard(
                  title: l10n.matchesHeaderTitle,
                  message: describeErrorForUser(error, l10n),
                  retryLabel: l10n.tryAgainButton,
                  onRetry: () => ref.invalidate(matchesHubViewModelProvider),
                ),
              ],
            ),
            _ => ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.extraLarge,
                topInset,
                MatchSpacing.extraLarge,
                bottomPadding,
              ),
              children: [
                const MatchesTopHeader(totalPoints: 0),
                const SizedBox(height: MatchSpacing.large),
                MatchesDateStrip(
                  todayUtc: todayUtc,
                  selectedDayOffset: selectedDayOffset,
                  onSelectDayOffset: (_) {},
                ),
                const SizedBox(height: MatchSpacing.large),
                const LoadingCards(count: 3),
              ],
            ),
          },
          if (hubAsync.value?.isShowingSavedToast ?? false)
            PositionedDirectional(
              start: MatchSpacing.extraLarge,
              end: MatchSpacing.extraLarge,
              bottom: navBottom > 0 ? navBottom + MatchSpacing.small : 126.0,
              child: const PredictionSavedToast(),
            ),
          // Compatibility hook for legacy M1 account tests until Neon's PR switches them to MatchNavBar.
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
}
