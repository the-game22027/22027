import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/stage_painter.dart';

/// How the stage behind انفرادة reacts (artboard `StageWorld`, its `mode`): faint while everyone
/// writes, lit accent for an exclusive and red for a clash, green when the room is won.
enum StageMode { calm, pick, write, solo, clash, win }

/// The stage world: a dark floor under two lamps (`design/preview/project/StageWorld.dc.html`).
class StageWorld extends StatelessWidget {
  const StageWorld({
    super.key,
    this.mode = StageMode.write,
    this.presence = WorldPresence.full,
    this.child,
  });

  final StageMode mode;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GameWorld<StageLook>(
    look: StageLook.forMode(mode),
    baseColor: NightMatchColors.pitchNight,
    paintLook: StagePainter.new,
    presence: presence,
    child: child,
  );
}

@immutable
class StageLook implements WorldLook<StageLook> {
  const StageLook({
    required this.light,
    required this.haze,
    required this.floor,
    required this.ring,
    required this.tint,
  });

  factory StageLook.forMode(StageMode mode) => switch (mode) {
    StageMode.calm => _look(NightMatchColors.ink, 0.07, 0.05, 0.08, 0),
    StageMode.pick => _look(NightMatchColors.accent, 0.14, 0.10, 0.20, 0),
    StageMode.write => _look(NightMatchColors.floodlight, 0.10, 0.07, 0.12, 0),
    StageMode.solo => _look(NightMatchColors.accent, 0.30, 0.22, 0.45, 0),
    StageMode.clash => _look(NightMatchColors.wrong, 0.26, 0.18, 0.40, 0.04),
    StageMode.win => _look(NightMatchColors.right, 0.28, 0.20, 0.40, 0),
  };

  static StageLook _look(
    Color light,
    double haze,
    double floor,
    double ring,
    double tint,
  ) =>
      StageLook(light: light, haze: haze, floor: floor, ring: ring, tint: tint);

  /// The colour of the top haze, the floor glow and the ring.
  final Color light;

  /// Opacities, 0..1.
  final double haze;
  final double floor;
  final double ring;
  final double tint;

  @override
  StageLook blendTowards(StageLook target, double progress) => StageLook(
    light: blendColor(light, target.light, progress),
    haze: blendNumber(haze, target.haze, progress),
    floor: blendNumber(floor, target.floor, progress),
    ring: blendNumber(ring, target.ring, progress),
    tint: blendNumber(tint, target.tint, progress),
  );

  @override
  bool operator ==(Object other) =>
      other is StageLook &&
      other.light == light &&
      other.haze == haze &&
      other.floor == floor &&
      other.ring == ring &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(light, haze, floor, ring, tint);
}
