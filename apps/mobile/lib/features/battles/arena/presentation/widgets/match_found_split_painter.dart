import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';

/// The two tinted halves of the face-off, meeting on a slanted seam.
///
/// [isRightToLeft] puts [startColor] on the start side (the right in Arabic).
class MatchFoundSplitPainter extends CustomPainter {
  const MatchFoundSplitPainter({
    required this.startColor,
    required this.endColor,
    required this.isRightToLeft,
  });

  final Color startColor;
  final Color endColor;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final lean = size.height * 0.22;
    final mid = size.width / 2;
    final left = Path()
      ..moveTo(0, 0)
      ..lineTo(mid + lean, 0)
      ..lineTo(mid - lean, size.height)
      ..lineTo(0, size.height)
      ..close();
    final right = Path()
      ..moveTo(size.width, 0)
      ..lineTo(mid + lean, 0)
      ..lineTo(mid - lean, size.height)
      ..lineTo(size.width, size.height)
      ..close();
    canvas
      ..drawPath(isRightToLeft ? right : left, Paint()..color = startColor)
      ..drawPath(isRightToLeft ? left : right, Paint()..color = endColor);
  }

  @override
  bool shouldRepaint(MatchFoundSplitPainter oldDelegate) =>
      oldDelegate.startColor != startColor ||
      oldDelegate.endColor != endColor ||
      oldDelegate.isRightToLeft != isRightToLeft;
}

/// A panel tint: the side's colour laid over the raised night, still dark enough to read.
Color matchFoundPanelColor(Color sideColor) =>
    Color.alphaBlend(sideColor.withValues(alpha: 0.3), NightMatchColors.raised);
