import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/onboarding/presentation/view_models/onboarding_view_model.dart';
import 'package:the_game/features/onboarding/presentation/widgets/onboard_league_stage.dart';
import 'package:the_game/features/onboarding/presentation/widgets/onboarding_chrome.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Onboarding screen 3 of 3 (artboard `OnboardLeague`): private leagues and monthly prize.
class OnboardLeagueScreen extends ConsumerWidget {
  const OnboardLeagueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingViewModelProvider);
    final viewModel = ref.read(onboardingViewModelProvider.notifier);

    void finishOnboarding() {
      unawaited(viewModel.completeOnboarding());
      context.go(AppRoutes.signIn);
    }

    return OnboardingScaffold(
      stepIndex: 2,
      skipLabel: l10n.onboardingSkipButton,
      primaryLabel: l10n.onboardingStartButton,
      onSkip: finishOnboarding,
      onPrimary: finishOnboarding,
      worldBuilder: (child) => PitchWorld(
        child: Stack(
          fit: StackFit.expand,
          children: [
            PositionedDirectional(
              top: 60,
              start: -60,
              end: -60,
              height: 420,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        NightMatchColors.accent.withValues(alpha: 0.16),
                        NightMatchColors.accent.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
      stage: OnboardLeagueStage(
        selectedPeriod: state.selectedPeriod,
        onPeriodSelected: viewModel.selectPeriod,
      ),
      copySection: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.onboardingLeagueTitle,
            style: context.matchText.headline.copyWith(fontSize: 42),
          ),
          const SizedBox(height: MatchSpacing.medium),
          Text(
            l10n.onboardingLeagueBody,
            style: context.matchText.body.copyWith(
              color: NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
