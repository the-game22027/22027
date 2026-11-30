import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// "Done, hand in": the quiet button under the field (artboard `ExclusiveWrite`). Handing in
/// cannot be undone; once it is, the button is off.
class ExclusiveLockButton extends StatelessWidget {
  const ExclusiveLockButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final Future<void> Function()? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: FilledButton(
      onPressed: onPressed == null ? null : () => onPressed!(),
      style: FilledButton.styleFrom(
        backgroundColor: NightMatchColors.raisedHigh,
        foregroundColor: NightMatchColors.ink,
        disabledBackgroundColor: NightMatchColors.raisedHigh,
        disabledForegroundColor: NightMatchColors.muted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MatchRadius.medium),
        ),
      ),
      child: Text(label, style: context.matchText.label),
    ),
  );
}
