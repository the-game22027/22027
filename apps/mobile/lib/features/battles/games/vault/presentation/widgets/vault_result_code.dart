import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/staggered_pop.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The vault's code, its digits popping in one after another (games UX pass §12.1).
class VaultResultCode extends StatelessWidget {
  const VaultResultCode({
    required this.code,
    required this.accent,
    required this.isAnimated,
    super.key,
  });

  final List<int> code;
  final Color accent;
  final bool isAnimated;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < code.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Flexible(
          child: StaggeredPop(
            order: i + 2,
            step: const Duration(milliseconds: 140),
            isAnimated: isAnimated,
            child: Container(
              constraints: const BoxConstraints(minWidth: 56, minHeight: 68),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: NightMatchColors.raisedHigh,
                borderRadius: BorderRadius.circular(MatchRadius.medium),
                border: Border.all(color: accent, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.3),
                    blurRadius: 18,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${code[i]}',
                  textDirection: TextDirection.ltr,
                  style: context.matchText.digits.copyWith(
                    fontSize: 36,
                    color: accent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

/// Every question with its answer, the rows coming in after the code.
class VaultResultAnswers extends StatelessWidget {
  const VaultResultAnswers({
    required this.code,
    required this.questions,
    required this.isAnimated,
    super.key,
  });

  final List<int> code;
  final List<String> questions;
  final bool isAnimated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SolidCard(
      radius: MatchRadius.large,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium + 2,
        vertical: MatchSpacing.small,
      ),
      child: Column(
        children: [
          for (var i = 0; i < code.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: NightMatchColors.faintLine,
              ),
            StaggeredPop(
              order: code.length + 2 + i,
              step: const Duration(milliseconds: 90),
              fromScale: 0.96,
              isAnimated: isAnimated,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        i < questions.length
                            ? questions[i]
                            : l10n.vaultQuestionNumber(i + 1),
                        style: context.matchText.body.copyWith(
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: MatchSpacing.medium),
                    Container(
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: NightMatchColors.raised,
                        borderRadius: BorderRadius.circular(MatchRadius.small),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${code[i]}',
                        textDirection: TextDirection.ltr,
                        style: context.matchText.digits.copyWith(
                          fontSize: 20,
                          color: NightMatchColors.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
