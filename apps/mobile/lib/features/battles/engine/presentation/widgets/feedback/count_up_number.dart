import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// A number the server sent that counts up from 0 when it first shows (`+16` after a right
/// answer), with [prefix] before it, left to right in both languages. Digits keep one width, so
/// the number does not wobble while it counts. Under reduced motion, or with [isAnimated] false
/// (a moment already shown), it shows [value] at once.
class CountUpNumber extends StatelessWidget {
  const CountUpNumber({
    required this.value,
    required this.style,
    this.prefix = '',
    this.duration = const Duration(milliseconds: 600),
    this.isAnimated = true,
    super.key,
  });

  final int value;
  final TextStyle style;
  final String prefix;
  final Duration duration;
  final bool isAnimated;

  @override
  Widget build(BuildContext context) {
    final shouldCount = isAnimated && !isReducedMotionOn(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: shouldCount ? 0 : value.toDouble(),
        end: value.toDouble(),
      ),
      duration: shouldCount ? duration : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (context, shown, _) => Text(
        '$prefix${shown.round()}',
        textDirection: TextDirection.ltr,
        style: style.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
