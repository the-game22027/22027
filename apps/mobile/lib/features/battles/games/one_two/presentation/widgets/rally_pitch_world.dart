import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/rally_pitch_painter.dart';

/// How the pitch behind وان تو reacts (artboard `RallyPitch`, its `mode`): accent when the ball
/// is yours, orange when it is the rival's, red when someone missed, green on a won rally.
enum RallyMode {
  calm,
  iPass,
  rivalPass,
  iReceive,
  rivalReceive,
  returned,
  missed,
  win,
}

/// The rally world: a pitch with your spot and the rival's, the ball between them, and the
/// rally so far as a zigzag up the pitch (`design/preview/project/RallyPitch.dc.html`).
class RallyPitchWorld extends StatelessWidget {
  const RallyPitchWorld({
    super.key,
    this.mode = RallyMode.iPass,
    this.passes = 0,
    this.presence = WorldPresence.full,
  });

  final RallyMode mode;

  /// Returns so far; the trail shows up to 6.
  final int passes;
  final WorldPresence presence;

  @override
  Widget build(BuildContext context) => GameWorld<RallyLook>(
    look: RallyLook.forMode(mode, passes: passes),
    baseColor: NightMatchColors.pitchNight,
    paintLook: RallyPitchPainter.new,
    presence: presence,
  );
}

/// The numbers [RallyPitchPainter] reads (`RallyPitch.dc.html`, its `looks` and `spots`).
@immutable
class RallyLook implements WorldLook<RallyLook> {
  const RallyLook({
    required this.accent,
    required this.glow,
    required this.tint,
    required this.ball,
    required this.meLit,
    required this.rivalLit,
    required this.lane,
    required this.isLaneDotted,
    required this.passes,
  });

  factory RallyLook.forMode(RallyMode mode, {required int passes}) {
    const white = NightMatchColors.ink;
    const myColor = NightMatchColors.accent;
    const rivalColor = NightMatchColors.rival;
    final (accent, glow, ball, me, rival) = switch (mode) {
      RallyMode.calm => (white, 0.05, _center, false, false),
      RallyMode.iPass => (myColor, 0.10, _me, true, false),
      RallyMode.rivalPass => (rivalColor, 0.10, _rival, false, true),
      RallyMode.iReceive => (
        myColor,
        0.14,
        const Offset(250, 470),
        true,
        false,
      ),
      RallyMode.rivalReceive => (
        rivalColor,
        0.14,
        const Offset(120, 470),
        false,
        true,
      ),
      RallyMode.returned => (NightMatchColors.right, 0.16, _center, true, true),
      RallyMode.missed => (
        NightMatchColors.wrong,
        0.16,
        const Offset(185, 610),
        false,
        false,
      ),
      RallyMode.win => (NightMatchColors.right, 0.20, _me, true, false),
    };
    return RallyLook(
      accent: accent,
      glow: glow,
      tint: mode == RallyMode.missed ? 0.04 : 0,
      ball: ball,
      meLit: me ? 1 : 0,
      rivalLit: rival ? 1 : 0,
      lane: mode == RallyMode.calm ? 0.10 : 0.42,
      isLaneDotted:
          mode == RallyMode.iReceive || mode == RallyMode.rivalReceive,
      passes: passes.clamp(0, 6),
    );
  }

  static const _me = Offset(290, 478);
  static const _rival = Offset(80, 478);
  static const _center = Offset(185, 456);

  /// The colour of the ball's edge, the lane, the trail and the glow.
  final Color accent;

  /// Opacities, 0..1.
  final double glow;
  final double tint;
  final double lane;

  /// Where the ball is, in artboard coordinates; it glides between spots.
  final Offset ball;

  /// 0 = your spot is dim, 1 = lit.
  final double meLit;
  final double rivalLit;

  /// The lane is dotted while someone is answering, dashed otherwise.
  final bool isLaneDotted;
  final int passes;

  @override
  RallyLook blendTowards(RallyLook target, double progress) => RallyLook(
    accent: blendColor(accent, target.accent, progress),
    glow: blendNumber(glow, target.glow, progress),
    tint: blendNumber(tint, target.tint, progress),
    ball: Offset.lerp(ball, target.ball, progress)!,
    meLit: blendNumber(meLit, target.meLit, progress),
    rivalLit: blendNumber(rivalLit, target.rivalLit, progress),
    lane: blendNumber(lane, target.lane, progress),
    isLaneDotted: target.isLaneDotted,
    passes: target.passes,
  );

  @override
  bool operator ==(Object other) =>
      other is RallyLook &&
      other.accent == accent &&
      other.glow == glow &&
      other.tint == tint &&
      other.ball == ball &&
      other.meLit == meLit &&
      other.rivalLit == rivalLit &&
      other.lane == lane &&
      other.isLaneDotted == isLaneDotted &&
      other.passes == passes;

  @override
  int get hashCode => Object.hash(
    accent,
    glow,
    tint,
    ball,
    meLit,
    rivalLit,
    lane,
    isLaneDotted,
    passes,
  );
}
