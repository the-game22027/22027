import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/pull_to_refresh.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/worlds/match_details_world.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/match_details_view_model.dart';
import 'package:the_game/features/home/presentation/view_models/match_prediction_draft.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_details_header.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_details_sections_list.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Match details (`DetailsNext*` artboards, `/home/matches/:matchId`): one layout for every
/// [PredictionPhase], over the stadium world lit in the teams' colours.
class MatchDetailsScreen extends ConsumerWidget {
  const MatchDetailsScreen({required this.matchId, super.key});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detailsAsync = ref.watch(matchDetailsViewModelProvider(matchId));
    final draft = ref.watch(matchPredictionDraftProvider(matchId));
    final draftNotifier = ref.read(
      matchPredictionDraftProvider(matchId).notifier,
    );
    ref.listen(matchDetailsViewModelProvider(matchId), (_, next) {
      if (next case AsyncData(:final value)) {
        draftNotifier.seedFromSaved(value.ownPrediction);
      }
    });
    if (detailsAsync case AsyncData(:final value) when draft == null) {
      Future.microtask(() => draftNotifier.seedFromSaved(value.ownPrediction));
    }

    Future<void> save() async {
      final current = ref.read(matchPredictionDraftProvider(matchId));
      if (current == null) return;
      draftNotifier.markSaving(isSaving: true);
      try {
        final saved = await ref
            .read(matchDetailsViewModelProvider(matchId).notifier)
            .savePrediction(current);
        if (saved) {
          draftNotifier.markSaved();
        }
      } on Object catch (error) {
        draftNotifier.markSaving(isSaving: false);
        if (context.mounted) {
          TopNotice.show(context, describeErrorForUser(error, l10n));
        }
      }
    }

    final match = detailsAsync.value?.match;
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: MatchDetailsWorld(mode: _worldModeFor(match?.status)),
          ),
          PullToRefresh(
            onRefresh: () async {
              ref.invalidate(matchDetailsViewModelProvider(matchId));
              await ref.read(matchDetailsViewModelProvider(matchId).future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.large,
                math.max(padding.top + MatchSpacing.small, 44),
                MatchSpacing.large,
                math.max(padding.bottom + 14, 132),
              ),
              children: [
                const MatchDetailsHeader(),
                // The league card and the hero start under the floodlight lamps; nothing covers a
                // lamp (PO, 2026-11-29).
                const SizedBox(height: MatchSpacing.huge + MatchSpacing.medium),
                if (match != null) ...[
                  MatchLeagueCard(match: match),
                  const SizedBox(height: MatchSpacing.large),
                ],
                switch (detailsAsync) {
                  AsyncData(:final value) => MatchDetailsSectionsList(
                    details: value,
                    phase: findPredictionPhase(
                      value.match,
                      ref.watch(homeClockProvider)(),
                    ),
                    draft: draft,
                    onChangeGoals: draftNotifier.changeGoals,
                    onToggleDouble: draftNotifier.toggleDouble,
                    onPickManOfTheMatch: draftNotifier.pickManOfTheMatch,
                    onSave: () => unawaited(save()),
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
        ],
      ),
    );
  }

  static MatchDetailsWorldMode _worldModeFor(HubMatchStatus? status) =>
      switch (status) {
        HubMatchStatus.live => MatchDetailsWorldMode.live,
        HubMatchStatus.finished => MatchDetailsWorldMode.finished,
        _ => MatchDetailsWorldMode.beforeKickoff,
      };
}
