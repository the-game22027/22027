/// Remembers on the device whether the first-launch onboarding tour was finished or skipped.
abstract interface class OnboardingRepository {
  bool hasCompletedOnboarding();

  Future<void> markOnboardingCompleted();
}
