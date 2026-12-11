import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The question's words and grey bars for the steps still hidden, as one `Text.rich` with a span
/// per word. Only each word's colour (its opacity) changes as it fades in, so Arabic letters
/// keep their shape and the lines never re-break while the text flows.
class BuzzerQuestionText extends StatelessWidget {
  const BuzzerQuestionText({
    required this.words,
    required this.hiddenSteps,
    this.fadingBars = const [],
    super.key,
  });

  /// Every revealed word in order, with how much of it shows (0–1).
  final List<(String, double)> words;

  /// The steps not revealed yet (0-based), one grey bar each.
  final List<int> hiddenSteps;

  /// The bars of clues whose words are fading in, by clue (0-based), with how much of each bar
  /// is left. They sit after the hidden bars, so fading never opens a gap after the text.
  final List<(int, double)> fadingBars;

  static const _barWidths = [96.0, 80.0, 64.0, 72.0, 88.0, 84.0];

  @override
  Widget build(BuildContext context) {
    final style = context.matchText.title.copyWith(fontSize: 24, height: 1.55);
    final ink = style.color ?? NightMatchColors.ink;
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final (index, (word, opacity)) in words.indexed)
            TextSpan(
              text: index == 0 ? word : ' $word',
              style: TextStyle(color: ink.withValues(alpha: opacity)),
            ),
          for (final step in hiddenSteps) _buildBar(step, 1),
          for (final (clue, opacity) in fadingBars) _buildBar(clue, opacity),
        ],
      ),
    );
  }

  WidgetSpan _buildBar(int step, double opacity) => WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: Padding(
      padding: const EdgeInsetsDirectional.only(start: 8, top: 4, bottom: 4),
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: _barWidths[step % _barWidths.length],
          height: 22,
          decoration: BoxDecoration(
            color: NightMatchColors.raised,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
    ),
  );
}
