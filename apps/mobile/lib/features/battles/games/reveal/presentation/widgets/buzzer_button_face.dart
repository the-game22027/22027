import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_box.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The round face of the buzzer: glowing accent while it can be pressed, grey and still when not.
class BuzzerButtonFace extends StatelessWidget {
  const BuzzerButtonFace({
    required this.diameter,
    required this.isLive,
    required this.onTap,
    super.key,
  });

  final double diameter;
  final bool isLive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      enabled: isLive,
      label: l10n.battleBuzzerButtonLabel,
      excludeSemantics: true,
      child: PressableBox(
        onTap: isLive ? onTap : null,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isLive ? NightMatchColors.accent : NightMatchColors.raised,
          border: isLive
              ? null
              : Border.all(color: NightMatchColors.line, width: 2),
          boxShadow: isLive
              ? [
                  BoxShadow(
                    color: NightMatchColors.accent.withValues(alpha: 0.14),
                    spreadRadius: 10,
                  ),
                  BoxShadow(
                    color: NightMatchColors.accent.withValues(alpha: 0.45),
                    blurRadius: 40,
                  ),
                ]
              : null,
        ),
        width: diameter,
        height: diameter,
        alignment: Alignment.center,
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
    );
  }
}
