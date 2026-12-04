import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Groups several embedded [MatchCard] rows inside one shared card container, separated by a
/// horizontal [DottedDivider].
class MatchCardGroup extends StatelessWidget {
  const MatchCardGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.large),
      border: Border.all(color: NightMatchColors.line),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(MatchRadius.large - 1),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const DottedDivider(),
              children[i],
            ],
          ],
        ),
      ),
    ),
  );
}

/// Horizontal dotted line separating grouped items inside a single card.
class DottedDivider extends StatelessWidget {
  const DottedDivider({
    this.color,
    this.dotWidth = 3,
    this.dotGap = 4.5,
    this.thickness = 1.2,
    this.horizontalIndent = 0,
    super.key,
  });

  final Color? color;
  final double dotWidth;
  final double dotGap;
  final double thickness;
  final double horizontalIndent;

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        color ?? NightMatchColors.muted.withValues(alpha: 0.35);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalIndent),
      child: CustomPaint(
        size: Size(double.infinity, thickness),
        painter: _DottedLinePainter(
          color: effectiveColor,
          dotWidth: dotWidth,
          dotGap: dotGap,
          thickness: thickness,
        ),
      ),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  const _DottedLinePainter({
    required this.color,
    required this.dotWidth,
    required this.dotGap,
    required this.thickness,
  });

  final Color color;
  final double dotWidth;
  final double dotGap;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final usableWidth = size.width - thickness;
    final step = dotWidth + dotGap;
    if (usableWidth < dotWidth || step <= 0) return;

    final count = ((usableWidth + dotGap) / step).floor();
    if (count <= 0) return;

    final totalWidth = count * dotWidth + (count - 1) * dotGap;
    final startX = (size.width - totalWidth) / 2;
    final y = size.height / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < count; i++) {
      final x = startX + i * step;
      canvas.drawLine(Offset(x, y), Offset(x + dotWidth, y), paint);
    }
  }

  @override
  bool shouldRepaint(_DottedLinePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dotWidth != dotWidth ||
      oldDelegate.dotGap != dotGap ||
      oldDelegate.thickness != thickness;
}
