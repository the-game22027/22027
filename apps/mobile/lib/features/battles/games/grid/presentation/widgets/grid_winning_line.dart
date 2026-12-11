import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// The line through the three winning cells, drawing itself from the first to the last (games UX
/// pass §11.1): a light line in a glow of the winner's colour. [from] and [to] are the outer cells' centres.
class GridWinningLine extends StatelessWidget {
  const GridWinningLine({
    required this.from,
    required this.to,
    required this.color,
    super.key,
  });

  final Offset from;
  final Offset to;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: findMotionDuration(context, const Duration(milliseconds: 480)),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) => CustomPaint(
        painter: _LinePainter(from, to, color, progress),
        size: Size.infinite,
      ),
    ),
  );
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.from, this.to, this.color, this.progress);

  final Offset from;
  final Offset to;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    // Past the outer cells' centres a little, so the line reads as crossing all three.
    final reach = (to - from) * 0.12;
    final start = from - reach;
    final end = Offset.lerp(start, to + reach, progress)!;
    canvas
      ..drawLine(
        start,
        end,
        Paint()
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawLine(
        start,
        end,
        Paint()
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          // Light, so it shows across cells already filled with the winner's colour.
          ..color = NightMatchColors.ink.withValues(alpha: 0.85),
      );
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.from != from ||
      oldDelegate.to != to;
}
