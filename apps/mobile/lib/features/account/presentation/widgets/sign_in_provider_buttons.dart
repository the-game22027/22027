import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Light pill button for Sign in with Apple (`SignIn.dc.html`).
class AppleSignInButton extends StatelessWidget {
  const AppleSignInButton({
    required this.label,
    required this.onPressed,
    this.isBusy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isBusy;
    final background = isEnabled || isBusy
        ? NightMatchColors.ink
        : NightMatchColors.raised;
    final foreground = isEnabled || isBusy
        ? NightMatchColors.pitchNight
        : NightMatchColors.muted;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.medium),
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
                      Icon(Icons.apple, size: 22, color: foreground),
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

/// Raised dark button with a circular G badge for Google sign-in (`SignIn.dc.html`).
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    required this.label,
    required this.onPressed,
    this.isBusy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isBusy;
    final foreground = isEnabled || isBusy
        ? NightMatchColors.ink
        : NightMatchColors.muted;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      side: const BorderSide(color: NightMatchColors.line),
    );
    return SizedBox(
      height: MatchSizes.buttonHeight,
      width: double.infinity,
      child: Material(
        color: NightMatchColors.raised,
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
                          color: foreground,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(
                          dimension: 22,
                          child: Center(
                            child: Text(
                              'G',
                              style: context.matchText.caption.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                height: 1,
                                color: NightMatchColors.pitchNight,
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
