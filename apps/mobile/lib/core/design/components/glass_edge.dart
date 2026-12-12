import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';

/// A solid card whose border catches light at two corners, the top right and the bottom left,
/// and stays a plain faint line everywhere else: a touch of glass on a normal card (PO,
/// 2026-11-30). [edgeColor] lights the corners, the picked colour of a card for example.
///
/// [GlassEdge.frosted] is the same card made of frosted glass: what is behind it shows through,
/// blurred, under a translucent fill, with the same lit corners (the battle scoreboard).
class GlassEdge extends StatelessWidget {
  const GlassEdge({
    required this.child,
    required this.borderRadius,
    this.color = NightMatchColors.card,
    this.edgeColor = NightMatchColors.ink,
    super.key,
  }) : blurSigma = 0;

  const GlassEdge.frosted({
    required this.child,
    required this.borderRadius,
    this.color = NightMatchColors.glassCard,
    this.edgeColor = NightMatchColors.ink,
    this.blurSigma = 18,
    super.key,
  });

  /// How much what is behind frosted glass is blurred; 0 for the opaque card.
  final double blurSigma;

  /// An opaque fill: the lit border is painted behind it and shows only as the one pixel ring.
  final Color color;
  final Color edgeColor;
  final BorderRadius borderRadius;
  final Widget child;

  static const _edgeWidth = 0.5;

  @override
  Widget build(BuildContext context) =>
      blurSigma > 0 ? _buildFrosted() : _buildOpaque();

  Widget _buildFrosted() => ClipRRect(
    borderRadius: borderRadius,
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
      child: CustomPaint(
        foregroundPainter: _LitEdgePainter(
          borderRadius: borderRadius,
          edgeColor: edgeColor,
        ),
        child: ColoredBox(
          color: color,
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    ),
  );

  Widget _buildOpaque() => Stack(
    // The fill takes the card's own constraints, so a card stretched by its parent stays filled.
    fit: StackFit.passthrough,
    children: [
      Positioned.fill(child: _ring(color: NightMatchColors.faintLine)),
      Positioned.fill(child: _ring(gradient: _cornerLight(Alignment.topRight))),
      Positioned.fill(
        child: _ring(gradient: _cornerLight(Alignment.bottomLeft)),
      ),
      Padding(
        padding: const EdgeInsets.all(_edgeWidth),
        child: ClipRRect(
          borderRadius:
              borderRadius -
              const BorderRadius.all(Radius.circular(_edgeWidth)),
          // A transparent Material above the fill, so a ripple inside the card shows over it.
          child: ColoredBox(
            color: color,
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    ],
  );

  /// The card's shape painted behind the fill; only its outer pixel shows.
  Widget _ring({Color? color, Gradient? gradient}) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: borderRadius,
      color: color,
      gradient: gradient,
    ),
  );

  /// Light that fades out from one corner, over about the card's height whatever its width.
  Gradient _cornerLight(Alignment corner) => RadialGradient(
    center: corner,
    radius: 1.1,
    colors: [edgeColor.withValues(alpha: 0.7), edgeColor.withValues(alpha: 0)],
  );
}

/// The lit border of frosted glass, drawn over it: a translucent fill would show a ring painted
/// behind it.
class _LitEdgePainter extends CustomPainter {
  const _LitEdgePainter({required this.borderRadius, required this.edgeColor});

  final BorderRadius borderRadius;
  final Color edgeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final edge = borderRadius.toRRect(rect).deflate(GlassEdge._edgeWidth / 2);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(edge, stroke..color = NightMatchColors.faintLine);
    for (final corner in [Alignment.topRight, Alignment.bottomLeft]) {
      stroke
        ..color = NightMatchColors.ink
        ..shader = RadialGradient(
          center: corner,
          radius: 1.1,
          colors: [
            edgeColor.withValues(alpha: 0.7),
            edgeColor.withValues(alpha: 0),
          ],
        ).createShader(rect);
      canvas.drawRRect(edge, stroke);
    }
  }

  @override
  bool shouldRepaint(_LitEdgePainter oldDelegate) =>
      oldDelegate.edgeColor != edgeColor ||
      oldDelegate.borderRadius != borderRadius;
}
