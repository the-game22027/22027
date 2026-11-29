import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/pull_to_refresh.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/home/presentation/view_models/match_details_view_model.dart';
import 'package:the_game/features/home/presentation/widgets/friends_predictions_section.dart';
import 'package:the_game/features/home/presentation/widgets/match_details_sections.dart';
import 'package:the_game/features/home/presentation/widgets/motm_vote_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Match details screen (`Details.dc.html`, `/home/matches/:matchId`).
class MatchDetailsScreen extends ConsumerWidget {
  const MatchDetailsScreen({required this.matchId, super.key});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bundleAsync = ref.watch(matchDetailsViewModelProvider(matchId));
    final topInset = math.max(
      MediaQuery.paddingOf(context).top + MatchSpacing.small,
      56.0,
    );
    final bottomPadding = math.max(
      MediaQuery.paddingOf(context).bottom + 14,
      132.0,
    );

    final match = bundleAsync.value?.match;
    final round = match?.roundLabel?.trim();
    final headerText = match == null
        ? ''
        : (round != null && round.isNotEmpty
              ? '${match.competitionName} · $round'
              : match.competitionName);

    return Scaffold(
      body: PullToRefresh(
        onRefresh: () async {
          ref.invalidate(matchDetailsViewModelProvider(matchId));
          await ref.read(matchDetailsViewModelProvider(matchId).future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.extraLarge,
            topInset,
            MatchSpacing.extraLarge,
            bottomPadding,
          ),
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: l10n.matchesDetailsBackTooltip,
                  child: Material(
                    color: NightMatchColors.raised,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.home);
                        }
                      },
                      child: const SizedBox.square(
                        dimension: MatchSizes.touchTarget,
                        child: Icon(
                          Icons.chevron_left_rounded,
                          size: 24,
                          color: NightMatchColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    headerText,
                    textAlign: TextAlign.center,
                    style: context.matchText.caption.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox.square(dimension: MatchSizes.touchTarget),
              ],
            ),
            const SizedBox(height: MatchSpacing.large),
            switch (bundleAsync) {
              AsyncData(:final value) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MatchScoreboardCard(match: value.match),
                  const SizedBox(height: MatchSpacing.large),
                  OwnPredictionCard(
                    match: value.match,
                    ownPrediction: value.ownPrediction,
                  ),
                  if (value.friendsPredictions.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    FriendsPredictionsSection(
                      match: value.match,
                      friends: value.friendsPredictions,
                    ),
                  ],
                  if (value.motmPoll case final poll?) ...[
                    const SizedBox(height: MatchSpacing.large),
                    MotmVoteCard(
                      poll: poll,
                      onSelectCandidate: (playerId) => unawaited(
                        ref
                            .read(
                              matchDetailsViewModelProvider(matchId).notifier,
                            )
                            .voteForMotm(playerId),
                      ),
                    ),
                  ],
                ],
              ),
              AsyncError(:final error) => ErrorCard(
                title: l10n.matchesHeaderTitle,
                message: describeErrorForUser(error, l10n),
                retryLabel: l10n.tryAgainButton,
                onRetry: () =>
                    ref.invalidate(matchDetailsViewModelProvider(matchId)),
              ),
              _ => const LoadingCards(count: 3),
            },
          ],
        ),
      ),
    );
  }
}
