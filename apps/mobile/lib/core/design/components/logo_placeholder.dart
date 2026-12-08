import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The spot kept for the logo until the app has one (`SignIn.dc.html`): a dashed accent square.
class LogoPlaceholder extends StatelessWidget {
  const LogoPlaceholder({required this.size, required this.label, super.key});

  final double size;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _DashedSquarePainter(radius: size * 0.28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIcon(
            AppIcons.shield,
            size: size * 0.33,
            color: NightMatchColors.accent,
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(label, style: context.matchText.caption.copyWith(fontSize: 11)),
        ],
      ),
    ),
  );
}

class _DashedSquarePainter extends CustomPainter {
  const _DashedSquarePainter({required this.radius});

  final double radius;

  static const _dash = 6.0;
  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1),
      Radius.circular(radius),
    );
    canvas.drawRRect(shape, Paint()..color = NightMatchColors.card);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = NightMatchColors.accent.withValues(alpha: 0.6);
    for (final metric in (Path()..addRRect(shape)).computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        canvas.drawPath(metric.extractPath(at, at + _dash), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedSquarePainter old) => old.radius != radius;
}
