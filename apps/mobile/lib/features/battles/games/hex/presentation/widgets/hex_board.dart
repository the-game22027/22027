import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_board_geometry.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_cell_painter.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_cell_style.dart';

/// The hex board on its card (`HexPlay` and `HexResult`): the west–east bars left and right, the
/// north–south bars top and bottom, the cells with their letters, and the winning path. Drawn
/// left to right in both languages, as the artboards are.
class HexBoard extends StatelessWidget {
  const HexBoard({
    required this.geometry,
    required this.letters,
    required this.styles,
    required this.westEastColor,
    required this.northSouthColor,
    required this.borderColor,
    this.westEastOpacity = 1,
    this.northSouthOpacity = 1,
    this.northSouthLabel,
    this.path = const [],
    this.onCellTap,
    super.key,
  });

  final HexBoardGeometry geometry;
  final List<String> letters;
  final List<HexCellStyle> styles;
  final Color westEastColor;
  final Color northSouthColor;
  final Color borderColor;
  final double westEastOpacity;
  final double northSouthOpacity;

  /// "كريم · من خط التماس للتماس" above the top bar, during play.
  final String? northSouthLabel;
  final List<int> path;

  /// Null when no cell can be tapped.
  final ValueChanged<int>? onCellTap;

  @override
  Widget build(BuildContext context) {
    final g = geometry;
    Widget bar(Rect rect, Color color, double opacity) => Positioned.fromRect(
      rect: rect,
      child: Opacity(
        opacity: opacity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            boxShadow: g.hasBarGlow
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
        ),
      ),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: FittedBox(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: HexBoardGeometry.width,
            height: g.height,
            child: Stack(
              children: [
                if (northSouthLabel != null)
                  Positioned(
                    top: 2,
                    left: 0,
                    right: 0,
                    child: Opacity(
                      opacity: northSouthOpacity,
                      child: Text(
                        northSouthLabel!,
                        textAlign: TextAlign.center,
                        textDirection: Directionality.of(context),
                        style: context.matchText.label.copyWith(
                          fontSize: 10,
                          color: northSouthColor,
                        ),
                      ),
                    ),
                  ),
                for (final rect in g.northSouthBars)
                  bar(rect, northSouthColor, northSouthOpacity),
                for (final rect in g.westEastBars)
                  bar(rect, westEastColor, westEastOpacity),
                for (final (cell, letter) in letters.indexed)
                  Positioned(
                    left: g.cellOrigin(cell).dx,
                    top: g.cellOrigin(cell).dy,
                    width: g.cellSize.width,
                    height: g.cellSize.height,
                    child: Semantics(
                      button: onCellTap != null,
                      label: letter,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onCellTap == null
                            ? null
                            : () => onCellTap!(cell),
                        child: CustomPaint(
                          painter: HexCellPainter(styles[cell], g),
                          child: Center(
                            child: Text(
                              letter,
                              style: context.matchText.headline.copyWith(
                                fontSize: g.letterSize,
                                height: 1,
                                color: styles[cell].letterColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (path.length > 1)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: HexPathPainter(path, g)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
