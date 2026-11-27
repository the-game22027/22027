import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/onboarding/domain/models/onboarding_models.dart';
import 'package:the_game/features/onboarding/onboarding_providers.dart';

/// Interactive demo state across the three onboarding screens (`OnboardBattle`, `OnboardPredict`,
/// `OnboardLeague`) and marking onboarding done when the player skips or finishes.
class OnboardingViewModel extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void updateAnswer(String value) {
    state = state.copyWith(
      answerText: value,
      verdict: OnboardingAnswerVerdict.idle,
    );
  }

  void submitAnswer(String submittedText) {
    final verdict = isAcceptedSeedorfAnswer(submittedText)
        ? OnboardingAnswerVerdict.right
        : OnboardingAnswerVerdict.wrong;
    state = state.copyWith(answerText: submittedText, verdict: verdict);
  }

  void adjustHomeGoals(int delta) => _adjustScore(isHome: true, delta: delta);

  void adjustAwayGoals(int delta) => _adjustScore(isHome: false, delta: delta);

  void selectPeriod(OnboardingDemoPeriod period) {
    state = state.copyWith(selectedPeriod: period);
  }

  Future<void> completeOnboarding() =>
      ref.read(onboardingRepositoryProvider).markOnboardingCompleted();

  void _adjustScore({required bool isHome, required int delta}) {
    final currentHome = state.homeGoals;
    final currentAway = state.awayGoals;
    if (isHome) {
      final nextHome = ((currentHome ?? 0) + delta).clamp(0, 20);
      state = state.copyWith(homeGoals: nextHome, awayGoals: currentAway ?? 0);
    } else {
      final nextAway = ((currentAway ?? 0) + delta).clamp(0, 20);
      state = state.copyWith(homeGoals: currentHome ?? 0, awayGoals: nextAway);
    }
  }
}

final onboardingViewModelProvider =
    NotifierProvider.autoDispose<OnboardingViewModel, OnboardingState>(
      OnboardingViewModel.new,
    );
