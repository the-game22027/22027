import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The one main action of a screen: accent, full width of its parent (artboards: every
/// "العب دلوقتي", "يلا", "ابدأ الماتش"). A null [onPressed] shows it unavailable.
class AccentButton extends StatelessWidget {
  const AccentButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isBusy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppIcons? icon;

  /// Shows a spinner instead of the label while the server answers.
  final bool isBusy;

  @override
  Widget build(BuildContext context) => _MatchButton(
    look: _ButtonLook.accent,
    label: label,
    onPressed: onPressed,
    icon: icon,
    isBusy: isBusy,
  );
}

/// A second choice next to or under the main one ("أوضة صحاب", "ادخل بكود").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isBusy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppIcons? icon;
  final bool isBusy;

  @override
  Widget build(BuildContext context) => _MatchButton(
    look: _ButtonLook.secondary,
    label: label,
    onPressed: onPressed,
    icon: icon,
    isBusy: isBusy,
  );
}

/// An action that loses something: leave a room or a league, block, delete.
class DangerButton extends StatelessWidget {
  const DangerButton({
    required this.label,
    required this.onPressed,
    this.isBusy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) => _MatchButton(
    look: _ButtonLook.danger,
    label: label,
    onPressed: onPressed,
    isBusy: isBusy,
  );
}

enum _ButtonLook { accent, secondary, danger }

class _MatchButton extends StatelessWidget {
  const _MatchButton({
    required this.look,
    required this.label,
    required this.onPressed,
    required this.isBusy,
    this.icon,
  });

  final _ButtonLook look;
  final String label;
  final VoidCallback? onPressed;
  final AppIcons? icon;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isBusy;
    final (background, foreground, edge) = switch (look) {
      _ButtonLook.accent when !isEnabled && !isBusy => (
        NightMatchColors.raised,
        NightMatchColors.muted,
        Colors.transparent,
      ),
      _ButtonLook.accent => (
        NightMatchColors.accent,
        NightMatchColors.onAccent,
        Colors.transparent,
      ),
      _ButtonLook.secondary => (
        NightMatchColors.raised,
        isEnabled || isBusy ? NightMatchColors.ink : NightMatchColors.muted,
        NightMatchColors.line,
      ),
      _ButtonLook.danger => (
        Colors.transparent,
        NightMatchColors.wrong,
        NightMatchColors.wrong.withValues(alpha: 0.5),
      ),
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      side: BorderSide(color: edge),
    );
    final showAccentGlow = look == _ButtonLook.accent && (isEnabled || isBusy);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        boxShadow: showAccentGlow
            ? [
                BoxShadow(
                  color: NightMatchColors.accent.withValues(alpha: 0.24),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: SizedBox(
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
                        if (icon != null) ...[
                          AppIcon(icon!, size: 18, color: foreground),
                          const SizedBox(width: MatchSpacing.small),
                        ],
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
      ),
    );
  }
}
