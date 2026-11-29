import 'package:shared_preferences/shared_preferences.dart';

import 'package:the_game/features/onboarding/domain/repositories/onboarding_repository.dart';

/// [OnboardingRepository] backed by `SharedPreferences`.
class PreferencesOnboardingRepository implements OnboardingRepository {
  const PreferencesOnboardingRepository(this._preferences);

  static const _completedKey = 'onboarding_completed';

  final SharedPreferences _preferences;

  @override
  bool hasCompletedOnboarding() => _preferences.getBool(_completedKey) ?? false;

  @override
  Future<void> markOnboardingCompleted() async {
    await _preferences.setBool(_completedKey, true);
  }
}
