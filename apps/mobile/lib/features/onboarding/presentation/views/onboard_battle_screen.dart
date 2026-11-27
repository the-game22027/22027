import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/onboarding/domain/models/onboarding_models.dart';
import 'package:the_game/features/onboarding/onboarding_routes.dart';
import 'package:the_game/features/onboarding/presentation/view_models/onboarding_view_model.dart';
import 'package:the_game/features/onboarding/presentation/widgets/onboard_battle_stage.dart';
import 'package:the_game/features/onboarding/presentation/widgets/onboarding_chrome.dart';
import 'package:the_game/features/onboarding/presentation/widgets/onboarding_studio_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Onboarding screen 1 of 3 (artboard `OnboardBattle`): live typed-answer trivia demo.
class OnboardBattleScreen extends ConsumerStatefulWidget {
  const OnboardBattleScreen({super.key});

  @override
  ConsumerState<OnboardBattleScreen> createState() =>
      _OnboardBattleScreenState();
}

class _OnboardBattleScreenState extends ConsumerState<OnboardBattleScreen> {
  late final TextEditingController _controller;
  bool _didInitDefaultText = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitDefaultText) return;
    _didInitDefaultText = true;
    final savedText = ref.read(onboardingViewModelProvider).answerText;
    _controller.text =
        savedText ?? AppLocalizations.of(context).onboardingBattleDefaultAnswer;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingViewModelProvider);
    final viewModel = ref.read(onboardingViewModelProvider.notifier);
    final studioMode = switch (state.verdict) {
      OnboardingAnswerVerdict.right => OnboardingStudioMode.win,
      OnboardingAnswerVerdict.wrong => OnboardingStudioMode.wrong,
      OnboardingAnswerVerdict.idle => OnboardingStudioMode.buzz,
    };
    final games = [
      l10n.onboardingBattleGameBuzzer,
      l10n.onboardingBattleGameVault,
      l10n.onboardingBattleGameGrid,
      l10n.onboardingBattleGameMines,
      l10n.onboardingBattleGameAuction,
      l10n.onboardingBattleGameLineup,
      l10n.onboardingBattleGameMore,
    ];
    return OnboardingScaffold(
      stepIndex: 0,
      skipLabel: l10n.onboardingSkipButton,
      primaryLabel: l10n.onboardingNextButton,
      onSkip: () {
        unawaited(viewModel.completeOnboarding());
        context.go(AppRoutes.signIn);
      },
      onPrimary: () => context.push(OnboardingPaths.predict),
      worldBuilder: (child) =>
          OnboardingStudioWorld(mode: studioMode, child: child),
      stage: OnboardBattleStage(
        controller: _controller,
        verdict: state.verdict,
        onChanged: viewModel.updateAnswer,
        onSubmit: () => viewModel.submitAnswer(_controller.text),
      ),
      copySection: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.onboardingBattleTitle,
            style: context.matchText.headline.copyWith(fontSize: 42),
          ),
          const SizedBox(height: MatchSpacing.medium),
          Text(
            l10n.onboardingBattleBody,
            style: context.matchText.body.copyWith(
              color: NightMatchColors.muted,
            ),
          ),
          const SizedBox(height: MatchSpacing.large),
          Wrap(
            spacing: MatchSpacing.small,
            runSpacing: MatchSpacing.small,
            children: [
              for (final game in games)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: NightMatchColors.raised,
                    borderRadius: BorderRadius.circular(MatchRadius.pill),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: MatchSpacing.medium,
                      vertical: 6,
                    ),
                    child: Text(
                      game,
                      style: context.matchText.label.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
