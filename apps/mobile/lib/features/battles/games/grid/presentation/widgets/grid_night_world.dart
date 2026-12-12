import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_painter.dart';

/// The moments of the Grid world (games UX pass §11.1).
enum GridNightMode { myTurn, rivalTurn, won, lost, drawn }

/// How strongly each player's mark shows in one moment; the world blends from one to the next.
@immutable
class GridNightLook implements WorldLook<GridNightLook> {
  const GridNightLook({required this.myMark, required this.rivalMark});

  factory GridNightLook.forMode(GridNightMode mode) => switch (mode) {
    GridNightMode.myTurn => const GridNightLook(myMark: 0.16, rivalMark: 0.05),
    GridNightMode.rivalTurn => const GridNightLook(
      myMark: 0.05,
      rivalMark: 0.16,
    ),
    GridNightMode.won => const GridNightLook(myMark: 0.24, rivalMark: 0.03),
    GridNightMode.lost => const GridNightLook(myMark: 0.03, rivalMark: 0.22),
    GridNightMode.drawn => const GridNightLook(myMark: 0.1, rivalMark: 0.1),
  };

  /// The opacity of my X (accent) and of the rival's O (their colour).
  final double myMark;
  final double rivalMark;

  @override
  GridNightLook blendTowards(GridNightLook target, double progress) =>
      GridNightLook(
        myMark: blendNumber(myMark, target.myMark, progress),
        rivalMark: blendNumber(rivalMark, target.rivalMark, progress),
      );

  @override
  bool operator ==(Object other) =>
      other is GridNightLook &&
      other.myMark == myMark &&
      other.rivalMark == rivalMark;

  @override
  int get hashCode => Object.hash(myMark, rivalMark);
}

/// The world behind Grid (games UX pass §11.1): a match poster, one giant X in my colour off the
/// top corner and one giant O in the rival's colour off the bottom corner, the mark of the player
/// on turn (or of the winner) brighter. The middle stays plain, so nothing crosses the board. A
/// new [mode] blends in over 450 ms; reduced motion changes it at once.
class GridNightWorld extends StatelessWidget {
  const GridNightWorld({super.key, this.mode = GridNightMode.myTurn});

  final GridNightMode mode;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.maybeDisableAnimationsOf(context) == true
        ? Duration.zero
        : const Duration(milliseconds: 450);
    return ColoredBox(
      color: NightMatchColors.pitchNight,
      child: TweenAnimationBuilder<GridNightLook>(
        tween: _GridNightLookTween(GridNightLook.forMode(mode)),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, look, _) => CustomPaint(
          painter: GridNightPainter(
            look: look,
            isRightToLeft: Directionality.of(context) == TextDirection.rtl,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _GridNightLookTween extends Tween<GridNightLook> {
  _GridNightLookTween(GridNightLook look) : super(begin: look, end: look);

  @override
  GridNightLook lerp(double t) => begin!.blendTowards(end!, t);
}
