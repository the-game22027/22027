import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The big round buzzer and its line underneath. Grey and still when [onBuzz] is null.
class BuzzerButton extends StatelessWidget {
  const BuzzerButton({this.hint, this.onBuzz, super.key});

  final String? hint;
  final VoidCallback? onBuzz;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLive = onBuzz != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          enabled: isLive,
          label: l10n.battleBuzzerButtonLabel,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onBuzz,
            child: Container(
              width: 168,
              height: 168,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isLive
                    ? NightMatchColors.accent
                    : NightMatchColors.raised,
                border: isLive
                    ? null
                    : Border.all(color: NightMatchColors.line, width: 2),
                boxShadow: isLive
                    ? [
                        BoxShadow(
                          color: NightMatchColors.accent.withValues(
                            alpha: 0.14,
                          ),
                          spreadRadius: 10,
                        ),
                        BoxShadow(
                          color: NightMatchColors.accent.withValues(
                            alpha: 0.45,
                          ),
                          blurRadius: 40,
                        ),
                      ]
                    : null,
              ),
              child: Text(
                l10n.battleBuzzerButton,
                style: context.matchText.headline.copyWith(
                  fontSize: 40,
                  color: isLive
                      ? NightMatchColors.onAccent
                      : NightMatchColors.disabled,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (hint != null)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 40),
            child: Text(
              hint!,
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.muted,
                height: 1.6,
              ),
            ),
          ),
      ],
    );
  }
}

/// "لو جاوبت صح دلوقتي: 14": the server's value of a correct answer now.
class BuzzerWorthPill extends StatelessWidget {
  const BuzzerWorthPill({required this.points, super.key});

  final int points;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 6),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppLocalizations.of(context).battleBuzzerWorthNow,
          style: context.matchText.caption.copyWith(
            fontSize: 14,
            color: NightMatchColors.muted,
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        Text(
          '$points',
          style: context.matchText.digits.copyWith(
            fontSize: 20,
            color: NightMatchColors.accent,
          ),
        ),
      ],
    ),
  );
}
