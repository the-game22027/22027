import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One choice out of a few, as accent-on-dark pill tabs (صحابي / الدوريات, الأسبوع / الشهر …).
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Each option's value and its label, in reading order.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.tiny),
      child: Row(
        children: [
          for (final (value, label) in options)
            Expanded(
              child: _Tab(
                label: label,
                isSelected: value == selected,
                onTap: () => onSelected(value),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    button: true,
    child: Material(
      color: isSelected ? NightMatchColors.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchRadius.pill),
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              label,
              style: context.matchText.label.copyWith(
                fontSize: 13,
                color: isSelected
                    ? NightMatchColors.onAccent
                    : NightMatchColors.muted,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
