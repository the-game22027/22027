import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_board_geometry.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_cell_style.dart';

/// One hexagon in its [HexCellStyle].
class HexCellPainter extends CustomPainter {
  HexCellPainter(this.style, this.geometry);

  final HexCellStyle style;
  final HexBoardGeometry geometry;

  @override
  void paint(Canvas canvas, Size size) {
    final hexagon = geometry.hexagonIn(size);
    canvas.drawPath(hexagon, Paint()..color = style.fill);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = style.strokeWidth
      ..color = style.stroke;
    if (style.isDashed) {
      paintDashedPath(canvas, hexagon, edge, on: 4, off: 3);
    } else {
      canvas.drawPath(hexagon, edge);
    }
  }

  @override
  bool shouldRepaint(HexCellPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.geometry != geometry;
}

/// The winning path through the centres of its cells.
class HexPathPainter extends CustomPainter {
  HexPathPainter(this.path, this.geometry);

  final List<int> path;
  final HexBoardGeometry geometry;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()..addPolygon([
        for (final cell in path) geometry.cellCenter(cell),
      ], false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = geometry.pathWidth
        ..color = NightMatchColors.ink.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(HexPathPainter oldDelegate) =>
      oldDelegate.path != path || oldDelegate.geometry != geometry;
}
