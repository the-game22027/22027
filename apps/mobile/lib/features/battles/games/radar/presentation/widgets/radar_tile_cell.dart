import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';

/// One tile of a reading (artboard `RadarHunt`): green for a hit, yellow for near, dark for a
/// miss, with the guessed player's value and, on a number, which way the hidden player lies. The
/// server sends the state, the value and the arrow; nothing here is worked out.
class RadarTileCell extends StatelessWidget {
  const RadarTileCell({required this.tile, super.key});

  final RadarTile tile;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tile.state) {
      RadarTileState.hit => (
        NightMatchColors.right,
        NightMatchColors.pitchNight,
      ),
      RadarTileState.near => (
        NightMatchColors.yellowCard,
        NightMatchColors.onAccent,
      ),
      RadarTileState.miss => (
        NightMatchColors.raisedHigh,
        NightMatchColors.ink,
      ),
    };
    final isNumber = tile.value?.number != null;
    final base = isNumber
        ? context.matchText.digits.copyWith(fontSize: 14)
        : context.matchText.caption.copyWith(fontSize: 10);
    final text = tile.value?.text ?? '';
    final style = base.copyWith(
      color: foreground,
      fontWeight: FontWeight.w600,
      height: 1.15,
    );
    return Container(
      height: 46,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // A long one-word value shrinks instead of breaking in the middle of the word.
          if (text.contains(' '))
            Text(text, textAlign: TextAlign.center, maxLines: 2, style: style)
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, maxLines: 1, style: style),
            ),
          SizedBox(
            height: 10,
            child: tile.arrow == null
                ? null
                : Center(
                    child: CustomPaint(
                      size: const Size(8, 6),
                      painter: _ArrowPainter(
                        isUp: tile.arrow == RadarArrow.up,
                        color: foreground,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The small triangle under a number: up when the hidden player's value is higher, down when
/// lower. Drawn, so it does not depend on a font having the glyph.
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.isUp, required this.color});

  final bool isUp;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, isUp ? 0 : size.height)
      ..lineTo(0, isUp ? size.height : 0)
      ..lineTo(size.width, isUp ? size.height : 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.isUp != isUp || oldDelegate.color != color;
}
