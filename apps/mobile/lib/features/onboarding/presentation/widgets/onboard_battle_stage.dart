import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/onboarding/domain/models/onboarding_models.dart';
import 'package:the_game/features/onboarding/presentation/widgets/onboard_battle_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Interactive Buzzer demo stage on `OnboardBattle`: score strip, revealed clues with hidden
/// bars, typed answer box, and instant verdict.
class OnboardBattleStage extends StatelessWidget {
  const OnboardBattleStage({
    required this.controller,
    required this.verdict,
    required this.onChanged,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController controller;
  final OnboardingAnswerVerdict verdict;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (edgeColor, verdictText, verdictColor) = switch (verdict) {
      OnboardingAnswerVerdict.right => (
        NightMatchColors.right,
        l10n.onboardingBattleVerdictRight,
        NightMatchColors.right,
      ),
      OnboardingAnswerVerdict.wrong => (
        NightMatchColors.wrong,
        l10n.onboardingBattleVerdictWrong,
        NightMatchColors.wrong,
      ),
      OnboardingAnswerVerdict.idle => (
        NightMatchColors.accent,
        l10n.onboardingBattleVerdictIdle,
        NightMatchColors.muted,
      ),
    };
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      borderSide: BorderSide(color: edgeColor, width: 1.5),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardMiniBattleBar(
          youLabel: l10n.onboardingYouLabel,
          roundLabel: l10n.onboardingBattleRoundLabel,
          rivalLabel: l10n.onboardingBattleRivalName,
        ),
        const SizedBox(height: MatchSpacing.medium),
        SolidCard(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.onboardingBattlePrompt,
                style: context.matchText.caption.copyWith(fontSize: 13),
              ),
              const SizedBox(height: MatchSpacing.medium),
              Wrap(
                spacing: 10,
                runSpacing: MatchSpacing.small,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.onboardingBattleClue1,
                    style: context.matchText.title.copyWith(
                      fontSize: 22,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    l10n.onboardingBattleClue2,
                    style: context.matchText.title.copyWith(
                      fontSize: 22,
                      height: 1.4,
                    ),
                  ),
                  const HiddenClueBar(width: 84),
                  const HiddenClueBar(width: 120),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.large),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: MatchSizes.buttonHeight,
                child: TextField(
                  key: const Key('onboarding-answer-input'),
                  controller: controller,
                  onChanged: onChanged,
                  onSubmitted: (_) => onSubmit(),
                  style: context.matchText.label.copyWith(fontSize: 18),
                  decoration: InputDecoration(
                    hintText: l10n.onboardingBattleAnswerPlaceholder,
                    labelText: l10n.onboardingBattleAnswerLabel,
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    filled: true,
                    fillColor: NightMatchColors.raised,
                    contentPadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: MatchSpacing.large,
                    ),
                    border: inputBorder,
                    enabledBorder: inputBorder,
                    focusedBorder: inputBorder,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox.square(
              dimension: MatchSizes.buttonHeight,
              child: Material(
                color: NightMatchColors.accent,
                borderRadius: BorderRadius.circular(MatchRadius.medium),
                child: InkWell(
                  key: const Key('onboarding-answer-submit'),
                  onTap: onSubmit,
                  borderRadius: BorderRadius.circular(MatchRadius.medium),
                  child: Semantics(
                    button: true,
                    label: l10n.onboardingBattleSubmitTooltip,
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 22,
                      color: NightMatchColors.onAccent,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: Text(
            verdictText,
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: verdictColor,
            ),
          ),
        ),
      ],
    );
  }
}
