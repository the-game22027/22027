import 'package:flutter/widgets.dart';

/// Where things sit on a hex board card, in artboard pixels: the big board of `HexPlay` and the
/// smaller one of `HexResult`. Rows are offset by half a cell, odd rows to the right.
@immutable
class HexBoardGeometry {
  const HexBoardGeometry._({
    required this.height,
    required this.cellSize,
    required this.firstCell,
    required this.step,
    required this.oddRowShift,
    required this.shoulder,
    required this.letterSize,
    required this.pathWidth,
    required this.northSouthBars,
    required this.westEastBars,
    required this.hasBarGlow,
  });

  /// `HexPlay`: cells of 50 × 54 on a 358 × 282 card.
  static const play = HexBoardGeometry._(
    height: 282,
    cellSize: Size(50, 54),
    firstCell: Offset(32, 30),
    step: Offset(54, 43),
    oddRowShift: 27,
    shoulder: 12,
    letterSize: 21,
    pathWidth: 3.4,
    northSouthBars: [
      Rect.fromLTWH(44, 18, 270, 5),
      Rect.fromLTWH(44, 261, 270, 5),
    ],
    westEastBars: [
      Rect.fromLTWH(12, 28, 6, 228),
      Rect.fromLTWH(340, 28, 6, 228),
    ],
    hasBarGlow: true,
  );

  /// `HexResult`: cells of 44 × 46 on a 358 × 244 card.
  static const result = HexBoardGeometry._(
    height: 244,
    cellSize: Size(44, 46),
    firstCell: Offset(44, 26),
    step: Offset(49, 36),
    oddRowShift: 24,
    shoulder: 11,
    letterSize: 18,
    pathWidth: 3.2,
    northSouthBars: [
      Rect.fromLTWH(52, 10, 254, 5),
      Rect.fromLTWH(52, 229, 254, 5),
    ],
    westEastBars: [
      Rect.fromLTWH(22, 22, 5, 200),
      Rect.fromLTWH(331, 22, 5, 200),
    ],
    hasBarGlow: false,
  );

  static const width = 358.0;
  static const size = 5;

  final double height;
  final Size cellSize;
  final Offset firstCell;
  final Offset step;
  final double oddRowShift;

  /// How far down the hexagon's side corners sit from its top and bottom points.
  final double shoulder;
  final double letterSize;
  final double pathWidth;
  final List<Rect> northSouthBars;
  final List<Rect> westEastBars;
  final bool hasBarGlow;

  Offset cellOrigin(int cell) {
    final row = cell ~/ size;
    final column = cell % size;
    return Offset(
      firstCell.dx + column * step.dx + (row.isOdd ? oddRowShift : 0),
      firstCell.dy + row * step.dy,
    );
  }

  Offset cellCenter(int cell) =>
      cellOrigin(cell) + Offset(cellSize.width / 2, cellSize.height / 2);

  /// The hexagon inside a cell box, 2 px in from its edges (`polygon points`).
  Path hexagonIn(Size box) {
    final w = box.width;
    final h = box.height;
    return Path()..addPolygon([
      Offset(w / 2, 2),
      Offset(w - 2, shoulder + 2),
      Offset(w - 2, h - shoulder - 2),
      Offset(w / 2, h - 2),
      Offset(2, h - shoulder - 2),
      Offset(2, shoulder + 2),
    ], true);
  }
}
