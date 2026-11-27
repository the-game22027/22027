import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_models.freezed.dart';

/// How the interactive battle demo on `OnboardBattle` judged the submitted answer.
enum OnboardingAnswerVerdict { idle, right, wrong }

/// Which sample period tab is selected on `OnboardLeague`.
enum OnboardingDemoPeriod { week, month, all }

@freezed
abstract class OnboardingState with _$OnboardingState {
  const OnboardingState._();

  const factory OnboardingState({
    /// `null` until the player edits the field (screens prefill the localized default).
    String? answerText,
    @Default(OnboardingAnswerVerdict.idle) OnboardingAnswerVerdict verdict,
    int? homeGoals,
    int? awayGoals,
    @Default(OnboardingDemoPeriod.month) OnboardingDemoPeriod selectedPeriod,
  }) = _OnboardingState;

  bool get hasPrediction => homeGoals != null && awayGoals != null;
}

const _acceptedSeedorfAnswers = ['سيدورف', 'سيدروف', 'سيدورڤ', 'seedorf'];

/// Judges the interactive Seedorf demo on `OnboardBattle` with the artboard's typo tolerance.
bool isAcceptedSeedorfAnswer(String rawAnswer) {
  final compact = rawAnswer.replaceAll(RegExp(r'\s+'), '').toLowerCase();
  if (compact.isEmpty) return false;
  return _acceptedSeedorfAnswers.any(compact.contains);
}
