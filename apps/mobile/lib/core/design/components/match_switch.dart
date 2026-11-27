import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';

/// An on/off switch (artboard `Settings`): green when on. Wrap it in a row whose label says what it
/// turns on; [semanticLabel] repeats that label for screen readers.
class MatchSwitch extends StatelessWidget {
  const MatchSwitch({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    label: semanticLabel,
    child: GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? NightMatchColors.right : NightMatchColors.track,
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 160),
          alignment: value
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.ink,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(dimension: 22),
          ),
        ),
      ),
    ),
  );
}
