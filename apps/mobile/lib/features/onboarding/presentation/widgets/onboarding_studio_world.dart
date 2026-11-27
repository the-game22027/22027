import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/core/design/worlds/world_look.dart';

/// What the TV quiz studio behind `OnboardBattle` is reacting to (`Studio.dc.html`).
enum OnboardingStudioMode { play, buzz, wrong, win }

/// TV quiz studio background (`design/preview/project/Studio.dc.html`) for `OnboardBattle`
/// until `StudioWorld` is promoted to `lib/core/design/worlds/`.
class OnboardingStudioWorld extends StatelessWidget {
  const OnboardingStudioWorld({
    super.key,
    this.mode = OnboardingStudioMode.buzz,
    this.presence = WorldPresence.full,
    this.child,
  });

  final OnboardingStudioMode mode;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GameWorld<_StudioLook>(
    look: _StudioLook.forMode(mode),
    baseColor: NightMatchColors.studioNight,
    paintLook: _StudioPainter.new,
    presence: presence,
    child: child,
  );
}

@immutable
class _StudioLook implements WorldLook<_StudioLook> {
  const _StudioLook({
    required this.tint,
    required this.beam,
    required this.wall,
    required this.led,
    required this.ring,
  });

  factory _StudioLook.forMode(OnboardingStudioMode mode) => switch (mode) {
    OnboardingStudioMode.play => const _StudioLook(
      tint: NightMatchColors.floodlight,
      beam: 0.09,
      wall: 0.05,
      led: 0.10,
      ring: 0.06,
    ),
    OnboardingStudioMode.buzz => const _StudioLook(
      tint: NightMatchColors.amber,
      beam: 0.18,
      wall: 0.11,
      led: 0.24,
      ring: 0.16,
    ),
    OnboardingStudioMode.wrong => const _StudioLook(
      tint: NightMatchColors.wrong,
      beam: 0.14,
      wall: 0.08,
      led: 0.18,
      ring: 0.12,
    ),
    OnboardingStudioMode.win => const _StudioLook(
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
  _StudioLook blendTowards(_StudioLook target, double progress) => _StudioLook(
    tint: blendColor(tint, target.tint, progress),
    beam: blendNumber(beam, target.beam, progress),
    wall: blendNumber(wall, target.wall, progress),
    led: blendNumber(led, target.led, progress),
    ring: blendNumber(ring, target.ring, progress),
  );

  @override
  bool operator ==(Object other) =>
      other is _StudioLook &&
      other.tint == tint &&
      other.beam == beam &&
      other.wall == wall &&
      other.led == led &&
      other.ring == ring;

  @override
  int get hashCode => Object.hash(tint, beam, wall, led, ring);
}

class _StudioPainter extends CustomPainter {
  _StudioPainter(this.look);

  final _StudioLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    paintRadialGlow(
      canvas,
      space.rect(-80, -160, 550, 560),
      colors: [look.tintAt(look.wall), look.tint.withValues(alpha: 0)],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, space.y(40), size.width, space.length(2)),
      Paint()..color = NightMatchColors.chalk.withValues(alpha: 0.08),
    );
    const lampCount = 7;
    const slot = (DesignSpace.artboardWidth - 56) / lampCount;
    paintLamps(
      canvas,
      [
        for (var index = 0; index < lampCount; index++)
          space.point(28 + slot * (index + 0.5), 39),
      ],
      radius: space.length(5),
      color: look.tintAt(look.beam * 5),
      glowColor: look.tintAt(look.beam * 4),
      glowBlur: space.length(10),
    );
    for (final (left, degrees) in [(22.0, -16.0), (238.0, 16.0)]) {
      paintBeam(
        canvas,
        space.rect(left, 40, 130, 780),
        degrees: degrees,
        color: look.tintAt(look.beam),
        blur: space.length(8),
      );
    }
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
  bool shouldRepaint(_StudioPainter oldDelegate) => oldDelegate.look != look;
}
