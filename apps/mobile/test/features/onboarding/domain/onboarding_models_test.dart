import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:the_game/features/onboarding/data/repositories/preferences_onboarding_repository.dart';
import 'package:the_game/features/onboarding/domain/models/onboarding_models.dart';

void main() {
  test('judges Seedorf in Arabic and English with typo tolerance', () {
    for (final accepted in [
      'سيدورف',
      'كلارنس سيدورف',
      'سيدروف',
      'سيدورڤ',
      'Seedorf',
      'clarence seedorf',
    ]) {
      expect(isAcceptedSeedorfAnswer(accepted), isTrue, reason: accepted);
    }
    for (final rejected in ['', '   ', 'زيدان', 'Zidane']) {
      expect(isAcceptedSeedorfAnswer(rejected), isFalse, reason: rejected);
    }
  });

  test('stores onboarding completion in SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = PreferencesOnboardingRepository(preferences);

    expect(repository.hasCompletedOnboarding(), isFalse);
    await repository.markOnboardingCompleted();
    expect(repository.hasCompletedOnboarding(), isTrue);
  });
}
