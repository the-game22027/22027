import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One choice out of two to four, as a track with a thumb that slides to the chosen one (the
/// ranking's predictions / questions switch). The chosen label turns accent, the thumb is a lit
/// card, and a change buzzes lightly. A tap anywhere in a segment picks it.
class SlidingSegments<T> extends StatelessWidget {
  const SlidingSegments({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Each option's value and its label, in reading order.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  static const _height = 46.0;
  static const _thumbInset = 4.0;
  static const _slide = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final count = options.length;
    final index = options.indexWhere((option) => option.$1 == selected);
    // −1 is the start edge, 1 the end edge; the thumb takes 1 / count of the width.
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
                    color: NightMatchColors.raisedHigh,
                    borderRadius: BorderRadius.circular(MatchRadius.pill),
                    border: Border.all(
                      color: NightMatchColors.accent.withValues(alpha: 0.55),
                    ),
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
                    button: true,
                    selected: value == selected,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (value == selected) return;
                        unawaited(HapticFeedback.selectionClick());
                        onSelected(value);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: _slide,
                          style: context.matchText.label.copyWith(
                            fontSize: 14,
                            fontWeight: value == selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: value == selected
                                ? NightMatchColors.accent
                                : NightMatchColors.muted,
                          ),
                          child: Text(label),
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
