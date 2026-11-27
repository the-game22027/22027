import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Raised Night match OAuth button with a circular monogram badge (`SignIn.dc.html`, DEC-26).
class OAuthProviderButton extends StatelessWidget {
  const OAuthProviderButton({
    required this.badgeText,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.isBusy = false,
    super.key,
  });

  final String badgeText;
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isBusy;
    final background = isPrimary && (isEnabled || isBusy)
        ? NightMatchColors.ink
        : NightMatchColors.raised;
    final foreground = isPrimary && (isEnabled || isBusy)
        ? NightMatchColors.pitchNight
        : (isEnabled || isBusy ? NightMatchColors.ink : NightMatchColors.muted);
    final badgeBackground = isPrimary && (isEnabled || isBusy)
        ? NightMatchColors.pitchNight
        : foreground;
    final badgeForeground = isPrimary && (isEnabled || isBusy)
        ? NightMatchColors.ink
        : NightMatchColors.pitchNight;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      side: BorderSide(
        color: isPrimary && (isEnabled || isBusy)
            ? Colors.transparent
            : NightMatchColors.line,
      ),
    );
    return SizedBox(
      height: MatchSizes.buttonHeight,
      width: double.infinity,
      child: Material(
        color: background,
        shape: shape,
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          customBorder: shape,
          child: Center(
            child: isBusy
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: foreground,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: badgeBackground,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(
                          dimension: 22,
                          child: Center(
                            child: Text(
                              badgeText,
                              style: context.matchText.caption.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                height: 1,
                                color: badgeForeground,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: MatchSpacing.small),
                      Text(
                        label,
                        style: context.matchText.button.copyWith(
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
