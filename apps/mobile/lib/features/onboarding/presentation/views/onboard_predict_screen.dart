import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/onboarding/onboarding_routes.dart';
import 'package:the_game/features/onboarding/presentation/view_models/onboarding_view_model.dart';
import 'package:the_game/features/onboarding/presentation/widgets/match_card.dart';
import 'package:the_game/features/onboarding/presentation/widgets/onboarding_chrome.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Onboarding screen 2 of 3 (artboard `OnboardPredict`): interactive score prediction demo.
class OnboardPredictScreen extends ConsumerWidget {
  const OnboardPredictScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingViewModelProvider);
    final viewModel = ref.read(onboardingViewModelProvider.notifier);
    final isPredicted = state.hasPrediction;
    final homeTeam = l10n.onboardingPredictHomeTeam;
    final awayTeam = l10n.onboardingPredictAwayTeam;
    return OnboardingScaffold(
      stepIndex: 1,
      skipLabel: l10n.onboardingSkipButton,
      primaryLabel: l10n.onboardingNextButton,
      onSkip: () {
        unawaited(viewModel.completeOnboarding());
        context.go(AppRoutes.signIn);
      },
      onPrimary: () => context.push(OnboardingPaths.league),
      worldBuilder: (child) => PitchWorld(child: child),
      stage: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                top: -16,
                start: MatchSpacing.large,
                end: MatchSpacing.large,
                height: 200,
                child: Opacity(
                  opacity: 0.45,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: NightMatchColors.card,
                      borderRadius: BorderRadius.circular(MatchRadius.card),
                      border: Border.all(color: NightMatchColors.faintLine),
                    ),
                  ),
                ),
              ),
              MatchCard(
                state: isPredicted
                    ? MatchCardState.predicted
                    : MatchCardState.open,
                homeName: homeTeam,
                awayName: awayTeam,
                homeCode: 'RMA',
                awayCode: 'BAR',
                kickoffLabel: l10n.onboardingPredictKickoff,
                pillLabel: isPredicted
                    ? l10n.matchesCardPredictedPill
                    : l10n.matchesCardOpenPill,
                footerText: isPredicted
                    ? l10n.matchesCardPredictedFooter('05:32:10')
                    : l10n.matchesCardOpenFooter,
                homeScoreText: isPredicted ? '${state.homeGoals}' : '–',
                awayScoreText: isPredicted ? '${state.awayGoals}' : '–',
                versusLabel: l10n.matchesCardVersus,
                plusHomeTooltip: l10n.matchesCardIncrementGoals(homeTeam),
                minusHomeTooltip: l10n.matchesCardDecrementGoals(homeTeam),
                plusAwayTooltip: l10n.matchesCardIncrementGoals(awayTeam),
                minusAwayTooltip: l10n.matchesCardDecrementGoals(awayTeam),
                onIncrementHome: () => viewModel.adjustHomeGoals(1),
                onDecrementHome: () => viewModel.adjustHomeGoals(-1),
                onIncrementAway: () => viewModel.adjustAwayGoals(1),
                onDecrementAway: () => viewModel.adjustAwayGoals(-1),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.large),
          DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.raised,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: NightMatchColors.amber,
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  Flexible(
                    child: Text(
                      isPredicted
                          ? l10n.onboardingPredictHintSaved
                          : l10n.onboardingPredictHintOpen,
                      style: context.matchText.caption.copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      copySection: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.onboardingPredictTitle,
            style: context.matchText.headline.copyWith(fontSize: 42),
          ),
          const SizedBox(height: MatchSpacing.medium),
          Text(
            l10n.onboardingPredictBody1,
            style: context.matchText.body.copyWith(
              color: NightMatchColors.muted,
            ),
          ),
          const SizedBox(height: MatchSpacing.medium),
          Text(
            l10n.onboardingPredictBody2,
            style: context.matchText.body.copyWith(
              color: NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
