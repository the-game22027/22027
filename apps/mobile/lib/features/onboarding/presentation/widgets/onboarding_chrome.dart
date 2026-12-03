import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Shared frame of the three onboarding screens (`OnboardBattle`, `OnboardPredict`,
/// `OnboardLeague`): `step / 3` + skip button at the top, interactive stage and copy in the
/// middle, pager dots + primary accent button at the bottom.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    required this.stepIndex,
    required this.skipLabel,
    required this.primaryLabel,
    required this.onSkip,
    required this.onPrimary,
    required this.worldBuilder,
    required this.stage,
    required this.copySection,
    super.key,
  });

  /// `0` for step 1, `1` for step 2, `2` for step 3.
  final int stepIndex;
  final String skipLabel;
  final String primaryLabel;
  final VoidCallback onSkip;
  final VoidCallback onPrimary;
  final Widget Function(Widget child) worldBuilder;
  final Widget stage;
  final Widget copySection;

  @override
  Widget build(BuildContext context) {
    final topInset = math.max(
      MediaQuery.paddingOf(context).top + MatchSpacing.small,
      52.0,
    );
    return Scaffold(
      body: worldBuilder(
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.extraLarge,
              topInset,
              MatchSpacing.extraLarge,
              MatchSpacing.bottomSafeGap,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    constraints.maxHeight -
                    topInset -
                    MatchSpacing.bottomSafeGap,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${stepIndex + 1} / 3',
                          textDirection: TextDirection.ltr,
                          style: context.matchText.digits.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: NightMatchColors.muted,
                          ),
                        ),
                        TextButton(
                          key: const Key('onboarding-skip'),
                          onPressed: onSkip,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, MatchSizes.touchTarget),
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: MatchSpacing.medium,
                            ),
                            foregroundColor: NightMatchColors.muted,
                          ),
                          child: Text(
                            skipLabel,
                            style: context.matchText.label.copyWith(
                              fontWeight: FontWeight.w500,
                              color: NightMatchColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: MatchSpacing.large),
                    stage,
                    const Spacer(),
                    const SizedBox(height: MatchSpacing.extraLarge),
                    copySection,
                    const SizedBox(height: MatchSpacing.extraLarge),
                    _PagerDots(activeIndex: stepIndex),
                    const SizedBox(height: 22),
                    AccentButton(label: primaryLabel, onPressed: onPrimary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PagerDots extends StatelessWidget {
  const _PagerDots({required this.activeIndex});

  final int activeIndex;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < 3; index++) ...[
          if (index > 0) const SizedBox(width: 6),
          Container(
            width: index == activeIndex ? 22 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: index == activeIndex
                  ? NightMatchColors.accent
                  : NightMatchColors.track,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ],
    ),
  );
}
