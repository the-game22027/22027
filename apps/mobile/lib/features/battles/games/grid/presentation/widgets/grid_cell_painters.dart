import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/models/entity_ref.dart';

/// Short 2–3 character badge code for a row/column criterion (`GridBoard.dc.html`).
String shortGridCriterionCode(EntityRef entity) {
  final idParts = entity.entityId
      .split(RegExp('[-_:]'))
      .where((String part) => part.isNotEmpty)
      .toList();
  if (idParts.length >= 2 &&
      RegExp(r'^[a-zA-Z]{2,3}$').hasMatch(idParts.last)) {
    return idParts.last.toUpperCase();
  }
  final words = entity.name
      .trim()
      .split(RegExp(r'\s+'))
      .where((String word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  final isLatin = RegExp(r'^[a-zA-Z]').hasMatch(words.first);
  if (isLatin) {
    if (words.length >= 2) {
      return words.take(3).map((w) => w[0].toUpperCase()).join();
    }
    return words.first
        .substring(0, math.min(3, words.first.length))
        .toUpperCase();
  }
  if (words.length >= 2) {
    return words.take(2).map(_stripArabicArticle).map((w) => w[0]).join(' ');
  }
  final clean = _stripArabicArticle(words.first);
  return clean.substring(0, math.min(2, clean.length));
}

String _stripArabicArticle(String word) =>
    word.startsWith('ال') && word.length > 3 ? word.substring(2) : word;

/// Dashed rounded border painter for unclaimed sample cells on `GridResult`.
class DashedRoundedBorderPainter extends CustomPainter {
  const DashedRoundedBorderPainter({
    required this.color,
    this.radius = 12,
    this.dash = 5,
    this.gap = 4,
  });

  final Color color;
  final double radius;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedRoundedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
