import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Unified segmented pill control across the app: dark card track with a subtle hairline border
/// and a smooth sliding accent thumb. Supports optional per-option widget keys.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.optionKeyBuilder,
    super.key,
  });

  /// Each option's value and its label, in reading order.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final Key Function(T value)? optionKeyBuilder;

  static const _height = 44.0;
  static const _thumbInset = 4.0;
  static const _slide = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final count = options.length;
    final rawIndex = options.indexWhere((option) => option.$1 == selected);
    final index = rawIndex < 0 ? 0 : rawIndex;
    final x = count < 2 ? 0.0 : -1 + 2 * index / (count - 1);

    return Container(
      height: _height,
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.pill),
        border: Border.all(color: NightMatchColors.faintLine),
      ),
      child: Stack(
        children: [
          if (count > 0)
            Padding(
              padding: const EdgeInsets.all(_thumbInset),
              child: AnimatedAlign(
                duration: _slide,
                curve: Curves.easeOutCubic,
                alignment: AlignmentDirectional(x, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: NightMatchColors.accent,
                      borderRadius: BorderRadius.circular(MatchRadius.pill),
                    ),
                  ),
                ),
              ),
            ),
          Row(
            children: [
              for (final (value, label) in options)
                Expanded(
                  child: Semantics(
                    selected: value == selected,
                    button: true,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        key: optionKeyBuilder?.call(value),
                        onTap: () {
                          if (value != selected) {
                            unawaited(HapticFeedback.selectionClick());
                          }
                          onSelected(value);
                        },
                        borderRadius: BorderRadius.circular(MatchRadius.pill),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: _slide,
                            style: context.matchText.label.copyWith(
                              fontSize: 13.5,
                              fontWeight: value == selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: value == selected
                                  ? NightMatchColors.onAccent
                                  : NightMatchColors.muted,
                            ),
                            child: Text(label, maxLines: 1),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
