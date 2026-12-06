import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart' show Matrix4;

/// A canvas that draws nothing and keeps the stage bounds of every part a scene draws: the shape's
/// rect, grown by half the stroke, through the current transform. Light (a paint with a shader)
/// and faint texture (alpha under 0.1) are skipped, as `ArtPen.safeZone` allows them anywhere.
/// A draw call it does not know throws, so a new kind of draw cannot slip past the test.
class BoundsCanvas implements Canvas {
  final partBounds = <Rect>[];
  final _transforms = [Matrix4.identity()];

  Matrix4 get _transform => _transforms.last;

  void _keepPart(Rect rect, Paint paint, {bool isLine = false}) {
    if (paint.shader != null || paint.color.a < 0.1) return;
    final grown = isLine || paint.style == PaintingStyle.stroke
        ? rect.inflate(paint.strokeWidth / 2)
        : rect;
    partBounds.add(MatrixUtils.transformRect(_transform, grown));
  }

  @override
  void save() => _transforms.add(_transform.clone());

  @override
  void restore() => _transforms.removeLast();

  @override
  void translate(double dx, double dy) =>
      _transform.translateByDouble(dx, dy, 0, 1);

  @override
  void rotate(double radians) => _transform.rotateZ(radians);

  @override
  void scale(double sx, [double? sy]) =>
      _transform.scaleByDouble(sx, sy ?? sx, 1, 1);

  @override
  void clipRect(
    Rect rect, {
    ClipOp clipOp = ClipOp.intersect,
    bool doAntiAlias = true,
  }) {}

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) =>
      _keepPart(Rect.fromPoints(p1, p2), paint, isLine: true);

  @override
  void drawRect(Rect rect, Paint paint) => _keepPart(rect, paint);

  @override
  void drawRRect(RRect rrect, Paint paint) => _keepPart(rrect.outerRect, paint);

  @override
  void drawCircle(Offset c, double radius, Paint paint) =>
      _keepPart(Rect.fromCircle(center: c, radius: radius), paint);

  @override
  void drawOval(Rect rect, Paint paint) => _keepPart(rect, paint);

  @override
  void drawPath(Path path, Paint paint) => _keepPart(path.getBounds(), paint);

  @override
  void drawArc(
    Rect rect,
    double startAngle,
    double sweepAngle,
    bool useCenter,
    Paint paint,
  ) => _keepPart(rect, paint);

  @override
  void drawParagraph(Paragraph paragraph, Offset offset) {
    final rect =
        offset &
        Size(
          math.min(paragraph.width, paragraph.maxIntrinsicWidth),
          paragraph.height,
        );
    partBounds.add(MatrixUtils.transformRect(_transform, rect));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    'BoundsCanvas does not know ${invocation.memberName}',
  );
}
