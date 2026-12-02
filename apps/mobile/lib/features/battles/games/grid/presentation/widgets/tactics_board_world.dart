import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/tactics_board_painter.dart';

/// Visual modes of the `TacticsBoard` world (`TacticsBoard.dc.html`).
enum TacticsBoardMode { play, show, win }

/// Interpolated palette for [TacticsBoardWorld] (`TacticsBoard.dc.html` `renderVals()`).
@immutable
class TacticsBoardLook implements WorldLook<TacticsBoardLook> {
  const TacticsBoardLook({
    required this.chalk,
    required this.me,
    required this.rival,
  });

  factory TacticsBoardLook.forMode(TacticsBoardMode mode) => switch (mode) {
    TacticsBoardMode.play => TacticsBoardLook(
      chalk: NightMatchColors.chalk.withValues(alpha: 0.07),
      me: NightMatchColors.accent.withValues(alpha: 0.35),
      rival: NightMatchColors.rival.withValues(alpha: 0.35),
    ),
    TacticsBoardMode.show => TacticsBoardLook(
      chalk: NightMatchColors.chalk.withValues(alpha: 0.16),
      me: NightMatchColors.accent.withValues(alpha: 0.70),
      rival: NightMatchColors.rival.withValues(alpha: 0.70),
    ),
    TacticsBoardMode.win => TacticsBoardLook(
      chalk: NightMatchColors.chalk.withValues(alpha: 0.10),
      me: NightMatchColors.accent.withValues(alpha: 0.90),
      rival: NightMatchColors.rival.withValues(alpha: 0.35),
    ),
  };

  final Color chalk;
  final Color me;
  final Color rival;

  @override
  TacticsBoardLook blendTowards(TacticsBoardLook target, double progress) =>
      TacticsBoardLook(
        chalk: blendColor(chalk, target.chalk, progress),
        me: blendColor(me, target.me, progress),
        rival: blendColor(rival, target.rival, progress),
      );

  @override
  bool operator ==(Object other) =>
      other is TacticsBoardLook &&
      other.chalk == chalk &&
      other.me == me &&
      other.rival == rival;

  @override
  int get hashCode => Object.hash(chalk, me, rival);
}

/// Chalk tactics board background for `GRID` (`TacticsBoard.dc.html`).
class TacticsBoardWorld extends StatelessWidget {
  const TacticsBoardWorld({
    super.key,
    this.mode = TacticsBoardMode.play,
    this.presence = WorldPresence.full,
    this.child,
  });

  final TacticsBoardMode mode;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GameWorld<TacticsBoardLook>(
    look: TacticsBoardLook.forMode(mode),
    baseColor: Color.lerp(
      NightMatchColors.pitchNight,
      NightMatchColors.raised,
      0.35,
    )!,
    paintLook: TacticsBoardPainter.new,
    presence: presence,
    child: child,
  );
}
