import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/core/design/worlds/world_loop.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_painter.dart';

/// The moments of the Grid world (games UX pass §11.1).
enum GridNightMode { myTurn, rivalTurn, won, lost, drawn }

/// How strongly each light shines in one moment; the world blends from one to the next.
@immutable
class GridNightLook implements WorldLook<GridNightLook> {
  const GridNightLook({
    required this.myLight,
    required this.rivalLight,
    required this.chalk,
  });

  factory GridNightLook.forMode(GridNightMode mode) => switch (mode) {
    GridNightMode.myTurn => const GridNightLook(
      myLight: 0.34,
      rivalLight: 0.12,
      chalk: 0.10,
    ),
    GridNightMode.rivalTurn => const GridNightLook(
      myLight: 0.12,
      rivalLight: 0.34,
      chalk: 0.10,
    ),
    GridNightMode.won => const GridNightLook(
      myLight: 0.5,
      rivalLight: 0.06,
      chalk: 0.14,
    ),
    GridNightMode.lost => const GridNightLook(
      myLight: 0.06,
      rivalLight: 0.42,
      chalk: 0.08,
    ),
    GridNightMode.drawn => const GridNightLook(
      myLight: 0.22,
      rivalLight: 0.22,
      chalk: 0.12,
    ),
  };

  /// The opacity of my light (accent) and of the rival's (their colour).
  final double myLight;
  final double rivalLight;

  /// The opacity of the chalk marks floating up.
  final double chalk;

  @override
  GridNightLook blendTowards(GridNightLook target, double progress) =>
      GridNightLook(
        myLight: blendNumber(myLight, target.myLight, progress),
        rivalLight: blendNumber(rivalLight, target.rivalLight, progress),
        chalk: blendNumber(chalk, target.chalk, progress),
      );

  @override
  bool operator ==(Object other) =>
      other is GridNightLook &&
      other.myLight == myLight &&
      other.rivalLight == rivalLight &&
      other.chalk == chalk;

  @override
  int get hashCode => Object.hash(myLight, rivalLight, chalk);
}

/// The world behind Grid: a night pitch seen from above, two big soft lights in the players'
/// colours drifting slowly (the one on turn brighter), and faint chalk X and O marks floating
/// up. No grid of squares. A new [mode] blends in over 450 ms; reduced motion holds it still.
class GridNightWorld extends StatelessWidget {
  const GridNightWorld({super.key, this.mode = GridNightMode.myTurn});

  final GridNightMode mode;

  static const loopPeriod = Duration(seconds: 18);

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
        builder: (context, look, _) => WorldLoop(
          period: loopPeriod,
          painterFor: (loop) => GridNightPainter(look: look, loop: loop),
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
