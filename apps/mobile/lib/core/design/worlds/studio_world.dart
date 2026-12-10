import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/core/design/worlds/world_look.dart';

/// What the studio is reacting to.
enum StudioMode {
  /// A question is being revealed.
  play,

  /// I buzzed and am typing.
  buzz,
  wrong,
  win,
}

/// The TV quiz studio (`design/preview/project/Studio.dc.html`) behind البازر and the onboarding's
/// battle: the whole studio takes the
/// colour of the moment, so feedback lands before the text is read.
class StudioWorld extends StatelessWidget {
  const StudioWorld({
    super.key,
    this.mode = StudioMode.play,
    this.presence = WorldPresence.full,
    this.child,
  });

  final StudioMode mode;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GameWorld<StudioLook>(
    look: StudioLook.forMode(mode),
    baseColor: NightMatchColors.studioNight,
    paintLook: StudioPainter.new,
    presence: presence,
    child: child,
  );
}

/// One tint and how strongly each studio layer shows it (0–1).
@immutable
class StudioLook implements WorldLook<StudioLook> {
  const StudioLook({
    required this.tint,
    required this.beam,
    required this.wall,
    required this.led,
    required this.ring,
  });

  /// The artboard's `looks` table.
  factory StudioLook.forMode(StudioMode mode) => switch (mode) {
    StudioMode.play => const StudioLook(
      tint: NightMatchColors.floodlight,
      beam: 0.09,
      wall: 0.05,
      led: 0.10,
      ring: 0.06,
    ),
    StudioMode.buzz => const StudioLook(
      tint: NightMatchColors.accent,
      beam: 0.18,
      wall: 0.11,
      led: 0.24,
      ring: 0.16,
    ),
    StudioMode.wrong => const StudioLook(
      tint: NightMatchColors.wrong,
      beam: 0.14,
      wall: 0.08,
      led: 0.18,
      ring: 0.12,
    ),
    StudioMode.win => const StudioLook(
      tint: NightMatchColors.right,
      beam: 0.15,
      wall: 0.09,
      led: 0.20,
      ring: 0.14,
    ),
  };

  final Color tint;
  final double beam;
  final double wall;
  final double led;
  final double ring;

  Color tintAt(double strength) => tint.withValues(alpha: strength.clamp(0, 1));

  @override
  StudioLook blendTowards(StudioLook target, double progress) => StudioLook(
    tint: blendColor(tint, target.tint, progress),
    beam: blendNumber(beam, target.beam, progress),
    wall: blendNumber(wall, target.wall, progress),
    led: blendNumber(led, target.led, progress),
    ring: blendNumber(ring, target.ring, progress),
  );

  @override
  bool operator ==(Object other) =>
      other is StudioLook &&
      other.tint == tint &&
      other.beam == beam &&
      other.wall == wall &&
      other.led == led &&
      other.ring == ring;

  @override
  int get hashCode => Object.hash(tint, beam, wall, led, ring);
}

/// Draws [look]: back wall glow, a soft haze from above, floor rings, LED floor.
class StudioPainter extends CustomPainter {
  StudioPainter(this.look);

  final StudioLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    paintRadialGlow(
      canvas,
      space.rect(-80, -160, 550, 560),
      colors: [look.tintAt(look.wall), look.tint.withValues(alpha: 0)],
    );
    // No light beams and no lamps (PO, 2026-11-29 and 2026-12-11): only a soft haze from above,
    // so nothing behind the battle bar competes with it.
    paintRadialGlow(
      canvas,
      space.rect(-110, -260, 610, 640),
      colors: [look.tintAt(look.beam), look.tint.withValues(alpha: 0)],
    );
    for (final (radius, stroke) in [(200.0, 1.0), (160.0, 1.0), (120.0, 1.5)]) {
      paintRing(
        canvas,
        space.point(195, 554),
        outerRadius: space.length(radius),
        strokeWidth: space.length(stroke),
        color: look.tintAt(look.ring),
      );
    }
    paintFadingDotGrid(
      canvas,
      Rect.fromLTRB(0, size.height - space.y(320), size.width, size.height),
      spacing: space.length(14),
      dotRadius: space.length(1.5),
      color: look.tintAt(look.led),
    );
  }

  @override
  bool shouldRepaint(StudioPainter oldDelegate) => oldDelegate.look != look;
}
