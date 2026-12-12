import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_world.dart';

/// Paints [GridNightWorld]: a dark pitch, calm on the eyes. Faint mowing stripes rise from the
/// bottom and fade out before the board; a soft wash of colour comes up from the bottom edge, in
/// the colour of the player on turn (or of the winner). No shapes, no motion, nothing behind the
/// cells.
class GridNightPainter extends CustomPainter {
  const GridNightPainter({required this.look});

  final GridNightLook look;

  /// Mowing stripes, each this tall in the 390 × 844 artboard.
  static const _stripe = 64.0;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    final whole = Offset.zero & size;
    final stripes = Paint();
    for (var top = 844 - _stripe; top > 300; top -= 2 * _stripe) {
      // Strongest at the bottom, gone by the board.
      final fade = ((top - 300) / 544).clamp(0.0, 1.0);
      stripes.color = NightMatchColors.chalk.withValues(alpha: 0.025 * fade);
      canvas.drawRect(space.rect(0, top, 390, _stripe), stripes);
    }
    _paintWash(canvas, whole, NightMatchColors.accent, look.myWash);
    _paintWash(canvas, whole, NightMatchColors.rival, look.rivalWash);
  }

  /// Colour rising from the bottom edge, gone halfway up the screen.
  void _paintWash(Canvas canvas, Rect whole, Color color, double strength) {
    if (strength <= 0) return;
    canvas.drawRect(
      whole,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            color.withValues(alpha: strength),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.5],
        ).createShader(whole),
    );
  }

  @override
  bool shouldRepaint(GridNightPainter oldDelegate) => oldDelegate.look != look;
}
