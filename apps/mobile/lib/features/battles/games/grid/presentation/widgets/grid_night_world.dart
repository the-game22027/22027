import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_painter.dart';

/// The moments of the Grid world (games UX pass §11.1).
enum GridNightMode { myTurn, rivalTurn, won, lost, drawn }

/// How strongly each player's mark shows in one moment; the world blends from one to the next.
@immutable
class GridNightLook implements WorldLook<GridNightLook> {
  const GridNightLook({required this.myWash, required this.rivalWash});

  factory GridNightLook.forMode(GridNightMode mode) => switch (mode) {
    GridNightMode.myTurn => const GridNightLook(myWash: 0.07, rivalWash: 0.0),
    GridNightMode.rivalTurn => const GridNightLook(
      myWash: 0.0,
      rivalWash: 0.07,
    ),
    GridNightMode.won => const GridNightLook(myWash: 0.11, rivalWash: 0.0),
    GridNightMode.lost => const GridNightLook(myWash: 0.0, rivalWash: 0.09),
    GridNightMode.drawn => const GridNightLook(myWash: 0.0, rivalWash: 0.0),
  };

  /// How strong the wash of my colour (accent) and of the rival's is, rising from the bottom.
  final double myWash;
  final double rivalWash;

  @override
  GridNightLook blendTowards(GridNightLook target, double progress) =>
      GridNightLook(
        myWash: blendNumber(myWash, target.myWash, progress),
        rivalWash: blendNumber(rivalWash, target.rivalWash, progress),
      );

  @override
  bool operator ==(Object other) =>
      other is GridNightLook &&
      other.myWash == myWash &&
      other.rivalWash == rivalWash;

  @override
  int get hashCode => Object.hash(myWash, rivalWash);
}

/// The world behind Grid (games UX pass §11.1): a dark pitch, calm on the eyes, with faint mowing
/// stripes that fade out before the board and a soft wash of colour from the bottom edge for the
/// player on turn, then for the winner. The middle stays plain, so nothing crosses the board. A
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
          painter: GridNightPainter(look: look),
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
