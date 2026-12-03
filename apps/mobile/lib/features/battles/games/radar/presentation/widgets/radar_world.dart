import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_painter.dart';

/// How the radar behind الرادار reacts (artboard `RadarWorld`, its `mode`): faint while players
/// read and type, accent while they pick, glowing green on a find and red when the rival finds first.
enum RadarMode { calm, deal, hunt, win, lose }

/// The radar world: rings and a sweep over a dark pitch (`design/preview/project/RadarWorld.dc.html`).
class RadarWorld extends StatelessWidget {
  const RadarWorld({
    super.key,
    this.mode = RadarMode.hunt,
    this.presence = WorldPresence.full,
    this.child,
  });

  final RadarMode mode;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GameWorld<RadarLook>(
    look: RadarLook.forMode(mode),
    baseColor: NightMatchColors.pitchNight,
    paintLook: RadarPainter.new,
    presence: presence,
    child: child,
  );
}

/// The numbers [RadarPainter] reads (`RadarWorld.dc.html`, its `looks` table).
@immutable
class RadarLook implements WorldLook<RadarLook> {
  const RadarLook({
    required this.light,
    required this.lines,
    required this.glow,
    required this.sweep,
    required this.blip,
    required this.tint,
  });

  factory RadarLook.forMode(RadarMode mode) => switch (mode) {
    RadarMode.calm => _look(NightMatchColors.chalk, 0.06, 0.04, 0.05, 0.18, 0),
    RadarMode.deal => _look(NightMatchColors.accent, 0.07, 0.10, 0.08, 0.42, 0),
    RadarMode.hunt => _look(NightMatchColors.right, 0.07, 0.08, 0.11, 0.42, 0),
    RadarMode.win => _look(NightMatchColors.right, 0.13, 0.22, 0.30, 0.42, 0),
    RadarMode.lose => _look(
      NightMatchColors.wrong,
      0.11,
      0.16,
      0.22,
      0.42,
      0.04,
    ),
  };

  static RadarLook _look(
    Color light,
    double lines,
    double glow,
    double sweep,
    double blip,
    double tint,
  ) => RadarLook(
    light: light,
    lines: lines,
    glow: glow,
    sweep: sweep,
    blip: blip,
    tint: tint,
  );

  /// The colour of every layer.
  final Color light;

  /// Opacities, 0..1.
  final double lines;
  final double glow;
  final double sweep;
  final double blip;
  final double tint;

  @override
  RadarLook blendTowards(RadarLook target, double progress) => RadarLook(
    light: blendColor(light, target.light, progress),
    lines: blendNumber(lines, target.lines, progress),
    glow: blendNumber(glow, target.glow, progress),
    sweep: blendNumber(sweep, target.sweep, progress),
    blip: blendNumber(blip, target.blip, progress),
    tint: blendNumber(tint, target.tint, progress),
  );

  @override
  bool operator ==(Object other) =>
      other is RadarLook &&
      other.light == light &&
      other.lines == lines &&
      other.glow == glow &&
      other.sweep == sweep &&
      other.blip == blip &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(light, lines, glow, sweep, blip, tint);
}
