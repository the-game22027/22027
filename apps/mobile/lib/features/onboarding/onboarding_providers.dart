/// The onboarding composition root: device persistence for first-launch completion.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/features/onboarding/data/repositories/preferences_onboarding_repository.dart';
import 'package:the_game/features/onboarding/domain/repositories/onboarding_repository.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) =>
      PreferencesOnboardingRepository(ref.watch(sharedPreferencesProvider)),
);
