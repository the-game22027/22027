import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';

/// A button of the bottom panel (artboard `ForgedPlay`): «سيبه نضيف» and «العدسة» are dashed,
/// once a match, and go grey when used; «الكارت نضيف» is solid green.
class ForgedToolButton extends StatelessWidget {
  const ForgedToolButton({
    required this.label,
    required this.color,
    required this.edge,
    required this.onPressed,
    super.key,
    this.isDashed = true,
  });

  final String label;
  final Color color;
  final Color edge;
  final bool isDashed;

  /// Null when the tool is used or the phase is over.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    final content = Container(
      constraints: const BoxConstraints(minHeight: 48),
      alignment: Alignment.center,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: context.matchText.button.copyWith(fontSize: 14, color: color),
      ),
    );
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: CustomPaint(
        foregroundPainter: isDashed ? _DashedEdgePainter(edge) : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: NightMatchColors.raised,
            borderRadius: radius,
            border: isDashed ? null : Border.all(color: edge),
          ),
          child: PressableSurface(
            onTap: onPressed,
            borderRadius: radius,
            child: content,
          ),
        ),
      ),
    );
  }
}

/// CSS `border: 1.5px dashed` around a 14-radius box.
class _DashedEdgePainter extends CustomPainter {
  const _DashedEdgePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(.75),
      const Radius.circular(14),
    );
    paintDashedPath(
      canvas,
      Path()..addRRect(edge),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color,
      on: 5,
      off: 4,
    );
  }

  @override
  bool shouldRepaint(_DashedEdgePainter oldDelegate) =>
      oldDelegate.color != color;
}
